import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:file_picker/file_picker.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/localization/locale_cubit.dart';
import '../../../../core/localization/supported_locales.dart';
import '../../../../core/storage/app_storage_paths.dart';
import '../../../../core/widgets/app_logo.dart';
import '../../../../l10n/app_localizations.dart';
import '../bloc/auth_cubit.dart';

/// First-time application setup wizard.
/// Collects business profile, currency, and creates the initial Administrator.
class SetupWizardPage extends StatefulWidget {
  const SetupWizardPage({super.key});

  @override
  State<SetupWizardPage> createState() => _SetupWizardPageState();
}

class _SetupWizardPageState extends State<SetupWizardPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _businessNameController = TextEditingController(
    text: 'Wefcho',
  );
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  String _currencyCode = 'ETB';
  String? _storageParentPath;
  bool _obscurePassword = true;
  bool _submitting = false;
  String? _errorText;

  @override
  void dispose() {
    _businessNameController.dispose();
    _fullNameController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _submitting = true;
      _errorText = null;
    });
    try {
      if (_storageParentPath != null) {
        await sl<AppStoragePaths>().moveToParentDirectory(
          _storageParentPath!,
          database: sl<AppDatabase>(),
        );
      }
      if (!mounted) return;
      await context.read<AuthCubit>().completeInitialSetup(
        businessName: _businessNameController.text,
        adminFullName: _fullNameController.text,
        username: _usernameController.text,
        password: _passwordController.text,
        phoneNumber: _phoneController.text,
        address: _addressController.text,
        currencyCode: _currencyCode,
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorText = e.toString();
          _submitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final Locale currentLocale = context.watch<LocaleCubit>().state;

    final bool isNarrow = MediaQuery.sizeOf(context).width < 600;

    Widget pairFields(Widget first, Widget second) {
      if (isNarrow) {
        return Column(
          children: <Widget>[first, const SizedBox(height: 16), second],
        );
      }
      return Row(
        children: <Widget>[
          Expanded(child: first),
          const SizedBox(width: 16),
          Expanded(child: second),
        ],
      );
    }

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(isNarrow ? 12 : 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Card(
              child: Padding(
                padding: EdgeInsets.all(isNarrow ? 20 : 32),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Wrap(
                        spacing: 16,
                        runSpacing: 12,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: <Widget>[
                          const AppLogo(size: 52, borderRadius: 12),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 320),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  l10n.setupWizardTitle,
                                  style: theme.textTheme.headlineSmall
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                Text(
                                  l10n.setupWizardSubtitle,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            width: 180,
                            child: DropdownButtonFormField<String>(
                              initialValue: currentLocale.languageCode,
                              decoration: InputDecoration(
                                labelText: l10n.settingsLanguage,
                                isDense: true,
                              ),
                              items: SupportedLocales.all.map((Locale locale) {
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
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      if (_errorText != null) ...<Widget>[
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.errorContainer,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            _errorText!,
                            style: TextStyle(
                              color: theme.colorScheme.onErrorContainer,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      pairFields(
                        TextFormField(
                          controller: _businessNameController,
                          decoration: InputDecoration(
                            labelText: l10n.setupBusinessName,
                          ),
                          validator: (String? v) =>
                              (v == null || v.trim().isEmpty)
                              ? l10n.validationRequired
                              : null,
                        ),
                        DropdownButtonFormField<String>(
                          initialValue: _currencyCode,
                          decoration: InputDecoration(
                            labelText: l10n.setupCurrency,
                          ),
                          items: const <DropdownMenuItem<String>>[
                            DropdownMenuItem<String>(
                              value: 'ETB',
                              child: Text('ETB'),
                            ),
                            DropdownMenuItem<String>(
                              value: 'USD',
                              child: Text('USD'),
                            ),
                            DropdownMenuItem<String>(
                              value: 'EUR',
                              child: Text('EUR'),
                            ),
                          ],
                          onChanged: (String? value) {
                            if (value != null) {
                              setState(() => _currencyCode = value);
                            }
                          },
                        ),
                      ),
                      const SizedBox(height: 16),
                      pairFields(
                        TextFormField(
                          controller: _phoneController,
                          decoration: InputDecoration(
                            labelText: l10n.setupPhoneNumber,
                            hintText: '09XXXXXXXX',
                          ),
                          validator: (String? v) =>
                              (v == null || v.trim().length < 9)
                              ? l10n.validationPhone
                              : null,
                        ),
                        TextFormField(
                          controller: _addressController,
                          decoration: InputDecoration(
                            labelText: l10n.setupAddressOptional,
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: theme.colorScheme.outlineVariant,
                          ),
                          borderRadius: BorderRadius.circular(14),
                          color: theme.colorScheme.surfaceContainerLow,
                        ),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final Widget details = Row(
                              children: [
                                Icon(
                                  Icons.folder_outlined,
                                  color: theme.colorScheme.primary,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        l10n.setupStorageTitle,
                                        style: theme.textTheme.titleSmall
                                            ?.copyWith(
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        Platform.isAndroid
                                            ? l10n.setupStorageAndroidInfo
                                            : l10n.setupStorageFolderInfo,
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: theme
                                                  .colorScheme
                                                  .onSurfaceVariant,
                                            ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        Platform.isAndroid
                                            ? l10n.setupStorageDefault
                                            : _storageParentPath ??
                                                  l10n.setupStorageDefault,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: theme
                                                  .colorScheme
                                                  .onSurfaceVariant,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            );
                            final Widget chooseButton = OutlinedButton.icon(
                              onPressed: _submitting
                                  ? null
                                  : () async {
                                      final Uri? selected =
                                          await FilePicker.pickDirectory();
                                      if (selected != null && mounted) {
                                        setState(
                                          () => _storageParentPath = selected
                                              .toFilePath(),
                                        );
                                      }
                                    },
                              icon: const Icon(Icons.folder_open_outlined),
                              label: Text(l10n.setupStorageChoose),
                            );
                            if (constraints.maxWidth < 520) {
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  details,
                                  const SizedBox(height: 12),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: Platform.isAndroid
                                        ? const SizedBox.shrink()
                                        : chooseButton,
                                  ),
                                ],
                              );
                            }
                            return Row(
                              children: [
                                Expanded(child: details),
                                const SizedBox(width: 12),
                                if (!Platform.isAndroid) chooseButton,
                              ],
                            );
                          },
                        ),
                      ),
                      const Divider(height: 32),
                      pairFields(
                        TextFormField(
                          controller: _fullNameController,
                          decoration: InputDecoration(
                            labelText: l10n.setupAdminFullName,
                          ),
                          validator: (String? v) =>
                              (v == null || v.trim().isEmpty)
                              ? l10n.validationRequired
                              : null,
                        ),
                        TextFormField(
                          controller: _usernameController,
                          decoration: InputDecoration(
                            labelText: l10n.authUsername,
                          ),
                          validator: (String? v) =>
                              (v == null || v.trim().length < 3)
                              ? l10n.validationMinLength(3)
                              : null,
                        ),
                      ),
                      const SizedBox(height: 16),
                      pairFields(
                        TextFormField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          decoration: InputDecoration(
                            labelText: l10n.authPassword,
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                              onPressed: () => setState(
                                () => _obscurePassword = !_obscurePassword,
                              ),
                            ),
                          ),
                          validator: (String? v) => (v == null || v.length < 6)
                              ? l10n.validationMinLength(6)
                              : null,
                        ),
                        TextFormField(
                          controller: _confirmPasswordController,
                          obscureText: _obscurePassword,
                          decoration: InputDecoration(
                            labelText: l10n.setupConfirmPassword,
                          ),
                          validator: (String? v) =>
                              v != _passwordController.text
                              ? l10n.validationPasswordMismatch
                              : null,
                        ),
                      ),
                      const SizedBox(height: 28),
                      FilledButton.icon(
                        onPressed: _submitting ? null : _submit,
                        icon: _submitting
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.check_circle_outline),
                        label: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Text(l10n.setupCompleteButton),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
