import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/localization/locale_cubit.dart';
import '../../../../core/localization/supported_locales.dart';
import '../../../../core/theme/theme_cubit.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/data/repositories/auth_repository.dart';
import '../../../auth/domain/entities/auth_entities.dart';
import '../../../auth/presentation/bloc/auth_cubit.dart';
import '../../data/backup_service.dart';

/// Settings page: Language, Theme, Business Configuration, and Backup & Restore.
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final TextEditingController _businessNameCtrl = TextEditingController();
  final TextEditingController _phoneCtrl = TextEditingController();
  final TextEditingController _addressCtrl = TextEditingController();
  final TextEditingController _reminderDaysCtrl = TextEditingController();

  bool _allowNegativeStock = false;
  bool _autoBackupEnabled = false;
  bool _initialized = false;

  @override
  void dispose() {
    _businessNameCtrl.dispose();
    _phoneCtrl.dispose();
    _addressCtrl.dispose();
    _reminderDaysCtrl.dispose();
    super.dispose();
  }

  void _syncFromSettings(BusinessSettings s) {
    if (_initialized) return;
    _businessNameCtrl.text = s.businessName;
    _phoneCtrl.text = s.phoneNumber ?? '';
    _addressCtrl.text = s.address ?? '';
    _reminderDaysCtrl.text = s.reminderDaysBefore.toString();
    _allowNegativeStock = s.allowNegativeStock;
    _autoBackupEnabled = s.autoBackupEnabled;
    _initialized = true;
  }

  Future<void> _saveBusinessConfig(AuthAuthenticated auth) async {
    await sl<AuthRepository>().updateBusinessSettings(
      businessName: _businessNameCtrl.text,
      phoneNumber: _phoneCtrl.text,
      address: _addressCtrl.text,
      allowNegativeStock: _allowNegativeStock,
      reminderDaysBefore: int.tryParse(_reminderDaysCtrl.text) ?? 1,
      autoBackupEnabled: _autoBackupEnabled,
      actorUserId: auth.user.id,
    );
    if (mounted) {
      await context.read<AuthCubit>().refreshSettings();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Settings saved')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final Locale currentLocale = context.watch<LocaleCubit>().state;
    final ThemeMode currentTheme = context.watch<ThemeCubit>().state;
    final AuthState authState = context.watch<AuthCubit>().state;

    if (authState is AuthAuthenticated) {
      _syncFromSettings(authState.settings);
    }

    return SingleChildScrollView(
      child: Align(
        alignment: Alignment.topLeft,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        l10n.settingsTitle,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        l10n.settingsLanguage,
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        initialValue: currentLocale.languageCode,
                        decoration: const InputDecoration(),
                        items: SupportedLocales.all.map((Locale locale) {
                          return DropdownMenuItem<String>(
                            value: locale.languageCode,
                            child: Text(
                              SupportedLocales
                                      .displayNames[locale.languageCode] ??
                                  locale.languageCode,
                            ),
                          );
                        }).toList(),
                        onChanged: (String? code) {
                          if (code != null) {
                            context
                                .read<LocaleCubit>()
                                .setLocale(SupportedLocales.fromCode(code));
                          }
                        },
                      ),
                      const SizedBox(height: 24),
                      Text(
                        l10n.settingsTheme,
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: 8),
                      SegmentedButton<ThemeMode>(
                        segments: <ButtonSegment<ThemeMode>>[
                          ButtonSegment<ThemeMode>(
                            value: ThemeMode.light,
                            icon: const Icon(Icons.light_mode_outlined),
                            label: Text(l10n.themeLight),
                          ),
                          ButtonSegment<ThemeMode>(
                            value: ThemeMode.dark,
                            icon: const Icon(Icons.dark_mode_outlined),
                            label: Text(l10n.themeDark),
                          ),
                          ButtonSegment<ThemeMode>(
                            value: ThemeMode.system,
                            icon: const Icon(Icons.brightness_auto_outlined),
                            label: Text(l10n.themeSystem),
                          ),
                        ],
                        selected: <ThemeMode>{currentTheme},
                        onSelectionChanged: (Set<ThemeMode> selected) {
                          if (selected.isNotEmpty) {
                            context
                                .read<ThemeCubit>()
                                .setThemeMode(selected.first);
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
              if (authState is AuthAuthenticated) ...<Widget>[
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Business & Warehouse Configuration',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _businessNameCtrl,
                          decoration: InputDecoration(
                            labelText: l10n.setupBusinessName,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: TextField(
                                controller: _phoneCtrl,
                                decoration: InputDecoration(
                                  labelText: l10n.setupPhoneNumber,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: TextField(
                                controller: _reminderDaysCtrl,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                  labelText: 'Reminder Days Before Due',
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _addressCtrl,
                          decoration: InputDecoration(
                            labelText: l10n.setupAddressOptional,
                          ),
                        ),
                        const SizedBox(height: 12),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Allow Negative Stock on Sales'),
                          value: _allowNegativeStock,
                          onChanged: (bool v) =>
                              setState(() => _allowNegativeStock = v),
                        ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Enable Automatic Backups'),
                          value: _autoBackupEnabled,
                          onChanged: (bool v) =>
                              setState(() => _autoBackupEnabled = v),
                        ),
                        const SizedBox(height: 12),
                        FilledButton.icon(
                          onPressed: () => _saveBusinessConfig(authState),
                          icon: const Icon(Icons.save_outlined),
                          label: Text(l10n.commonSave),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Database Backup & Restore',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          authState.settings.lastBackupAt != null
                              ? 'Last backup: ${DateFormat('yyyy-MM-dd HH:mm').format(authState.settings.lastBackupAt!)}'
                              : 'No backup created yet',
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: <Widget>[
                            FilledButton.tonalIcon(
                              onPressed: () async {
                                final AuthCubit authCubit =
                                    context.read<AuthCubit>();
                                final ScaffoldMessengerState messenger =
                                    ScaffoldMessenger.of(context);
                                final String path =
                                    await sl<BackupService>().createBackup();
                                await authCubit.refreshSettings();
                                if (mounted) {
                                  messenger.showSnackBar(
                                    SnackBar(
                                      content: Text('Backup saved to $path'),
                                    ),
                                  );
                                }
                              },
                              icon: const Icon(Icons.backup_outlined),
                              label: const Text('Create Backup'),
                            ),
                            OutlinedButton.icon(
                              onPressed: () async {
                                final AuthCubit authCubit =
                                    context.read<AuthCubit>();
                                final ScaffoldMessengerState messenger =
                                    ScaffoldMessenger.of(context);
                                final Uri? dirUri =
                                    await FilePicker.pickDirectory();
                                if (dirUri == null) return;
                                final String path = await sl<BackupService>()
                                    .createBackup(
                                  targetDirectory: dirUri.toFilePath(),
                                );
                                await authCubit.refreshSettings();
                                if (mounted) {
                                  messenger.showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Backup exported to $path',
                                      ),
                                    ),
                                  );
                                }
                              },
                              icon: const Icon(Icons.folder_open_outlined),
                              label: const Text('Export Backup to Folder'),
                            ),
                            OutlinedButton.icon(
                              onPressed: () async {
                                final ScaffoldMessengerState messenger =
                                    ScaffoldMessenger.of(context);
                                final List<PlatformFile> files =
                                    await FilePicker.pickFiles();
                                if (files.isEmpty ||
                                    files.single.path == null) {
                                  return;
                                }
                                try {
                                  await sl<BackupService>()
                                      .restoreBackup(files.single.path!);
                                  if (mounted) {
                                    messenger.showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Backup restored. Please restart the app.',
                                        ),
                                      ),
                                    );
                                  }
                                } catch (e) {
                                  if (mounted) {
                                    messenger.showSnackBar(
                                      SnackBar(content: Text(e.toString())),
                                    );
                                  }
                                }
                              },
                              icon: const Icon(Icons.restore_outlined),
                              label: const Text('Restore from Backup'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
