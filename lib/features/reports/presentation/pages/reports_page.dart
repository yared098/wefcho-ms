import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/reports_repository.dart';

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  final ReportsRepository _repo = sl<ReportsRepository>();
  String _reportType = 'sales_summary';
  DateTime _startDate = DateTime.now().subtract(const Duration(days: 30));
  DateTime _endDate = DateTime.now();
  bool _loading = true;
  ReportData? _report;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final ReportData data = await _repo.generateReport(
      reportType: _reportType,
      startDate: _startDate,
      endDate: _endDate,
    );
    if (mounted) {
      setState(() {
        _report = data;
        _loading = false;
      });
    }
  }

  Future<void> _export(String format) async {
    if (_report == null) return;
    late String savedPath;
    if (format == 'pdf') {
      savedPath = await _repo.exportPdf(_report!);
    } else if (format == 'excel') {
      savedPath = await _repo.exportExcel(_report!);
    } else {
      savedPath = await _repo.exportCsv(_report!);
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(savedPath)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final DateFormat dFmt = DateFormat('yyyy-MM-dd');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Wrap(
          spacing: 12,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            SizedBox(
              width: 260,
              child: DropdownButtonFormField<String>(
                initialValue: _reportType,
                decoration: InputDecoration(labelText: l10n.repType),
                items: <DropdownMenuItem<String>>[
                  DropdownMenuItem<String>(
                    value: 'sales_summary',
                    child: Text(l10n.repSalesSummary),
                  ),
                  DropdownMenuItem<String>(
                    value: 'sales_by_product',
                    child: Text(l10n.repSalesByProduct),
                  ),
                  DropdownMenuItem<String>(
                    value: 'inventory_valuation',
                    child: Text(l10n.repInventoryValuation),
                  ),
                  DropdownMenuItem<String>(
                    value: 'customer_credits',
                    child: Text(l10n.repCustomerCredits),
                  ),
                ],
                onChanged: (String? v) {
                  if (v != null) {
                    _reportType = v;
                    _load();
                  }
                },
              ),
            ),
            OutlinedButton.icon(
              onPressed: () async {
                final DateTimeRange? range = await showDateRangePicker(
                  context: context,
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2035),
                  initialDateRange:
                      DateTimeRange(start: _startDate, end: _endDate),
                );
                if (range != null) {
                  _startDate = range.start;
                  _endDate = range.end;
                  await _load();
                }
              },
              icon: const Icon(Icons.date_range_outlined),
              label: Text(
                '${dFmt.format(_startDate)} → ${dFmt.format(_endDate)}',
              ),
            ),
            FilledButton.tonalIcon(
              onPressed: () => _export('pdf'),
              icon: const Icon(Icons.picture_as_pdf_outlined),
              label: Text(l10n.repExportPdf),
            ),
            FilledButton.tonalIcon(
              onPressed: () => _export('excel'),
              icon: const Icon(Icons.table_chart_outlined),
              label: Text(l10n.repExportExcel),
            ),
            FilledButton.tonalIcon(
              onPressed: () => _export('csv'),
              icon: const Icon(Icons.description_outlined),
              label: Text(l10n.repExportCsv),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Expanded(
          child: _loading || _report == null
              ? const Center(child: CircularProgressIndicator())
              : _report!.rows.isEmpty
                  ? Center(child: Text(l10n.repNoRecords))
                  : Card(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: DataTable(
                          columns: _report!.headers
                              .map((String h) => DataColumn(label: Text(h)))
                              .toList(),
                          rows: _report!.rows
                              .map(
                                (List<String> row) => DataRow(
                                  cells: row
                                      .map((String c) => DataCell(Text(c)))
                                      .toList(),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                    ),
                  ),
        ),
      ],
    );
  }
}
