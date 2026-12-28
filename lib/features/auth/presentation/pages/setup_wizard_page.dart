import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/localization/locale_cubit.dart';
import '../../../../core/localization/supported_locales.dart';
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
  final TextEditingController _businessNameController =
      TextEditingController(text: 'Wefcho');
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  String _currencyCode = 'ETB';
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

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primaryContainer,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              Icons.warehouse_rounded,
                              color: theme.colorScheme.primary,
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  l10n.setupWizardTitle,
                                  style:
                                      theme.textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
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
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: TextFormField(
                              controller: _businessNameController,
                              decoration: InputDecoration(
                                labelText: l10n.setupBusinessName,
                              ),
                              validator: (String? v) =>
                                  (v == null || v.trim().isEmpty)
                                      ? l10n.validationRequired
                                      : null,
                            ),
                          ),
                          const SizedBox(width: 16),
                          SizedBox(
                            width: 160,
                            child: DropdownButtonFormField<String>(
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
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: TextFormField(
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
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: TextFormField(
                              controller: _addressController,
                              decoration: InputDecoration(
                                labelText: l10n.setupAddressOptional,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 32),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: TextFormField(
                              controller: _fullNameController,
                              decoration: InputDecoration(
                                labelText: l10n.setupAdminFullName,
                              ),
                              validator: (String? v) =>
                                  (v == null || v.trim().isEmpty)
                                      ? l10n.validationRequired
                                      : null,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: TextFormField(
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
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: TextFormField(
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
                              validator: (String? v) =>
                                  (v == null || v.length < 6)
                                      ? l10n.validationMinLength(6)
                                      : null,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: TextFormField(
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
                        ],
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
