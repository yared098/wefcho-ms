import 'dart:io';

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
import '../../data/data_cleanup_service.dart';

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
  int _retentionMonths = 3;
  bool _customCutoffEnabled = false;
  DateTime? _customCutoff;
  bool _cleanupBusy = false;
  final Set<String> _cleanupTargets = <String>{
    CleanupTargets.stockMovements,
    CleanupTargets.sales,
    CleanupTargets.payments,
    CleanupTargets.auditLogs,
  };

  @override
  void initState() {
    super.initState();
    _loadCleanupPreference();
  }

  Future<void> _loadCleanupPreference() async {
    final int months = await sl<DataCleanupService>().loadRetentionMonths();
    if (!mounted) return;
    setState(() => _retentionMonths = months == 1 ? 1 : 3);
  }

  DateTime _monthsAgo(int months) {
    final DateTime now = DateTime.now();
    final int monthIndex = now.year * 12 + now.month - 1 - months;
    final int year = monthIndex ~/ 12;
    final int month = monthIndex % 12 + 1;
    final int day = now.day < DateTime(year, month + 1, 0).day
        ? now.day
        : DateTime(year, month + 1, 0).day;
    return DateTime(year, month, day);
  }

  DateTime get _cleanupCutoff => _customCutoffEnabled && _customCutoff != null
      ? _customCutoff!
      : _monthsAgo(_retentionMonths);

  Future<void> _chooseCustomCutoff() async {
    final DateTime now = DateTime.now();
    final DateTime? selected = await showDatePicker(
      context: context,
      initialDate: _customCutoff ?? now,
      firstDate: DateTime(2000),
      lastDate: now,
    );
    if (selected != null && mounted) {
      setState(() {
        _customCutoffEnabled = true;
        _customCutoff = selected;
      });
    }
  }

  Future<void> _reviewCleanup(AppLocalizations l10n) async {
    if (_cleanupTargets.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.cleanupNoneSelected)));
      return;
    }
    if (_customCutoffEnabled && _customCutoff == null) {
      await _chooseCustomCutoff();
      if (_customCutoff == null) return;
    }
    setState(() => _cleanupBusy = true);
    try {
      final CleanupPreview preview = await sl<DataCleanupService>().preview(
        cutoff: _cleanupCutoff,
        targets: _cleanupTargets,
      );
      if (!mounted) return;
      if (preview.total == 0) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.cleanupNoRecords)));
        return;
      }
      bool acknowledged = false;
      final bool? confirmed = await showDialog<bool>(
        context: context,
        builder: (BuildContext dialogContext) => StatefulBuilder(
          builder: (BuildContext context, StateSetter setDialogState) =>
              AlertDialog(
                title: Text(l10n.cleanupConfirmTitle),
                content: SizedBox(
                  width: 460,
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          '${l10n.cleanupChooseDate} ${DateFormat.yMMMd().format(_cleanupCutoff)}',
                        ),
                        const SizedBox(height: 12),
                        _CleanupCountRow(
                          label: l10n.navStockMovements,
                          count: preview.stockMovements,
                        ),
                        _CleanupCountRow(
                          label: l10n.cleanupSalesDetails,
                          count: preview.sales,
                        ),
                        _CleanupCountRow(
                          label: l10n.navPayments,
                          count: preview.payments,
                        ),
                        _CleanupCountRow(
                          label: l10n.cleanupAuditLogs,
                          count: preview.auditLogs,
                        ),
                        if (preview.credits > 0)
                          _CleanupCountRow(
                            label: l10n.navCustomerCredits,
                            count: preview.credits,
                          ),
                        const Divider(),
                        _CleanupCountRow(
                          label: l10n.commonTotal,
                          count: preview.total,
                          bold: true,
                        ),
                        const SizedBox(height: 8),
                        Text(l10n.cleanupRisksBody),
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          value: acknowledged,
                          title: Text(l10n.cleanupAcknowledge),
                          controlAffinity: ListTileControlAffinity.leading,
                          onChanged: (bool? value) => setDialogState(
                            () => acknowledged = value ?? false,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                actions: <Widget>[
                  TextButton(
                    onPressed: () => Navigator.pop(dialogContext, false),
                    child: Text(l10n.commonCancel),
                  ),
                  FilledButton.icon(
                    onPressed: acknowledged
                        ? () => Navigator.pop(dialogContext, true)
                        : null,
                    icon: const Icon(Icons.delete_forever_outlined),
                    label: Text(l10n.cleanupDelete),
                  ),
                ],
              ),
        ),
      );
      if (confirmed != true || !mounted) return;
      await sl<DataCleanupService>().clearBefore(
        cutoff: _cleanupCutoff,
        targets: _cleanupTargets,
      );
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.cleanupDone)));
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.toString())));
      }
    } finally {
      if (mounted) setState(() => _cleanupBusy = false);
    }
  }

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
                  final double cardPadding = constraints.maxWidth < 600
                      ? 16
                      : 24;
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
                              padding: EdgeInsets.all(cardPadding),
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
                              padding: EdgeInsets.all(cardPadding),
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
                              padding: EdgeInsets.all(cardPadding),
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
                                          late final String path;
                                          if (Platform.isAndroid) {
                                            final String backupPath =
                                                await sl<BackupService>()
                                                    .createBackup();
                                            final Uri? saved =
                                                await FilePicker.saveFileFromStream(
                                                  fileName: backupPath
                                                      .split(
                                                        Platform.pathSeparator,
                                                      )
                                                      .last,
                                                  data: File(backupPath)
                                                      .openRead()
                                                      .map(Uint8List.fromList),
                                                  dialogTitle:
                                                      l10n.setExportBackup,
                                                );
                                            if (saved == null) return;
                                            path = saved.toString();
                                          } else {
                                            final Uri? selected =
                                                await FilePicker.pickDirectory();
                                            if (selected == null) return;
                                            path = await sl<BackupService>()
                                                .createBackup(
                                                  targetDirectory: selected
                                                      .toFilePath(),
                                                );
                                          }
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
                                          final PlatformFile? file =
                                              await FilePicker.pickFile();
                                          if (file == null) return;
                                          try {
                                            final String? sourcePath =
                                                file.path;
                                            if (sourcePath == null) return;
                                            await sl<BackupService>()
                                                .restoreBackup(sourcePath);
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
                            padding: EdgeInsets.all(cardPadding),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                _SectionHeading(
                                  icon: Icons.cleaning_services_outlined,
                                  title: l10n.cleanupTitle,
                                  subtitle: l10n.cleanupSubtitle,
                                ),
                                const SizedBox(height: 16),
                                Text(l10n.cleanupRetention),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: <Widget>[
                                    ChoiceChip(
                                      label: Text(l10n.cleanupOneMonth),
                                      selected:
                                          !_customCutoffEnabled &&
                                          _retentionMonths == 1,
                                      onSelected: (bool selected) async {
                                        if (!selected) return;
                                        setState(() {
                                          _customCutoffEnabled = false;
                                          _retentionMonths = 1;
                                        });
                                        await sl<DataCleanupService>()
                                            .saveRetentionMonths(1);
                                      },
                                    ),
                                    ChoiceChip(
                                      label: Text(l10n.cleanupThreeMonths),
                                      selected:
                                          !_customCutoffEnabled &&
                                          _retentionMonths == 3,
                                      onSelected: (bool selected) async {
                                        if (!selected) return;
                                        setState(() {
                                          _customCutoffEnabled = false;
                                          _retentionMonths = 3;
                                        });
                                        await sl<DataCleanupService>()
                                            .saveRetentionMonths(3);
                                      },
                                    ),
                                    ChoiceChip(
                                      label: Text(l10n.cleanupCustomDate),
                                      selected: _customCutoffEnabled,
                                      onSelected: (bool selected) async {
                                        if (selected) {
                                          await _chooseCustomCutoff();
                                        }
                                      },
                                    ),
                                  ],
                                ),
                                if (_customCutoffEnabled &&
                                    _customCutoff != null) ...<Widget>[
                                  const SizedBox(height: 8),
                                  OutlinedButton.icon(
                                    onPressed: _chooseCustomCutoff,
                                    icon: const Icon(
                                      Icons.calendar_month_outlined,
                                    ),
                                    label: Text(
                                      '${l10n.cleanupChooseDate} ${DateFormat.yMMMd().format(_customCutoff!)}',
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 12),
                                _CleanupTargetTile(
                                  title: l10n.navStockMovements,
                                  value: _cleanupTargets.contains(
                                    CleanupTargets.stockMovements,
                                  ),
                                  onChanged: (bool value) => setState(
                                    () => value
                                        ? _cleanupTargets.add(
                                            CleanupTargets.stockMovements,
                                          )
                                        : _cleanupTargets.remove(
                                            CleanupTargets.stockMovements,
                                          ),
                                  ),
                                ),
                                _CleanupTargetTile(
                                  title: l10n.cleanupSalesDetails,
                                  value: _cleanupTargets.contains(
                                    CleanupTargets.sales,
                                  ),
                                  onChanged: (bool value) => setState(
                                    () => value
                                        ? _cleanupTargets.add(
                                            CleanupTargets.sales,
                                          )
                                        : _cleanupTargets.remove(
                                            CleanupTargets.sales,
                                          ),
                                  ),
                                ),
                                _CleanupTargetTile(
                                  title: l10n.navPayments,
                                  value: _cleanupTargets.contains(
                                    CleanupTargets.payments,
                                  ),
                                  onChanged: (bool value) => setState(
                                    () => value
                                        ? _cleanupTargets.add(
                                            CleanupTargets.payments,
                                          )
                                        : _cleanupTargets.remove(
                                            CleanupTargets.payments,
                                          ),
                                  ),
                                ),
                                _CleanupTargetTile(
                                  title: l10n.cleanupAuditLogs,
                                  value: _cleanupTargets.contains(
                                    CleanupTargets.auditLogs,
                                  ),
                                  onChanged: (bool value) => setState(
                                    () => value
                                        ? _cleanupTargets.add(
                                            CleanupTargets.auditLogs,
                                          )
                                        : _cleanupTargets.remove(
                                            CleanupTargets.auditLogs,
                                          ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                _CleanupInfoBox(
                                  icon: Icons.check_circle_outline,
                                  title: l10n.cleanupBenefits,
                                  body: l10n.cleanupBenefitsBody,
                                  color: theme.colorScheme.primary,
                                ),
                                const SizedBox(height: 8),
                                _CleanupInfoBox(
                                  icon: Icons.warning_amber_rounded,
                                  title: l10n.cleanupRisks,
                                  body: l10n.cleanupRisksBody,
                                  color: theme.colorScheme.error,
                                ),
                                const SizedBox(height: 16),
                                FilledButton.icon(
                                  onPressed: _cleanupBusy
                                      ? null
                                      : () => _reviewCleanup(l10n),
                                  icon: _cleanupBusy
                                      ? const SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : const Icon(Icons.preview_outlined),
                                  label: Text(l10n.cleanupReview),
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
                            padding: EdgeInsets.all(cardPadding),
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

class _CleanupTargetTile extends StatelessWidget {
  const _CleanupTargetTile({
    required this.title,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => CheckboxListTile(
    contentPadding: EdgeInsets.zero,
    dense: true,
    title: Text(title),
    value: value,
    onChanged: (bool? checked) => onChanged(checked ?? false),
  );
}

class _CleanupInfoBox extends StatelessWidget {
  const _CleanupInfoBox({
    required this.icon,
    required this.title,
    required this.body,
    required this.color,
  });

  final IconData icon;
  final String title;
  final String body;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: color.withValues(alpha: 0.28)),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                style: TextStyle(color: color, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 3),
              Text(body, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ],
    ),
  );
}

class _CleanupCountRow extends StatelessWidget {
  const _CleanupCountRow({
    required this.label,
    required this.count,
    this.bold = false,
  });

  final String label;
  final int count;
  final bool bold;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      children: <Widget>[
        Expanded(
          child: Text(
            label,
            style: bold ? const TextStyle(fontWeight: FontWeight.w700) : null,
          ),
        ),
        Text(
          '$count',
          style: bold ? const TextStyle(fontWeight: FontWeight.w700) : null,
        ),
      ],
    ),
  );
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
