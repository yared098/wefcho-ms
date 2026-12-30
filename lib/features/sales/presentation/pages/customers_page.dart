import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';

import '../../../../core/constants/app_modules.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/export/pdf_receipt_service.dart';
import '../../../../core/widgets/right_side_sheet.dart';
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
    final List<Customer> items = await _repo.listCustomers(
      query: _searchCtrl.text,
    );
    if (mounted) {
      setState(() {
        _customers = items;
        _loading = false;
      });
    }
  }

  Future<void> _showCustomerSheet({Customer? existing}) async {
    final AuthState auth = context.read<AuthCubit>().state;
    if (auth is! AuthAuthenticated) return;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();
    final TextEditingController nameCtrl = TextEditingController(
      text: existing?.fullName ?? '',
    );
    final TextEditingController phoneCtrl = TextEditingController(
      text: existing?.phoneNumber ?? '',
    );
    final TextEditingController addressCtrl = TextEditingController(
      text: existing?.address ?? '',
    );
    final TextEditingController notesCtrl = TextEditingController(
      text: existing?.notes ?? '',
    );

    final bool? saved = await showRightSideSheet<bool>(
      context: context,
      width: 460,
      title: existing == null ? l10n.custRegister : l10n.custEdit,
      builder: (BuildContext ctx) => Column(
        children: <Widget>[
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    TextFormField(
                      controller: nameCtrl,
                      decoration: InputDecoration(
                        labelText: l10n.usersFullName,
                      ),
                      validator: (String? v) => (v == null || v.trim().isEmpty)
                          ? l10n.validationRequired
                          : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: phoneCtrl,
                      decoration: InputDecoration(
                        labelText: l10n.custPhone,
                        hintText: '09XXXXXXXX',
                      ),
                      validator: (String? v) {
                        final String s = (v ?? '').trim();
                        if (!RegExp(r'^(\+?\d{9,15}|0[79]\d{8})$')
                            .hasMatch(s)) {
                          return l10n.validationPhone;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: addressCtrl,
                      decoration: InputDecoration(labelText: l10n.custAddress),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: notesCtrl,
                      maxLines: 3,
                      decoration: InputDecoration(labelText: l10n.commonNotes),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(false),
                  child: Text(l10n.commonCancel),
                ),
                const SizedBox(width: 12),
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
          ),
        ],
      ),
    );
    if (saved == true) await _load();
  }

  Future<void> _showProfileSheet(Customer customer) async {
    final AuthState auth = context.read<AuthCubit>().state;
    if (auth is! AuthAuthenticated) return;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<SaleRecord> sales = await _repo.listSales(
      customerId: customer.id,
    );
    final List<CreditTransaction> credits = await _repo.listCredits(
      customerId: customer.id,
    );
    final List<PaymentRecord> payments = await _repo.listPayments(
      customerId: customer.id,
    );
    if (!mounted) return;
    final DateFormat fmt = DateFormat('yyyy-MM-dd');
    final String currency = auth.settings.currencyCode;

    await showRightSideSheet<void>(
      context: context,
      width: 600,
      title: '${customer.fullName} (${customer.phoneNumber})',
      builder: (BuildContext ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: DefaultTabController(
          length: 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      '${l10n.custOutstanding}: ${customer.outstandingBalance.toStringAsFixed(2)} $currency',
                      style: Theme.of(ctx).textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final bytes =
                          await PdfReceiptService.buildCustomerStatement(
                            settings: auth.settings,
                            customer: customer,
                            credits: credits,
                            payments: payments,
                          );
                      await Printing.layoutPdf(onLayout: (_) async => bytes);
                    },
                    icon: const Icon(Icons.picture_as_pdf_outlined),
                    label: Text(l10n.custPrintStatement),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TabBar(
                tabs: <Tab>[
                  Tab(text: l10n.custPurchasesTab),
                  Tab(text: l10n.custCreditsTab),
                  Tab(text: l10n.custPaymentsTab),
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
                          '${l10n.commonTotal}: ${credits[i].totalAmount.toStringAsFixed(2)} | ${l10n.custOutstanding}: ${credits[i].outstandingBalance.toStringAsFixed(2)}',
                        ),
                        subtitle: Text(
                          '${l10n.creditDueDate}: ${fmt.format(credits[i].dueDate)} • ${credits[i].status}',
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
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AuthState auth = context.watch<AuthCubit>().state;
    final String currency = auth is AuthAuthenticated
        ? auth.settings.currencyCode
        : 'ETB';
    final bool canCreate =
        auth is AuthAuthenticated && auth.canCreate(AppModules.customers);
    final bool canEdit =
        auth is AuthAuthenticated && auth.canEdit(AppModules.customers);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Wrap(
          spacing: 12,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            SizedBox(
              width: 280,
              child: TextField(
                controller: _searchCtrl,
                decoration: InputDecoration(
                  hintText: l10n.commonSearch,
                  prefixIcon: const Icon(Icons.search),
                ),
                onChanged: (_) => _load(),
              ),
            ),
            if (canCreate)
              FilledButton.icon(
                onPressed: () => _showCustomerSheet(),
                icon: const Icon(Icons.person_add_outlined),
                label: Text(l10n.custRegister),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _customers.isEmpty
              ? Center(child: Text(l10n.custNoCustomers))
              : Card(
                  child: MediaQuery.sizeOf(context).width < 640
                      ? ListView.separated(
                          padding: const EdgeInsets.all(8),
                          itemCount: _customers.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 6),
                          itemBuilder: (BuildContext context, int i) {
                            final Customer customer = _customers[i];
                            final bool hasBalance =
                                customer.outstandingBalance > 0;
                            return Card(
                              margin: EdgeInsets.zero,
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Row(
                                      children: <Widget>[
                                        Expanded(
                                          child: Text(
                                            customer.fullName,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleSmall
                                                ?.copyWith(
                                                  fontWeight: FontWeight.w700,
                                                ),
                                          ),
                                        ),
                                        if (canEdit)
                                          IconButton(
                                            visualDensity:
                                                VisualDensity.compact,
                                            tooltip: l10n.commonEdit,
                                            onPressed: () => _showCustomerSheet(
                                              existing: customer,
                                            ),
                                            icon: const Icon(
                                              Icons.edit_outlined,
                                              size: 19,
                                            ),
                                          ),
                                        IconButton(
                                          visualDensity: VisualDensity.compact,
                                          tooltip: l10n.custViewProfile,
                                          onPressed: () =>
                                              _showProfileSheet(customer),
                                          icon: const Icon(
                                            Icons.visibility_outlined,
                                            size: 19,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Text(
                                      customer.phoneNumber,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall,
                                    ),
                                    if (customer.address?.isNotEmpty == true)
                                      Text(
                                        customer.address!,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                    const SizedBox(height: 5),
                                    Text(
                                      '${l10n.custOutstanding}: ${customer.outstandingBalance.toStringAsFixed(2)} $currency',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: hasBalance
                                                ? Theme.of(context)
                                                      .colorScheme
                                                      .error
                                                : null,
                                            fontWeight: hasBalance
                                                ? FontWeight.w700
                                                : FontWeight.normal,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        )
                      : SingleChildScrollView(
                          padding: const EdgeInsets.all(16),
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: DataTable(
                              columns: <DataColumn>[
                                DataColumn(label: Text(l10n.usersFullName)),
                                DataColumn(label: Text(l10n.custPhone)),
                                DataColumn(label: Text(l10n.custAddress)),
                                DataColumn(
                                  label: Text(
                                    '${l10n.custOutstanding} ($currency)',
                                  ),
                                ),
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
                                              ? Theme.of(context)
                                                    .colorScheme
                                                    .error
                                              : null,
                                        ),
                                      ),
                                    ),
                                    DataCell(
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: <Widget>[
                                          IconButton(
                                            tooltip: l10n.custViewProfile,
                                            icon: const Icon(
                                              Icons.visibility_outlined,
                                              size: 20,
                                            ),
                                            onPressed: () =>
                                                _showProfileSheet(c),
                                          ),
                                          if (canEdit)
                                            IconButton(
                                              tooltip: l10n.commonEdit,
                                              icon: const Icon(
                                                Icons.edit_outlined,
                                                size: 20,
                                              ),
                                              onPressed: () =>
                                                  _showCustomerSheet(
                                                    existing: c,
                                                  ),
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
        ),
      ],
    );
  }
}
