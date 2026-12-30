import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/services.dart';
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

  Future<void> _saveBusinessConfig(
    AuthAuthenticated auth,
    AppLocalizations l10n,
  ) async {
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
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.setSaved)));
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
          constraints: const BoxConstraints(maxWidth: 1240),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Card(
                color: theme.colorScheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 22,
                  ),
                  child: Row(
                    children: <Widget>[
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surface.withValues(
                            alpha: 0.72,
                          ),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Icon(
                          Icons.tune_rounded,
                          size: 30,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: 18),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.settingsTitle,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                color: theme.colorScheme.onPrimaryContainer,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              l10n.settingsSubtitle,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onPrimaryContainer,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  final bool wide = constraints.maxWidth >= 920;
                  final double cardWidth = wide
                      ? (constraints.maxWidth - 16) / 2
                      : constraints.maxWidth;
                  return Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: <Widget>[
                      if (authState is AuthAuthenticated)
                        SizedBox(
                          width: cardWidth,
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  _SectionHeading(
                                    icon: Icons.language_outlined,
                                    title: l10n.settingsAppearance,
                                  ),
                                  const SizedBox(height: 16),
                                  Text(l10n.settingsLanguage),
                                  const SizedBox(height: 8),
                                  DropdownButtonFormField<String>(
                                    initialValue: currentLocale.languageCode,
                                    items: SupportedLocales.all.map((
                                      Locale locale,
                                    ) {
                                      return DropdownMenuItem<String>(
                                        value: locale.languageCode,
                                        child: Text(
                                          SupportedLocales.displayNames[locale
                                                  .languageCode] ??
                                              locale.languageCode,
                                        ),
                                      );
                                    }).toList(),
                                    onChanged: (String? code) {
                                      if (code != null) {
                                        context.read<LocaleCubit>().setLocale(
                                          SupportedLocales.fromCode(code),
                                        );
                                      }
                                    },
                                  ),
                                  const SizedBox(height: 20),
                                  Text(l10n.settingsTheme),
                                  const SizedBox(height: 8),
                                  SegmentedButton<ThemeMode>(
                                    segments: <ButtonSegment<ThemeMode>>[
                                      ButtonSegment<ThemeMode>(
                                        value: ThemeMode.light,
                                        icon: const Icon(
                                          Icons.light_mode_outlined,
                                        ),
                                        label: Text(l10n.themeLight),
                                      ),
                                      ButtonSegment<ThemeMode>(
                                        value: ThemeMode.dark,
                                        icon: const Icon(
                                          Icons.dark_mode_outlined,
                                        ),
                                        label: Text(l10n.themeDark),
                                      ),
                                      ButtonSegment<ThemeMode>(
                                        value: ThemeMode.system,
                                        icon: const Icon(
                                          Icons.brightness_auto_outlined,
                                        ),
                                        label: Text(l10n.themeSystem),
                                      ),
                                    ],
                                    selected: <ThemeMode>{currentTheme},
                                    onSelectionChanged:
                                        (Set<ThemeMode> selected) {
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
                        ),
                      if (authState is AuthAuthenticated)
                        SizedBox(
                          width: cardWidth,
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  _SectionHeading(
                                    icon: Icons.storefront_outlined,
                                    title: l10n.setBusinessConfig,
                                  ),
                                  const SizedBox(height: 18),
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
                                          decoration: InputDecoration(
                                            labelText: l10n.setReminderDays,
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
                                    title: Text(l10n.setAllowNegativeStock),
                                    value: _allowNegativeStock,
                                    onChanged: (bool v) =>
                                        setState(() => _allowNegativeStock = v),
                                  ),
                                  SwitchListTile(
                                    contentPadding: EdgeInsets.zero,
                                    title: Text(l10n.setAutoBackup),
                                    value: _autoBackupEnabled,
                                    onChanged: (bool v) =>
                                        setState(() => _autoBackupEnabled = v),
                                  ),
                                  const SizedBox(height: 12),
                                  FilledButton.icon(
                                    onPressed: () =>
                                        _saveBusinessConfig(authState, l10n),
                                    icon: const Icon(Icons.save_outlined),
                                    label: Text(l10n.commonSave),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      if (authState is AuthAuthenticated)
                        SizedBox(
                          width: cardWidth,
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  _SectionHeading(
                                    icon: Icons.cloud_outlined,
                                    title: l10n.setBackupTitle,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    authState.settings.lastBackupAt != null
                                        ? DateFormat('yyyy-MM-dd HH:mm').format(
                                            authState.settings.lastBackupAt!,
                                          )
                                        : l10n.setNoBackupYet,
                                  ),
                                  const SizedBox(height: 16),
                                  Wrap(
                                    spacing: 12,
                                    runSpacing: 12,
                                    children: <Widget>[
                                      FilledButton.tonalIcon(
                                        onPressed: () async {
                                          final AuthCubit authCubit = context
                                              .read<AuthCubit>();
                                          final ScaffoldMessengerState
                                          messenger = ScaffoldMessenger.of(
                                            context,
                                          );
                                          final String path =
                                              await sl<BackupService>()
                                                  .createBackup();
                                          await authCubit.refreshSettings();
                                          messenger.showSnackBar(
                                            SnackBar(content: Text(path)),
                                          );
                                        },
                                        icon: const Icon(Icons.backup_outlined),
                                        label: Text(l10n.setCreateBackup),
                                      ),
                                      OutlinedButton.icon(
                                        onPressed: () async {
                                          final AuthCubit authCubit = context
                                              .read<AuthCubit>();
                                          final ScaffoldMessengerState
                                          messenger = ScaffoldMessenger.of(
                                            context,
                                          );
                                          // ignore: deprecated_member_use
                                          final String? dir =
                                              // ignore: deprecated_member_use
                                              await FilePicker.getDirectoryPath();
                                          if (dir == null) return;
                                          final String path =
                                              await sl<BackupService>()
                                                  .createBackup(
                                                    targetDirectory: dir,
                                                  );
                                          await authCubit.refreshSettings();
                                          messenger.showSnackBar(
                                            SnackBar(content: Text(path)),
                                          );
                                        },
                                        icon: const Icon(
                                          Icons.folder_open_outlined,
                                        ),
                                        label: Text(l10n.setExportBackup),
                                      ),
                                      OutlinedButton.icon(
                                        onPressed: () async {
                                          final ScaffoldMessengerState
                                          messenger = ScaffoldMessenger.of(
                                            context,
                                          );
                                          final List<PlatformFile> files =
                                              await FilePicker.pickFiles();
                                          if (files.isEmpty ||
                                              files.first.path == null) {
                                            return;
                                          }
                                          try {
                                            await sl<BackupService>()
                                                .restoreBackup(
                                                  files.first.path!,
                                                );
                                            messenger.showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  l10n.setRestoreBackup,
                                                ),
                                              ),
                                            );
                                          } catch (e) {
                                            messenger.showSnackBar(
                                              SnackBar(
                                                content: Text(e.toString()),
                                              ),
                                            );
                                          }
                                        },
                                        icon: const Icon(
                                          Icons.restore_outlined,
                                        ),
                                        label: Text(l10n.setRestoreBackup),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      SizedBox(
                        width: cardWidth,
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                _SectionHeading(
                                  icon: Icons.support_agent_outlined,
                                  title: l10n.helpTitle,
                                  subtitle: l10n.helpSubtitle,
                                ),
                                const SizedBox(height: 12),
                                _HelpContactRow(
                                  icon: Icons.email_outlined,
                                  label: l10n.helpEmail,
                                  value: 'yades.dev@gmail.com',
                                  copiedMessage: l10n.helpCopied,
                                  copyLabel: l10n.helpCopy,
                                ),
                                const Divider(height: 1),
                                _HelpContactRow(
                                  icon: Icons.phone_outlined,
                                  label: l10n.helpPhone,
                                  value: '+251988107722',
                                  copiedMessage: l10n.helpCopied,
                                  copyLabel: l10n.helpCopy,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.icon,
    required this.title,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(icon, color: theme.colorScheme.onPrimaryContainer),
        ),
        const SizedBox(width: 13),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _HelpContactRow extends StatelessWidget {
  const _HelpContactRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.copiedMessage,
    required this.copyLabel,
  });

  final IconData icon;
  final String label;
  final String value;
  final String copiedMessage;
  final String copyLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Icon(icon, color: theme.colorScheme.primary),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                SelectableText(
                  value,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: copyLabel,
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: value));
              if (!context.mounted) return;
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(copiedMessage)));
            },
            icon: const Icon(Icons.copy_outlined),
          ),
        ],
      ),
    );
  }
}
