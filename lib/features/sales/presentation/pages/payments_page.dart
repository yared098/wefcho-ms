import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/export/pdf_receipt_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../auth/presentation/bloc/auth_cubit.dart';
import '../../data/repositories/sales_repository.dart';
import '../../domain/entities/sales_entities.dart';

class PaymentsPage extends StatefulWidget {
  const PaymentsPage({super.key});

  @override
  State<PaymentsPage> createState() => _PaymentsPageState();
}

class _PaymentsPageState extends State<PaymentsPage> {
  final SalesRepository _repo = sl<SalesRepository>();
  final TextEditingController _searchCtrl = TextEditingController();
  bool _loading = true;
  List<PaymentRecord> _payments = <PaymentRecord>[];
  DateTime? _selectedDate;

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
    final List<PaymentRecord> items = await _repo.listPayments(
      query: _searchCtrl.text,
      date: _selectedDate,
    );
    if (mounted) {
      setState(() {
        _payments = items;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AuthState auth = context.watch<AuthCubit>().state;
    final String currency = auth is AuthAuthenticated
        ? auth.settings.currencyCode
        : 'ETB';
    final DateFormat fmt = DateFormat('yyyy-MM-dd HH:mm');
    final double searchWidth = MediaQuery.sizeOf(context).width < 400
        ? MediaQuery.sizeOf(context).width - 24
        : 320;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 10,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
              width: searchWidth,
              child: TextField(
                controller: _searchCtrl,
                decoration: InputDecoration(
                  hintText: l10n.commonSearch,
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchCtrl.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: l10n.commonClear,
                          onPressed: () {
                            _searchCtrl.clear();
                            _load();
                          },
                          icon: const Icon(Icons.close),
                        ),
                ),
                onChanged: (_) => _load(),
              ),
            ),
            OutlinedButton.icon(
              onPressed: () async {
                final DateTime now = DateTime.now();
                final DateTime? picked = await showDatePicker(
                  context: context,
                  initialDate: _selectedDate ?? now,
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100),
                );
                if (picked != null) {
                  setState(() => _selectedDate = picked);
                  _load();
                }
              },
              icon: const Icon(Icons.calendar_month_outlined),
              label: Text(
                _selectedDate == null
                    ? l10n.commonDate
                    : DateFormat.yMMMd().format(_selectedDate!),
              ),
            ),
            if (_selectedDate != null)
              IconButton(
                tooltip: l10n.commonClear,
                onPressed: () {
                  setState(() => _selectedDate = null);
                  _load();
                },
                icon: const Icon(Icons.close),
              ),
            IconButton(
              onPressed: _load,
              tooltip: l10n.commonRefresh,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _payments.isEmpty
              ? Center(child: Text(l10n.payNoPayments))
              : Card(
                  child: MediaQuery.sizeOf(context).width < 640
                      ? ListView.separated(
                          padding: const EdgeInsets.all(8),
                          itemCount: _payments.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 6),
                          itemBuilder: (BuildContext context, int i) {
                            final PaymentRecord payment = _payments[i];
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
                                            payment.receiptNumber,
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
                                        Text(
                                          '${payment.amount.toStringAsFixed(2)} $currency',
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleSmall
                                              ?.copyWith(
                                                fontWeight: FontWeight.w700,
                                              ),
                                        ),
                                        IconButton(
                                          visualDensity: VisualDensity.compact,
                                          tooltip: l10n.payReceipt,
                                          icon: const Icon(
                                            Icons.print_outlined,
                                            size: 19,
                                          ),
                                          onPressed: auth is AuthAuthenticated
                                              ? () async {
                                                  final bytes =
                                                      await PdfReceiptService.buildPaymentReceipt(
                                                        settings: auth.settings,
                                                        payment: payment,
                                                      );
                                                  await Printing.layoutPdf(
                                                    onLayout: (_) async =>
                                                        bytes,
                                                  );
                                                }
                                              : null,
                                        ),
                                      ],
                                    ),
                                    Text(
                                      '${payment.customerName ?? l10n.salesWalkInCustomer} · ${fmt.format(payment.paymentDate)}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${payment.paymentMethod.toUpperCase()} · ${payment.username ?? 'system'}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall,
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
                                DataColumn(
                                  label: Text(l10n.salesReceiptNumber),
                                ),
                                DataColumn(label: Text(l10n.commonDate)),
                                DataColumn(label: Text(l10n.navCustomers)),
                                DataColumn(
                                  label: Text(
                                    '${l10n.salesPaidAmount} ($currency)',
                                  ),
                                ),
                                DataColumn(
                                  label: Text(l10n.salesPaymentMethod),
                                ),
                                DataColumn(label: Text(l10n.payRecordedBy)),
                                DataColumn(label: Text(l10n.payReceipt)),
                              ],
                              rows: _payments.map((PaymentRecord p) {
                                return DataRow(
                                  cells: <DataCell>[
                                    DataCell(Text(p.receiptNumber)),
                                    DataCell(Text(fmt.format(p.paymentDate))),
                                    DataCell(
                                      Text(
                                        p.customerName ??
                                            l10n.salesWalkInCustomer,
                                      ),
                                    ),
                                    DataCell(Text(p.amount.toStringAsFixed(2))),
                                    DataCell(
                                      Text(p.paymentMethod.toUpperCase()),
                                    ),
                                    DataCell(Text(p.username ?? 'system')),
                                    DataCell(
                                      IconButton(
                                        tooltip: l10n.payReceipt,
                                        icon: const Icon(
                                          Icons.print_outlined,
                                          size: 20,
                                        ),
                                        onPressed: auth is AuthAuthenticated
                                            ? () async {
                                                final bytes =
                                                    await PdfReceiptService.buildPaymentReceipt(
                                                      settings: auth.settings,
                                                      payment: p,
                                                    );
                                                await Printing.layoutPdf(
                                                  onLayout: (_) async => bytes,
                                                );
                                              }
                                            : null,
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
