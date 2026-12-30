import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../core/database/app_database.dart';

class CleanupTargets {
  static const String stockMovements = 'stock_movements';
  static const String sales = 'sales';
  static const String payments = 'payments';
  static const String auditLogs = 'audit_logs';
}

class CleanupPreview {
  const CleanupPreview({
    required this.stockMovements,
    required this.sales,
    required this.payments,
    required this.credits,
    required this.auditLogs,
  });

  final int stockMovements;
  final int sales;
  final int payments;
  final int credits;
  final int auditLogs;

  int get total => stockMovements + sales + payments + credits + auditLogs;
}

/// Removes old history rows transactionally and vacuums SQLite afterward.
class DataCleanupService {
  DataCleanupService(this._database);

  final AppDatabase _database;

  Future<int> loadRetentionMonths() async {
    final rows = await _database.raw.query(
      'business_settings',
      columns: ['cleanup_retention_months'],
      where: 'id = 1',
      limit: 1,
    );
    if (rows.isEmpty) return 3;
    return (rows.first['cleanup_retention_months'] as int?) ?? 3;
  }

  Future<void> saveRetentionMonths(int months) async {
    await _database.raw.update('business_settings', {
      'cleanup_retention_months': months,
      'updated_at': DateTime.now().toIso8601String(),
    }, where: 'id = 1');
  }

  Future<CleanupPreview> preview({
    required DateTime cutoff,
    required Set<String> targets,
  }) async {
    final String day = _day(cutoff);
    final db = _database.raw;
    final int stock = targets.contains(CleanupTargets.stockMovements)
        ? await _count(
            db,
            'SELECT COUNT(*) AS count FROM stock_movements WHERE date(created_at) < ?',
            [day],
          )
        : 0;
    final int audit = targets.contains(CleanupTargets.auditLogs)
        ? await _count(
            db,
            'SELECT COUNT(*) AS count FROM audit_logs WHERE date(created_at) < ?',
            [day],
          )
        : 0;
    final int sales = targets.contains(CleanupTargets.sales)
        ? await _count(
            db,
            'SELECT COUNT(*) AS count FROM sales WHERE date(sale_date) < ?',
            [day],
          )
        : 0;
    final int credits = targets.contains(CleanupTargets.sales)
        ? await _count(
            db,
            'SELECT COUNT(*) AS count FROM credit_transactions WHERE sale_id IN (SELECT id FROM sales WHERE date(sale_date) < ?)',
            [day],
          )
        : 0;

    final List<String> paymentConditions = <String>[];
    final List<Object?> paymentArgs = <Object?>[];
    if (targets.contains(CleanupTargets.payments)) {
      paymentConditions.add('date(p.payment_date) < ?');
      paymentArgs.add(day);
    }
    if (targets.contains(CleanupTargets.sales)) {
      paymentConditions.add('''p.sale_id IN (
        SELECT id FROM sales WHERE date(sale_date) < ?
      )''');
      paymentArgs.add(day);
      paymentConditions.add('''p.credit_id IN (
        SELECT id FROM credit_transactions
        WHERE sale_id IN (SELECT id FROM sales WHERE date(sale_date) < ?)
      )''');
      paymentArgs.add(day);
    }
    final int payments = paymentConditions.isEmpty
        ? 0
        : await _count(
            db,
            'SELECT COUNT(DISTINCT p.id) AS count FROM payments p WHERE ${paymentConditions.join(' OR ')}',
            paymentArgs,
          );

    return CleanupPreview(
      stockMovements: stock,
      sales: sales,
      payments: payments,
      credits: credits,
      auditLogs: audit,
    );
  }

  Future<CleanupPreview> clearBefore({
    required DateTime cutoff,
    required Set<String> targets,
  }) async {
    final previewResult = await preview(cutoff: cutoff, targets: targets);
    final String day = _day(cutoff);
    final db = _database.raw;
    await db.transaction((Transaction txn) async {
      if (targets.contains(CleanupTargets.payments)) {
        await txn.delete(
          'payments',
          where: 'date(payment_date) < ?',
          whereArgs: [day],
        );
      }
      if (targets.contains(CleanupTargets.sales)) {
        await txn.rawDelete(
          '''
          DELETE FROM payments
          WHERE sale_id IN (SELECT id FROM sales WHERE date(sale_date) < ?)
             OR credit_id IN (
               SELECT id FROM credit_transactions
               WHERE sale_id IN (SELECT id FROM sales WHERE date(sale_date) < ?)
             )
        ''',
          [day, day],
        );
        await txn.rawDelete(
          'DELETE FROM credit_transactions WHERE sale_id IN (SELECT id FROM sales WHERE date(sale_date) < ?)',
          [day],
        );
        await txn.rawDelete('DELETE FROM sales WHERE date(sale_date) < ?', [
          day,
        ]);
      }
      if (targets.contains(CleanupTargets.stockMovements)) {
        await txn.delete(
          'stock_movements',
          where: 'date(created_at) < ?',
          whereArgs: [day],
        );
      }
      if (targets.contains(CleanupTargets.auditLogs)) {
        await txn.delete(
          'audit_logs',
          where: 'date(created_at) < ?',
          whereArgs: [day],
        );
      }

      await txn.rawUpdate(
        '''
        UPDATE credit_transactions
        SET initial_paid_amount = COALESCE((
              SELECT p.amount FROM payments p
              WHERE p.credit_id = credit_transactions.id
                AND p.notes LIKE 'Initial payment for %'
              ORDER BY p.id ASC LIMIT 1
            ), 0),
            total_paid_amount = COALESCE((
              SELECT SUM(p.amount) FROM payments p
              WHERE p.credit_id = credit_transactions.id
            ), 0),
            outstanding_balance = MAX(0, total_amount - COALESCE((
              SELECT SUM(p.amount) FROM payments p
              WHERE p.credit_id = credit_transactions.id
            ), 0)),
            status = CASE
              WHEN total_amount - COALESCE((
                SELECT SUM(p.amount) FROM payments p
                WHERE p.credit_id = credit_transactions.id
              ), 0) <= 0.009 THEN 'paid'
              WHEN date(due_date) < date('now') THEN 'overdue'
              WHEN COALESCE((
                SELECT SUM(p.amount) FROM payments p
                WHERE p.credit_id = credit_transactions.id
              ), 0) > 0 THEN 'partially_paid'
              ELSE 'unpaid'
            END,
            updated_at = ?
      ''',
        [DateTime.now().toIso8601String()],
      );

      await txn.rawUpdate('''
        UPDATE sales
        SET paid_amount = COALESCE((
              SELECT SUM(p.amount) FROM payments p WHERE p.sale_id = sales.id
            ), 0),
            payment_status = CASE
              WHEN total_amount - COALESCE((
                SELECT SUM(p.amount) FROM payments p WHERE p.sale_id = sales.id
              ), 0) <= 0.009 THEN 'paid'
              WHEN COALESCE((
                SELECT SUM(p.amount) FROM payments p WHERE p.sale_id = sales.id
              ), 0) > 0 THEN 'partially_paid'
              ELSE 'unpaid'
            END
      ''');
    });
    await db.execute('VACUUM');
    return previewResult;
  }

  static String _day(DateTime date) => DateTime(
    date.year,
    date.month,
    date.day,
  ).toIso8601String().substring(0, 10);

  static Future<int> _count(
    DatabaseExecutor db,
    String sql,
    List<Object?> args,
  ) async {
    final rows = await db.rawQuery(sql, args);
    return (rows.first['count'] as num).toInt();
  }
}
