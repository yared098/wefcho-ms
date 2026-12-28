import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:printing/printing.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/export/pdf_receipt_service.dart';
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
  bool _loading = true;
  List<PaymentRecord> _payments = <PaymentRecord>[];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final List<PaymentRecord> items = await _repo.listPayments();
    if (mounted) {
      setState(() {
        _payments = items;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final AuthState auth = context.watch<AuthCubit>().state;
    final String currency =
        auth is AuthAuthenticated ? auth.settings.currencyCode : 'ETB';
    final DateFormat fmt = DateFormat('yyyy-MM-dd HH:mm');

    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_payments.isEmpty) {
      return const Center(child: Text('No payments recorded'));
    }

    return Card(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: DataTable(
          columns: <DataColumn>[
            const DataColumn(label: Text('Receipt #')),
            const DataColumn(label: Text('Date')),
            const DataColumn(label: Text('Customer')),
            DataColumn(label: Text('Amount ($currency)')),
            const DataColumn(label: Text('Method')),
            const DataColumn(label: Text('Recorded By')),
            const DataColumn(label: Text('Receipt')),
          ],
          rows: _payments.map((PaymentRecord p) {
            return DataRow(
              cells: <DataCell>[
                DataCell(Text(p.receiptNumber)),
                DataCell(Text(fmt.format(p.paymentDate))),
                DataCell(Text(p.customerName ?? 'Walk-in')),
                DataCell(Text(p.amount.toStringAsFixed(2))),
                DataCell(Text(p.paymentMethod.toUpperCase())),
                DataCell(Text(p.username ?? 'system')),
                DataCell(
                  IconButton(
                    tooltip: 'Print Receipt',
                    icon: const Icon(Icons.print_outlined, size: 20),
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
    );
  }
}
