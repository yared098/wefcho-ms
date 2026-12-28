import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';

import '../../../../core/constants/app_modules.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/export/pdf_receipt_service.dart';
import '../../../auth/presentation/bloc/auth_cubit.dart';
import '../../data/repositories/sales_repository.dart';
import '../../domain/entities/sales_entities.dart';

class CustomerCreditsPage extends StatefulWidget {
  const CustomerCreditsPage({super.key});

  @override
  State<CustomerCreditsPage> createState() => _CustomerCreditsPageState();
}

class _CustomerCreditsPageState extends State<CustomerCreditsPage> {
  final SalesRepository _repo = sl<SalesRepository>();
  bool _loading = true;
  List<CreditTransaction> _credits = <CreditTransaction>[];
  String? _statusFilter;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final List<CreditTransaction> items =
        await _repo.listCredits(statusFilter: _statusFilter);
    if (mounted) {
      setState(() {
        _credits = items;
        _loading = false;
      });
    }
  }

  Future<void> _showPaymentDialog(CreditTransaction credit) async {
    final AuthState auth = context.read<AuthCubit>().state;
    if (auth is! AuthAuthenticated) return;
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();
    final TextEditingController amountCtrl = TextEditingController(
      text: credit.outstandingBalance.toStringAsFixed(2),
    );
    final TextEditingController notesCtrl = TextEditingController();
    String method = 'cash';
    String? error;

    final PaymentRecord? recorded = await showDialog<PaymentRecord>(
      context: context,
      builder: (BuildContext ctx) {
        return StatefulBuilder(
          builder: (BuildContext ctx, StateSetter setDialogState) {
            return AlertDialog(
              title: Text('Record Payment - ${credit.customerName}'),
              content: SizedBox(
                width: 420,
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Outstanding: ${credit.outstandingBalance.toStringAsFixed(2)} ${auth.settings.currencyCode}',
                      ),
                      const SizedBox(height: 12),
                      if (error != null) ...<Widget>[
                        Text(
                          error!,
                          style: TextStyle(
                            color: Theme.of(ctx).colorScheme.error,
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                      TextFormField(
                        controller: amountCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Payment Amount',
                        ),
                        validator: (String? v) {
                          final double? val = double.tryParse(v ?? '');
                          if (val == null || val <= 0) {
                            return 'Enter a positive amount';
                          }
                          if (val > credit.outstandingBalance + 0.009) {
                            return 'Cannot exceed outstanding balance';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: method,
                        decoration: const InputDecoration(
                          labelText: 'Payment Method',
                        ),
                        items: const <DropdownMenuItem<String>>[
                          DropdownMenuItem<String>(
                            value: 'cash',
                            child: Text('Cash'),
                          ),
                          DropdownMenuItem<String>(
                            value: 'bank_transfer',
                            child: Text('Bank Transfer'),
                          ),
                          DropdownMenuItem<String>(
                            value: 'other',
                            child: Text('Other'),
                          ),
                        ],
                        onChanged: (String? v) {
                          if (v != null) setDialogState(() => method = v);
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: notesCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Notes (Optional)',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () async {
                    if (!formKey.currentState!.validate()) return;
                    try {
                      final PaymentRecord p = await _repo.recordCreditPayment(
                        creditId: credit.id,
                        amount: double.parse(amountCtrl.text),
                        paymentMethod: method,
                        notes: notesCtrl.text,
                        actorUserId: auth.user.id,
                      );
                      if (ctx.mounted) Navigator.of(ctx).pop(p);
                    } catch (e) {
                      setDialogState(() => error = e.toString());
                    }
                  },
                  child: const Text('Record Payment'),
                ),
              ],
            );
          },
        );
      },
    );

    if (recorded != null) {
      await _load();
      if (mounted) {
        final bytes = await PdfReceiptService.buildPaymentReceipt(
          settings: auth.settings,
          payment: recorded,
        );
        await Printing.layoutPdf(onLayout: (_) async => bytes);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AuthState auth = context.watch<AuthCubit>().state;
    final String currency =
        auth is AuthAuthenticated ? auth.settings.currencyCode : 'ETB';
    final bool canPay =
        auth is AuthAuthenticated && auth.canCreate(AppModules.payments);
    final DateFormat fmt = DateFormat('yyyy-MM-dd');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            SizedBox(
              width: 240,
              child: DropdownButtonFormField<String?>(
                initialValue: _statusFilter,
                decoration: const InputDecoration(labelText: 'Credit Status'),
                items: const <DropdownMenuItem<String?>>[
                  DropdownMenuItem<String?>(value: null, child: Text('All')),
                  DropdownMenuItem<String?>(
                    value: 'unpaid',
                    child: Text('Unpaid'),
                  ),
                  DropdownMenuItem<String?>(
                    value: 'partially_paid',
                    child: Text('Partially Paid'),
                  ),
                  DropdownMenuItem<String?>(
                    value: 'overdue',
                    child: Text('Overdue'),
                  ),
                  DropdownMenuItem<String?>(value: 'paid', child: Text('Paid')),
                ],
                onChanged: (String? v) {
                  _statusFilter = v;
                  _load();
                },
              ),
            ),
            const Spacer(),
            IconButton(onPressed: _load, icon: const Icon(Icons.refresh)),
          ],
        ),
        const SizedBox(height: 16),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _credits.isEmpty
                  ? const Center(child: Text('No credit transactions found'))
                  : Card(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: DataTable(
                          columns: <DataColumn>[
                            const DataColumn(label: Text('Customer')),
                            const DataColumn(label: Text('Phone')),
                            DataColumn(label: Text('Total ($currency)')),
                            DataColumn(label: Text('Paid ($currency)')),
                            DataColumn(label: Text('Balance ($currency)')),
                            const DataColumn(label: Text('Due Date')),
                            const DataColumn(label: Text('Status')),
                            const DataColumn(label: Text('Action')),
                          ],
                          rows: _credits.map((CreditTransaction c) {
                            return DataRow(
                              cells: <DataCell>[
                                DataCell(Text(c.customerName)),
                                DataCell(Text(c.customerPhone)),
                                DataCell(Text(c.totalAmount.toStringAsFixed(2))),
                                DataCell(
                                  Text(c.totalPaidAmount.toStringAsFixed(2)),
                                ),
                                DataCell(
                                  Text(
                                    c.outstandingBalance.toStringAsFixed(2),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                DataCell(Text(fmt.format(c.dueDate))),
                                DataCell(
                                  Chip(
                                    label: Text(c.status.toUpperCase()),
                                    visualDensity: VisualDensity.compact,
                                  ),
                                ),
                                DataCell(
                                  c.outstandingBalance > 0.009 && canPay
                                      ? FilledButton.tonalIcon(
                                          onPressed: () =>
                                              _showPaymentDialog(c),
                                          icon: const Icon(
                                            Icons.payments_outlined,
                                            size: 16,
                                          ),
                                          label: const Text('Pay'),
                                        )
                                      : const Text('-'),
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
