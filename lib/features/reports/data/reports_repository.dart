import 'dart:io';

import 'package:excel/excel.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../core/database/app_database.dart';
import '../../../core/storage/app_storage_paths.dart';

class ReportData {
  const ReportData({
    required this.title,
    required this.headers,
    required this.rows,
  });

  final String title;
  final List<String> headers;
  final List<List<String>> rows;
}

class ReportsRepository {
  ReportsRepository(this._database, this._storagePaths);

  final AppDatabase _database;
  final AppStoragePaths _storagePaths;

  Database get _db => _database.raw;
  static final DateFormat _fmt = DateFormat('yyyy-MM-dd HH:mm');
  static final DateFormat _dFmt = DateFormat('yyyy-MM-dd');

  Future<ReportData> generateReport({
    required String reportType,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final String startIso = DateTime(
      startDate.year,
      startDate.month,
      startDate.day,
    ).toIso8601String();
    final String endIso = DateTime(
      endDate.year,
      endDate.month,
      endDate.day,
      23,
      59,
      59,
    ).toIso8601String();

    switch (reportType) {
      case 'sales_summary':
        final List<Map<String, Object?>> rows = await _db.rawQuery(
          '''
          SELECT s.receipt_number, s.sale_date, COALESCE(c.full_name, 'Walk-in') AS customer,
                 COALESCE(u.username, 'system') AS salesperson,
                 s.total_amount, s.paid_amount, s.payment_method, s.payment_status
          FROM sales s
          LEFT JOIN customers c ON c.id = s.customer_id
          LEFT JOIN users u ON u.id = s.user_id
          WHERE s.sale_date BETWEEN ? AND ?
          ORDER BY s.sale_date DESC
          ''',
          <Object?>[startIso, endIso],
        );
        return ReportData(
          title: 'Sales Report',
          headers: <String>[
            'Receipt #',
            'Date',
            'Customer',
            'Salesperson',
            'Total',
            'Paid',
            'Method',
            'Status',
          ],
          rows: rows
              .map(
                (Map<String, Object?> r) => <String>[
                  r['receipt_number'] as String,
                  _fmt.format(DateTime.parse(r['sale_date'] as String)),
                  r['customer'] as String,
                  r['salesperson'] as String,
                  (r['total_amount'] as num).toStringAsFixed(2),
                  (r['paid_amount'] as num).toStringAsFixed(2),
                  r['payment_method'] as String,
                  r['payment_status'] as String,
                ],
              )
              .toList(),
        );

      case 'sales_by_product':
        final List<Map<String, Object?>> rows = await _db.rawQuery(
          '''
          SELECT p.name, p.sku, p.unit, SUM(si.quantity) AS qty_sold,
                 SUM(si.line_total) AS revenue
          FROM sale_items si
          INNER JOIN sales s ON s.id = si.sale_id
          INNER JOIN products p ON p.id = si.product_id
          WHERE s.sale_date BETWEEN ? AND ?
          GROUP BY si.product_id
          ORDER BY revenue DESC
          ''',
          <Object?>[startIso, endIso],
        );
        return ReportData(
          title: 'Sales by Product',
          headers: <String>['Product', 'SKU', 'Unit', 'Qty Sold', 'Revenue'],
          rows: rows
              .map(
                (Map<String, Object?> r) => <String>[
                  r['name'] as String,
                  r['sku'] as String,
                  r['unit'] as String,
                  (r['qty_sold'] as num).toStringAsFixed(2),
                  (r['revenue'] as num).toStringAsFixed(2),
                ],
              )
              .toList(),
        );

      case 'inventory_valuation':
        final List<Map<String, Object?>> rows = await _db.rawQuery('''
          SELECT p.name, p.sku, COALESCE(c.name, '-') AS category,
                 p.current_quantity, p.unit, p.purchase_price, p.selling_price,
                 (p.current_quantity * p.purchase_price) AS cost_value
          FROM products p
          LEFT JOIN categories c ON c.id = p.category_id
          WHERE p.is_archived = 0
          ORDER BY p.name ASC
        ''');
        return ReportData(
          title: 'Current Inventory & Valuation',
          headers: <String>[
            'Product',
            'SKU',
            'Category',
            'Qty',
            'Unit',
            'Cost Price',
            'Selling Price',
            'Cost Value',
          ],
          rows: rows
              .map(
                (Map<String, Object?> r) => <String>[
                  r['name'] as String,
                  r['sku'] as String,
                  r['category'] as String,
                  (r['current_quantity'] as num).toStringAsFixed(2),
                  r['unit'] as String,
                  (r['purchase_price'] as num).toStringAsFixed(2),
                  (r['selling_price'] as num).toStringAsFixed(2),
                  (r['cost_value'] as num).toStringAsFixed(2),
                ],
              )
              .toList(),
        );

      case 'customer_credits':
      default:
        final List<Map<String, Object?>> rows = await _db.rawQuery(
          '''
          SELECT c.full_name, c.phone_number, ct.total_amount,
                 ct.total_paid_amount, ct.outstanding_balance, ct.due_date, ct.status
          FROM credit_transactions ct
          INNER JOIN customers c ON c.id = ct.customer_id
          WHERE ct.credit_date BETWEEN ? AND ?
          ORDER BY ct.due_date ASC
          ''',
          <Object?>[startIso, endIso],
        );
        return ReportData(
          title: 'Customer Credit Report',
          headers: <String>[
            'Customer',
            'Phone',
            'Total',
            'Paid',
            'Outstanding',
            'Due Date',
            'Status',
          ],
          rows: rows
              .map(
                (Map<String, Object?> r) => <String>[
                  r['full_name'] as String,
                  r['phone_number'] as String,
                  (r['total_amount'] as num).toStringAsFixed(2),
                  (r['total_paid_amount'] as num).toStringAsFixed(2),
                  (r['outstanding_balance'] as num).toStringAsFixed(2),
                  _dFmt.format(DateTime.parse(r['due_date'] as String)),
                  r['status'] as String,
                ],
              )
              .toList(),
        );
    }
  }

  Future<String> exportCsv(ReportData report, {String? customPath}) async {
    final List<List<dynamic>> csvRows = <List<dynamic>>[
      report.headers,
      ...report.rows,
    ];
    final String csvContent = _toCsv(csvRows);
    final String filePath =
        customPath ??
        p.join(
          _storagePaths.exportsDir.path,
          '${_safeFileName(report.title)}_${DateTime.now().millisecondsSinceEpoch}.csv',
        );
    await File(filePath).writeAsString(csvContent);
    return filePath;
  }

  Future<String> exportExcel(ReportData report, {String? customPath}) async {
    final Excel excel = Excel.createExcel();
    final Sheet sheet = excel['Report'];
    excel.setDefaultSheet('Report');
    sheet.appendRow(
      report.headers.map((String h) => TextCellValue(h)).toList(),
    );
    for (final List<String> row in report.rows) {
      sheet.appendRow(row.map((String v) => TextCellValue(v)).toList());
    }
    final List<int>? bytes = excel.save();
    final String filePath =
        customPath ??
        p.join(
          _storagePaths.exportsDir.path,
          '${_safeFileName(report.title)}_${DateTime.now().millisecondsSinceEpoch}.xlsx',
        );
    if (bytes != null) {
      await File(filePath).writeAsBytes(bytes);
    }
    return filePath;
  }

  Future<String> exportPdf(ReportData report, {String? customPath}) async {
    final pw.Document doc = pw.Document();
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape,
        build: (pw.Context ctx) => <pw.Widget>[
          pw.Text(
            'Wefcho-MS • ${report.title}',
            style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 8),
          pw.TableHelper.fromTextArray(
            headers: report.headers,
            data: report.rows,
          ),
        ],
      ),
    );
    final String filePath =
        customPath ??
        p.join(
          _storagePaths.exportsDir.path,
          '${_safeFileName(report.title)}_${DateTime.now().millisecondsSinceEpoch}.pdf',
        );
    await File(filePath).writeAsBytes(await doc.save());
    return filePath;
  }

  /// RFC-4180 CSV escaping: quote any cell that contains a comma, quote,
  /// newline, or carriage return — and double any embedded quotes.
  String _toCsv(List<List<dynamic>> rows) {
    final StringBuffer buffer = StringBuffer();
    for (final List<dynamic> row in rows) {
      final String line = row
          .map((dynamic cell) {
            final String s = (cell ?? '').toString();
            if (s.contains(',') ||
                s.contains('"') ||
                s.contains('\n') ||
                s.contains('\r')) {
              return '"${s.replaceAll('"', '""')}"';
            }
            return s;
          })
          .join(',');
      buffer.write(line);
      buffer.write('\r\n'); // CRLF — opens cleanly in Excel
    }
    return buffer.toString();
  }

  String _safeFileName(String title) =>
      title.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_');
}
