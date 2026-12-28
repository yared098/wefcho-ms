import 'package:intl/intl.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../core/database/app_database.dart';
import '../../inventory/domain/entities/inventory_entities.dart';
import '../../sales/domain/entities/sales_entities.dart';

class ChartPoint {
  const ChartPoint({required this.label, required this.value});
  final String label;
  final double value;
}

class DashboardSummary {
  const DashboardSummary({
    required this.totalProducts,
    required this.totalStockQuantity,
    required this.lowStockProducts,
    required this.outOfStockProducts,
    required this.salesToday,
    required this.salesThisMonth,
    required this.totalRevenue,
    required this.totalOutstandingCredit,
    required this.totalPaymentsCollected,
    required this.recentSales,
    required this.recentMovements,
    required this.upcomingDeadlines,
    required this.dailySalesSeries,
    required this.topProductSales,
  });

  final int totalProducts;
  final double totalStockQuantity;
  final int lowStockProducts;
  final int outOfStockProducts;
  final double salesToday;
  final double salesThisMonth;
  final double totalRevenue;
  final double totalOutstandingCredit;
  final double totalPaymentsCollected;
  final List<SaleRecord> recentSales;
  final List<StockMovement> recentMovements;
  final List<CreditTransaction> upcomingDeadlines;
  final List<ChartPoint> dailySalesSeries;
  final List<ChartPoint> topProductSales;
}

/// Calculates all dashboard KPIs and chart series directly from SQLite.
class DashboardRepository {
  DashboardRepository(this._database);

  final AppDatabase _database;
  Database get _db => _database.raw;

  Future<DashboardSummary> loadSummary() async {
    final DateTime now = DateTime.now();
    final String todayPrefix = DateFormat('yyyy-MM-dd').format(now);
    final String monthPrefix = DateFormat('yyyy-MM').format(now);

    final Map<String, Object?> prodRow = (await _db.rawQuery('''
      SELECT
        COUNT(*) AS total_products,
        COALESCE(SUM(current_quantity), 0) AS total_qty,
        COALESCE(SUM(CASE WHEN current_quantity > 0 AND current_quantity <= minimum_stock_level THEN 1 ELSE 0 END), 0) AS low_stock,
        COALESCE(SUM(CASE WHEN current_quantity <= 0 THEN 1 ELSE 0 END), 0) AS out_of_stock
      FROM products
      WHERE is_archived = 0
    ''')).first;

    final Map<String, Object?> salesRow = (await _db.rawQuery(
      '''
      SELECT
        COALESCE(SUM(CASE WHEN substr(sale_date, 1, 10) = ? THEN total_amount ELSE 0 END), 0) AS sales_today,
        COALESCE(SUM(CASE WHEN substr(sale_date, 1, 7) = ? THEN total_amount ELSE 0 END), 0) AS sales_month,
        COALESCE(SUM(total_amount), 0) AS total_revenue
      FROM sales
      ''',
      <Object?>[todayPrefix, monthPrefix],
    )).first;

    final Map<String, Object?> creditRow = (await _db.rawQuery('''
      SELECT COALESCE(SUM(outstanding_balance), 0) AS total_outstanding
      FROM credit_transactions
      WHERE outstanding_balance > 0
    ''')).first;

    final Map<String, Object?> payRow = (await _db.rawQuery('''
      SELECT COALESCE(SUM(amount), 0) AS total_payments
      FROM payments
    ''')).first;

    final List<Map<String, Object?>> recentSaleRows = await _db.rawQuery('''
      SELECT s.*, c.full_name AS customer_name, u.username AS username
      FROM sales s
      LEFT JOIN customers c ON c.id = s.customer_id
      LEFT JOIN users u ON u.id = s.user_id
      ORDER BY s.id DESC
      LIMIT 5
    ''');

    final List<Map<String, Object?>> recentMovRows = await _db.rawQuery('''
      SELECT m.*, p.name AS product_name, p.unit AS product_unit, u.username AS username
      FROM stock_movements m
      INNER JOIN products p ON p.id = m.product_id
      LEFT JOIN users u ON u.id = m.user_id
      ORDER BY m.id DESC
      LIMIT 5
    ''');

    final List<Map<String, Object?>> deadlineRows = await _db.rawQuery('''
      SELECT ct.*, c.full_name AS customer_name, c.phone_number AS customer_phone,
             u.username AS username
      FROM credit_transactions ct
      INNER JOIN customers c ON c.id = ct.customer_id
      LEFT JOIN users u ON u.id = ct.user_id
      WHERE ct.outstanding_balance > 0.009
      ORDER BY ct.due_date ASC
      LIMIT 5
    ''');

    final List<Map<String, Object?>> dailyRows = await _db.rawQuery('''
      SELECT substr(sale_date, 1, 10) AS day, COALESCE(SUM(total_amount), 0) AS total
      FROM sales
      GROUP BY substr(sale_date, 1, 10)
      ORDER BY day DESC
      LIMIT 7
    ''');

    final List<Map<String, Object?>> topProdRows = await _db.rawQuery('''
      SELECT p.name AS name, COALESCE(SUM(si.line_total), 0) AS total
      FROM sale_items si
      INNER JOIN products p ON p.id = si.product_id
      GROUP BY si.product_id
      ORDER BY total DESC
      LIMIT 5
    ''');

    return DashboardSummary(
      totalProducts: (prodRow['total_products'] as num).toInt(),
      totalStockQuantity: (prodRow['total_qty'] as num).toDouble(),
      lowStockProducts: (prodRow['low_stock'] as num).toInt(),
      outOfStockProducts: (prodRow['out_of_stock'] as num).toInt(),
      salesToday: (salesRow['sales_today'] as num).toDouble(),
      salesThisMonth: (salesRow['sales_month'] as num).toDouble(),
      totalRevenue: (salesRow['total_revenue'] as num).toDouble(),
      totalOutstandingCredit:
          (creditRow['total_outstanding'] as num).toDouble(),
      totalPaymentsCollected: (payRow['total_payments'] as num).toDouble(),
      recentSales: recentSaleRows.map(SaleRecord.fromMap).toList(),
      recentMovements: recentMovRows.map(StockMovement.fromMap).toList(),
      upcomingDeadlines: deadlineRows.map(CreditTransaction.fromMap).toList(),
      dailySalesSeries: dailyRows.reversed
          .map(
            (Map<String, Object?> r) => ChartPoint(
              label: (r['day'] as String).substring(5),
              value: (r['total'] as num).toDouble(),
            ),
          )
          .toList(),
      topProductSales: topProdRows
          .map(
            (Map<String, Object?> r) => ChartPoint(
              label: r['name'] as String,
              value: (r['total'] as num).toDouble(),
            ),
          )
          .toList(),
    );
  }
}
