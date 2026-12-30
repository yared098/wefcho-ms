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
    final List<CreditTransaction> items = await _repo.listCredits(
      statusFilter: _statusFilter,
    );
    if (mounted) {
      setState(() {
        _credits = items;
        _loading = false;
      });
    }
  }

  Future<void> _showPaymentSheet(CreditTransaction credit) async {
    final AuthState auth = context.read<AuthCubit>().state;
    if (auth is! AuthAuthenticated) return;
    final AppLocalizations l10n = AppLocalizations.of(context);
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();
    final TextEditingController amountCtrl = TextEditingController(
      text: credit.outstandingBalance.toStringAsFixed(2),
    );
    final TextEditingController notesCtrl = TextEditingController();
    String method = 'cash';
    String? error;

    final PaymentRecord? recorded = await showRightSideSheet<PaymentRecord>(
      context: context,
      width: 440,
      title: '${l10n.creditRecordPayment} - ${credit.customerName}',
      builder: (BuildContext ctx) {
        return StatefulBuilder(
          builder: (BuildContext ctx, StateSetter setSheetState) {
            return Column(
              children: <Widget>[
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Form(
                      key: formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Text(
                            '${l10n.custOutstanding}: ${credit.outstandingBalance.toStringAsFixed(2)} ${auth.settings.currencyCode}',
                            style: Theme.of(ctx).textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 16),
                          if (error != null) ...<Widget>[
                            Text(
                              error!,
                              style: TextStyle(
                                color: Theme.of(ctx).colorScheme.error,
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],
                          TextFormField(
                            controller: amountCtrl,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: l10n.salesPaidAmount,
                            ),
                            validator: (String? v) {
                              final double? val = double.tryParse(v ?? '');
                              if (val == null || val <= 0) {
                                return l10n.validationInvalidNumber;
                              }
                              if (val > credit.outstandingBalance + 0.009) {
                                return l10n.validationInvalidNumber;
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          DropdownButtonFormField<String>(
                            initialValue: method,
                            decoration: InputDecoration(
                              labelText: l10n.salesPaymentMethod,
                            ),
                            items: <DropdownMenuItem<String>>[
                              DropdownMenuItem<String>(
                                value: 'cash',
                                child: Text(l10n.salesCash),
                              ),
                              DropdownMenuItem<String>(
                                value: 'bank_transfer',
                                child: Text(l10n.salesBankTransfer),
                              ),
                              DropdownMenuItem<String>(
                                value: 'other',
                                child: Text(l10n.salesOther),
                              ),
                            ],
                            onChanged: (String? v) {
                              if (v != null) setSheetState(() => method = v);
                            },
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: notesCtrl,
                            maxLines: 2,
                            decoration: InputDecoration(
                              labelText: l10n.commonNotes,
                            ),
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
                        onPressed: () => Navigator.of(ctx).pop(),
                        child: Text(l10n.commonCancel),
                      ),
                      const SizedBox(width: 12),
                      FilledButton(
                        onPressed: () async {
                          if (!formKey.currentState!.validate()) return;
                          try {
                            final PaymentRecord p = await _repo
                                .recordCreditPayment(
                                  creditId: credit.id,
                                  amount: double.parse(amountCtrl.text),
                                  paymentMethod: method,
                                  notes: notesCtrl.text,
                                  actorUserId: auth.user.id,
                                );
                            if (ctx.mounted) Navigator.of(ctx).pop(p);
                          } catch (e) {
                            setSheetState(() => error = e.toString());
                          }
                        },
                        child: Text(l10n.creditRecordPayment),
                      ),
                    ],
                  ),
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

  String _localizeStatus(AppLocalizations l10n, String status) {
    switch (status) {
      case 'unpaid':
        return l10n.creditUnpaid;
      case 'partially_paid':
        return l10n.creditPartiallyPaid;
      case 'overdue':
        return l10n.creditOverdue;
      case 'paid':
        return l10n.creditPaid;
      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final AuthState auth = context.watch<AuthCubit>().state;
    final String currency = auth is AuthAuthenticated
        ? auth.settings.currencyCode
        : 'ETB';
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
                decoration: InputDecoration(labelText: l10n.creditStatus),
                items: <DropdownMenuItem<String?>>[
                  DropdownMenuItem<String?>(
                    value: null,
                    child: Text(l10n.commonAll),
                  ),
                  DropdownMenuItem<String?>(
                    value: 'unpaid',
                    child: Text(l10n.creditUnpaid),
                  ),
                  DropdownMenuItem<String?>(
                    value: 'partially_paid',
                    child: Text(l10n.creditPartiallyPaid),
                  ),
                  DropdownMenuItem<String?>(
                    value: 'overdue',
                    child: Text(l10n.creditOverdue),
                  ),
                  DropdownMenuItem<String?>(
                    value: 'paid',
                    child: Text(l10n.creditPaid),
                  ),
                ],
                onChanged: (String? v) {
                  _statusFilter = v;
                  _load();
                },
              ),
            ),
            const Spacer(),
            IconButton(
              onPressed: _load,
              icon: const Icon(Icons.refresh),
              tooltip: l10n.commonRefresh,
            ),
          ],
        ),
        const SizedBox(height: 16),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _credits.isEmpty
              ? Center(child: Text(l10n.creditNoCredits))
              : Card(
                  child: MediaQuery.sizeOf(context).width < 640
                      ? ListView.separated(
                          padding: const EdgeInsets.all(8),
                          itemCount: _credits.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 6),
                          itemBuilder: (BuildContext context, int i) {
                            final CreditTransaction credit = _credits[i];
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
                                            credit.customerName,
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
                                        Chip(
                                          label: Text(
                                            _localizeStatus(
                                              l10n,
                                              credit.status,
                                            ),
                                          ),
                                          visualDensity: VisualDensity.compact,
                                          padding: EdgeInsets.zero,
                                        ),
                                      ],
                                    ),
                                    Text(
                                      '${credit.customerPhone} · ${l10n.creditDueDate}: ${fmt.format(credit.dueDate)}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall,
                                    ),
                                    const SizedBox(height: 7),
                                    Wrap(
                                      spacing: 14,
                                      runSpacing: 4,
                                      children: <Widget>[
                                        Text(
                                          '${l10n.commonTotal}: ${credit.totalAmount.toStringAsFixed(2)} $currency',
                                        ),
                                        Text(
                                          '${l10n.salesPaidAmount}: ${credit.totalPaidAmount.toStringAsFixed(2)} $currency',
                                        ),
                                        Text(
                                          '${l10n.custOutstanding}: ${credit.outstandingBalance.toStringAsFixed(2)} $currency',
                                        ),
                                      ],
                                    ),
                                    if (credit.outstandingBalance > 0.009 &&
                                        canPay) ...<Widget>[
                                      const SizedBox(height: 8),
                                      Align(
                                        alignment: Alignment.centerRight,
                                        child: FilledButton.tonalIcon(
                                          onPressed: () =>
                                              _showPaymentSheet(credit),
                                          icon: const Icon(
                                            Icons.payments_outlined,
                                            size: 17,
                                          ),
                                          label: Text(l10n.creditRecordPayment),
                                        ),
                                      ),
                                    ],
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
                                DataColumn(label: Text(l10n.navCustomers)),
                                DataColumn(label: Text(l10n.custPhone)),
                                DataColumn(
                                  label: Text(
                                    '${l10n.commonTotal} ($currency)',
                                  ),
                                ),
                                DataColumn(
                                  label: Text(
                                    '${l10n.salesPaidAmount} ($currency)',
                                  ),
                                ),
                                DataColumn(
                                  label: Text(
                                    '${l10n.custOutstanding} ($currency)',
                                  ),
                                ),
                                DataColumn(label: Text(l10n.creditDueDate)),
                                DataColumn(label: Text(l10n.commonStatus)),
                                DataColumn(label: Text(l10n.commonActions)),
                              ],
                              rows: _credits.map((CreditTransaction c) {
                                return DataRow(
                                  cells: <DataCell>[
                                    DataCell(Text(c.customerName)),
                                    DataCell(Text(c.customerPhone)),
                                    DataCell(
                                      Text(c.totalAmount.toStringAsFixed(2)),
                                    ),
                                    DataCell(
                                      Text(
                                        c.totalPaidAmount.toStringAsFixed(2),
                                      ),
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
                                        label: Text(
                                          _localizeStatus(l10n, c.status),
                                        ),
                                        visualDensity: VisualDensity.compact,
                                      ),
                                    ),
                                    DataCell(
                                      c.outstandingBalance > 0.009 && canPay
                                          ? FilledButton.tonalIcon(
                                              onPressed: () =>
                                                  _showPaymentSheet(c),
                                              icon: const Icon(
                                                Icons.payments_outlined,
                                                size: 16,
                                              ),
                                              label: Text(
                                                l10n.creditRecordPayment,
                                              ),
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
        ),
      ],
    );
  }
}
