import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';

import '../../../../core/constants/app_modules.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/export/pdf_receipt_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/bloc/auth_cubit.dart';
import '../../data/repositories/sales_repository.dart';
import '../../domain/entities/sales_entities.dart';

class CustomersPage extends StatefulWidget {
  const CustomersPage({super.key});

  @override
  State<CustomersPage> createState() => _CustomersPageState();
}

class _CustomersPageState extends State<CustomersPage> {
  final SalesRepository _repo = sl<SalesRepository>();
  final TextEditingController _searchCtrl = TextEditingController();
  bool _loading = true;
  List<Customer> _customers = <Customer>[];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final List<Customer> items =
        await _repo.listCustomers(query: _searchCtrl.text);
    if (mounted) {
      setState(() {
        _customers = items;
        _loading = false;
      });
    }
  }

  Future<void> _showCustomerDialog({Customer? existing}) async {
    final AuthState auth = context.read<AuthCubit>().state;
    if (auth is! AuthAuthenticated) return;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();
    final TextEditingController nameCtrl =
        TextEditingController(text: existing?.fullName ?? '');
    final TextEditingController phoneCtrl =
        TextEditingController(text: existing?.phoneNumber ?? '');
    final TextEditingController addressCtrl =
        TextEditingController(text: existing?.address ?? '');
    final TextEditingController notesCtrl =
        TextEditingController(text: existing?.notes ?? '');

    final bool? saved = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: Text(
          existing == null ? 'Register Customer' : 'Edit Customer',
        ),
        content: SizedBox(
          width: 440,
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                TextFormField(
                  controller: nameCtrl,
                  decoration: InputDecoration(labelText: l10n.usersFullName),
                  validator: (String? v) => (v == null || v.trim().isEmpty)
                      ? l10n.validationRequired
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: phoneCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Phone Number',
                    hintText: '09XXXXXXXX',
                  ),
                  validator: (String? v) {
                    final String s = (v ?? '').trim();
                    if (!RegExp(r'^(\+?\d{9,15}|0[79]\d{8})$').hasMatch(s)) {
                      return l10n.validationPhone;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: addressCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Address (Optional)',
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: notesCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Notes'),
                ),
              ],
            ),
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              if (existing == null) {
                await _repo.createCustomer(
                  fullName: nameCtrl.text,
                  phoneNumber: phoneCtrl.text,
                  address: addressCtrl.text,
                  notes: notesCtrl.text,
                  actorUserId: auth.user.id,
                );
              } else {
                await _repo.updateCustomer(
                  id: existing.id,
                  fullName: nameCtrl.text,
                  phoneNumber: phoneCtrl.text,
                  address: addressCtrl.text,
                  notes: notesCtrl.text,
                  actorUserId: auth.user.id,
                );
              }
              if (ctx.mounted) Navigator.of(ctx).pop(true);
            },
            child: Text(l10n.commonSave),
          ),
        ],
      ),
    );
    if (saved == true) await _load();
  }

  Future<void> _showProfileDialog(Customer customer) async {
    final AuthState auth = context.read<AuthCubit>().state;
    if (auth is! AuthAuthenticated) return;
    final List<SaleRecord> sales =
        await _repo.listSales(customerId: customer.id);
    final List<CreditTransaction> credits =
        await _repo.listCredits(customerId: customer.id);
    final List<PaymentRecord> payments =
        await _repo.listPayments(customerId: customer.id);
    if (!mounted) return;
    final DateFormat fmt = DateFormat('yyyy-MM-dd');
    final String currency = auth.settings.currencyCode;

    await showDialog<void>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: Text('${customer.fullName} (${customer.phoneNumber})'),
        content: SizedBox(
          width: 680,
          height: 460,
          child: DefaultTabController(
            length: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Outstanding Balance: ${customer.outstandingBalance.toStringAsFixed(2)} $currency',
                  style: Theme.of(ctx).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                const TabBar(
                  tabs: <Tab>[
                    Tab(text: 'Purchases'),
                    Tab(text: 'Credits'),
                    Tab(text: 'Payments'),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: <Widget>[
                      ListView.builder(
                        itemCount: sales.length,
                        itemBuilder: (_, int i) => ListTile(
                          title: Text(sales[i].receiptNumber),
                          subtitle: Text(fmt.format(sales[i].saleDate)),
                          trailing: Text(
                            '${sales[i].totalAmount.toStringAsFixed(2)} $currency',
                          ),
                        ),
                      ),
                      ListView.builder(
                        itemCount: credits.length,
                        itemBuilder: (_, int i) => ListTile(
                          title: Text(
                            'Total: ${credits[i].totalAmount.toStringAsFixed(2)} | Bal: ${credits[i].outstandingBalance.toStringAsFixed(2)}',
                          ),
                          subtitle: Text(
                            'Due: ${fmt.format(credits[i].dueDate)} • ${credits[i].status}',
                          ),
                        ),
                      ),
                      ListView.builder(
                        itemCount: payments.length,
                        itemBuilder: (_, int i) => ListTile(
                          title: Text(payments[i].receiptNumber),
                          subtitle: Text(fmt.format(payments[i].paymentDate)),
                          trailing: Text(
                            '${payments[i].amount.toStringAsFixed(2)} $currency',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: <Widget>[
          OutlinedButton.icon(
            onPressed: () async {
              final bytes = await PdfReceiptService.buildCustomerStatement(
                settings: auth.settings,
                customer: customer,
                credits: credits,
                payments: payments,
              );
              await Printing.layoutPdf(onLayout: (_) async => bytes);
            },
            icon: const Icon(Icons.picture_as_pdf_outlined),
            label: const Text('Print Statement'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(AppLocalizations.of(context).commonClose),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AuthState auth = context.watch<AuthCubit>().state;
    final String currency =
        auth is AuthAuthenticated ? auth.settings.currencyCode : 'ETB';
    final bool canCreate =
        auth is AuthAuthenticated && auth.canCreate(AppModules.customers);
    final bool canEdit =
        auth is AuthAuthenticated && auth.canEdit(AppModules.customers);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            SizedBox(
              width: 320,
              child: TextField(
                controller: _searchCtrl,
                decoration: InputDecoration(
                  hintText: '${l10n.commonSearch} (name or phone)',
                  prefixIcon: const Icon(Icons.search),
                ),
                onChanged: (_) => _load(),
              ),
            ),
            const Spacer(),
            if (canCreate)
              FilledButton.icon(
                onPressed: () => _showCustomerDialog(),
                icon: const Icon(Icons.person_add_outlined),
                label: const Text('Register Customer'),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _customers.isEmpty
                  ? const Center(child: Text('No customers registered'))
                  : Card(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: DataTable(
                          columns: <DataColumn>[
                            DataColumn(label: Text(l10n.usersFullName)),
                            const DataColumn(label: Text('Phone')),
                            const DataColumn(label: Text('Address')),
                            DataColumn(label: Text('Outstanding ($currency)')),
                            DataColumn(label: Text(l10n.commonActions)),
                          ],
                          rows: _customers.map((Customer c) {
                            return DataRow(
                              cells: <DataCell>[
                                DataCell(Text(c.fullName)),
                                DataCell(Text(c.phoneNumber)),
                                DataCell(Text(c.address ?? '-')),
                                DataCell(
                                  Text(
                                    c.outstandingBalance.toStringAsFixed(2),
                                    style: TextStyle(
                                      fontWeight: c.outstandingBalance > 0
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                      color: c.outstandingBalance > 0
                                          ? Theme.of(context).colorScheme.error
                                          : null,
                                    ),
                                  ),
                                ),
                                DataCell(
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: <Widget>[
                                      IconButton(
                                        tooltip: 'View Profile',
                                        icon: const Icon(
                                          Icons.visibility_outlined,
                                          size: 20,
                                        ),
                                        onPressed: () => _showProfileDialog(c),
                                      ),
                                      if (canEdit)
                                        IconButton(
                                          tooltip: l10n.commonEdit,
                                          icon: const Icon(
                                            Icons.edit_outlined,
                                            size: 20,
                                          ),
                                          onPressed: () =>
                                              _showCustomerDialog(existing: c),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                    ),
        ),
      ],
    );
  }
}
