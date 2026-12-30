import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/entities/sales_entities.dart';

class SalesException implements Exception {
  SalesException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// SQLite-backed repository for Customers, Sales, Credits, and Payments.
///
/// All stock deductions, credit creations, and payment ledger entries
/// execute inside atomic SQLite transactions.
class SalesRepository {
  SalesRepository(this._database);

  final AppDatabase _database;
  Database get _db => _database.raw;

  // --- Customers ---

  Future<List<Customer>> listCustomers({String? query}) async {
    final bool hasQuery = query != null && query.trim().isNotEmpty;
    final String where = hasQuery
        ? 'WHERE LOWER(c.full_name) LIKE ? OR c.phone_number LIKE ?'
        : '';
    final List<Object?> args = hasQuery
        ? <Object?>['%${query.trim().toLowerCase()}%', '%${query.trim()}%']
        : <Object?>[];

    final List<Map<String, Object?>> rows = await _db.rawQuery('''
      SELECT c.*,
        COALESCE((
          SELECT SUM(ct.outstanding_balance)
          FROM credit_transactions ct
          WHERE ct.customer_id = c.id AND ct.outstanding_balance > 0
        ), 0) AS outstanding_balance
      FROM customers c
      $where
      ORDER BY c.full_name ASC
    ''', args);
    return rows.map(Customer.fromMap).toList();
  }

  Future<Customer> createCustomer({
    required String fullName,
    required String phoneNumber,
    String? address,
    String? notes,
    required int actorUserId,
  }) async {
    final String now = DateTime.now().toIso8601String();
    late int id;
    await _db.transaction((Transaction txn) async {
      id = await txn.insert('customers', <String, Object?>{
        'full_name': fullName.trim(),
        'phone_number': phoneNumber.trim(),
        'address': address?.trim().isEmpty == true ? null : address?.trim(),
        'notes': notes?.trim().isEmpty == true ? null : notes?.trim(),
        'registered_at': now,
        'updated_at': now,
      });
      await _audit(
        txn,
        actorUserId,
        'CREATE_CUSTOMER',
        'customer',
        id,
        'Registered customer ${fullName.trim()}',
      );
    });
    final List<Customer> all = await listCustomers();
    return all.firstWhere((Customer c) => c.id == id);
  }

  Future<void> updateCustomer({
    required int id,
    required String fullName,
    required String phoneNumber,
    String? address,
    String? notes,
    required int actorUserId,
  }) async {
    final String now = DateTime.now().toIso8601String();
    await _db.transaction((Transaction txn) async {
      await txn.update(
        'customers',
        <String, Object?>{
          'full_name': fullName.trim(),
          'phone_number': phoneNumber.trim(),
          'address': address?.trim().isEmpty == true ? null : address?.trim(),
          'notes': notes?.trim().isEmpty == true ? null : notes?.trim(),
          'updated_at': now,
        },
        where: 'id = ?',
        whereArgs: <Object?>[id],
      );
      await _audit(
        txn,
        actorUserId,
        'UPDATE_CUSTOMER',
        'customer',
        id,
        'Updated customer ${fullName.trim()}',
      );
    });
  }

  // --- Sales (Atomic Stock Deduction + Optional Credit Creation) ---

  Future<SaleRecord> createSale({
    required List<SaleItemInput> items,
    int? customerId,
    required double discount,
    required double paidAmount,
    required String paymentMethod,
    String? creditReason,
    DateTime? creditDueDate,
    String? notes,
    required int actorUserId,
    bool allowNegativeStock = false,
  }) async {
    if (items.isEmpty) {
      throw SalesException('At least one product is required');
    }

    final double subtotal = items.fold<double>(
      0,
      (double s, SaleItemInput i) => s + i.lineTotal,
    );
    final double totalAmount = (subtotal - discount).clamp(0, double.infinity);

    if (paidAmount < 0 || paidAmount > totalAmount + 0.001) {
      throw SalesException('Paid amount cannot exceed total amount');
    }
    final bool isCreditSale = totalAmount - paidAmount > 0.009;
    if (isCreditSale && customerId == null) {
      throw SalesException(
        'Customer must be selected for partial or credit sales',
      );
    }

    final String now = DateTime.now().toIso8601String();
    final String receiptNumber = 'INV-${DateTime.now().millisecondsSinceEpoch}';
    final String paymentStatus = !isCreditSale
        ? 'paid'
        : (paidAmount > 0 ? 'partially_paid' : 'unpaid');

    late int saleId;

    await _db.transaction((Transaction txn) async {
      // 1. Validate & deduct stock for each item atomically
      for (final SaleItemInput item in items) {
        if (item.quantity <= 0) {
          throw SalesException(
            'Quantity must be positive for ${item.productName}',
          );
        }
        final List<Map<String, Object?>> prodRows = await txn.query(
          'products',
          where: 'id = ?',
          whereArgs: <Object?>[item.productId],
          limit: 1,
        );
        if (prodRows.isEmpty) {
          throw SalesException('Product not found: ${item.productName}');
        }
        final double prevQty = (prodRows.first['current_quantity'] as num)
            .toDouble();
        final double newQty = prevQty - item.quantity;
        if (newQty < 0 && !allowNegativeStock) {
          throw SalesException(
            'Insufficient stock for ${item.productName}. Available: $prevQty ${item.unit}',
          );
        }

        await txn.update(
          'products',
          <String, Object?>{'current_quantity': newQty, 'updated_at': now},
          where: 'id = ?',
          whereArgs: <Object?>[item.productId],
        );
      }

      // 2. Insert sale header
      saleId = await txn.insert('sales', <String, Object?>{
        'receipt_number': receiptNumber,
        'customer_id': customerId,
        'user_id': actorUserId,
        'subtotal': subtotal,
        'discount': discount,
        'total_amount': totalAmount,
        'paid_amount': paidAmount,
        'payment_method': paymentMethod,
        'payment_status': paymentStatus,
        'notes': notes?.trim().isEmpty == true ? null : notes?.trim(),
        'sale_date': now,
        'created_at': now,
      });

      // 3. Insert sale_items and stock_movements
      for (final SaleItemInput item in items) {
        await txn.insert('sale_items', <String, Object?>{
          'sale_id': saleId,
          'product_id': item.productId,
          'quantity': item.quantity,
          'unit_price': item.unitPrice,
          'line_total': item.lineTotal,
        });

        final List<Map<String, Object?>> prodRows = await txn.query(
          'products',
          columns: <String>['current_quantity'],
          where: 'id = ?',
          whereArgs: <Object?>[item.productId],
          limit: 1,
        );
        final double newQty = (prodRows.first['current_quantity'] as num)
            .toDouble();
        final double prevQty = newQty + item.quantity;

        await txn.insert('stock_movements', <String, Object?>{
          'product_id': item.productId,
          'previous_quantity': prevQty,
          'added_quantity': 0,
          'removed_quantity': item.quantity,
          'new_quantity': newQty,
          'movement_type': 'sale',
          'reason': 'Sale $receiptNumber',
          'reference_type': 'sale',
          'reference_id': saleId,
          'user_id': actorUserId,
          'created_at': now,
        });
      }

      // 4. Create credit transaction if balance remains
      int? creditId;
      if (isCreditSale) {
        final double outstanding = totalAmount - paidAmount;
        final DateTime due =
            creditDueDate ?? DateTime.now().add(const Duration(days: 30));
        creditId = await txn.insert('credit_transactions', <String, Object?>{
          'sale_id': saleId,
          'customer_id': customerId,
          'user_id': actorUserId,
          'total_amount': totalAmount,
          'initial_paid_amount': paidAmount,
          'total_paid_amount': paidAmount,
          'outstanding_balance': outstanding,
          'reason': creditReason?.trim().isEmpty == true
              ? 'Credit sale $receiptNumber'
              : creditReason?.trim(),
          'notes': notes?.trim().isEmpty == true ? null : notes?.trim(),
          'status': paidAmount > 0 ? 'partially_paid' : 'unpaid',
          'credit_date': now,
          'due_date': due.toIso8601String(),
          'created_at': now,
          'updated_at': now,
        });

        for (final SaleItemInput item in items) {
          await txn.insert('credit_items', <String, Object?>{
            'credit_id': creditId,
            'product_id': item.productId,
            'quantity': item.quantity,
            'unit_price': item.unitPrice,
            'line_total': item.lineTotal,
          });
        }
      }

      // 5. Record initial payment in append-only payments ledger
      if (paidAmount > 0) {
        await txn.insert('payments', <String, Object?>{
          'receipt_number': 'PAY-${DateTime.now().millisecondsSinceEpoch}',
          'credit_id': creditId,
          'sale_id': saleId,
          'customer_id': customerId,
          'user_id': actorUserId,
          'amount': paidAmount,
          'payment_method': paymentMethod,
          'notes': 'Initial payment for $receiptNumber',
          'payment_date': now,
          'created_at': now,
        });
      }

      await _audit(
        txn,
        actorUserId,
        'CREATE_SALE',
        'sale',
        saleId,
        'Created sale $receiptNumber (Total: $totalAmount, Paid: $paidAmount)',
      );
    });

    final List<SaleRecord> list = await listSales(query: receiptNumber);
    return list.firstWhere((SaleRecord s) => s.id == saleId);
  }

  Future<List<SaleRecord>> listSales({
    String? query,
    int? customerId,
    DateTime? date,
    int limit = 200,
  }) async {
    final List<String> conditions = <String>[];
    final List<Object?> args = <Object?>[];

    if (customerId != null) {
      conditions.add('s.customer_id = ?');
      args.add(customerId);
    }
    if (date != null) {
      conditions.add('date(s.sale_date) = ?');
      args.add(date.toIso8601String().substring(0, 10));
    }
    if (query != null && query.trim().isNotEmpty) {
      final String q = '%${query.trim().toLowerCase()}%';
      conditions.add(
        '(LOWER(s.receipt_number) LIKE ? OR LOWER(COALESCE(c.full_name, \'\')) LIKE ?)',
      );
      args.addAll(<Object?>[q, q]);
    }
    final String where = conditions.isEmpty
        ? ''
        : 'WHERE ${conditions.join(' AND ')}';
    args.add(limit);

    final List<Map<String, Object?>> rows = await _db.rawQuery('''
      SELECT s.*, c.full_name AS customer_name, u.username AS username
      FROM sales s
      LEFT JOIN customers c ON c.id = s.customer_id
      LEFT JOIN users u ON u.id = s.user_id
      $where
      ORDER BY s.id DESC
      LIMIT ?
    ''', args);
    return rows.map(SaleRecord.fromMap).toList();
  }

  Future<List<SaleItemRecord>> getSaleItems(int saleId) async {
    final List<Map<String, Object?>> rows = await _db.rawQuery(
      '''
      SELECT si.*, p.name AS product_name, p.unit AS unit
      FROM sale_items si
      INNER JOIN products p ON p.id = si.product_id
      WHERE si.sale_id = ?
      ''',
      <Object?>[saleId],
    );
    return rows.map(SaleItemRecord.fromMap).toList();
  }

  // --- Credits & Payments ---

  Future<List<CreditTransaction>> listCredits({
    int? customerId,
    String? statusFilter,
  }) async {
    final List<String> conditions = <String>[];
    final List<Object?> args = <Object?>[];
    if (customerId != null) {
      conditions.add('ct.customer_id = ?');
      args.add(customerId);
    }
    final String where = conditions.isEmpty
        ? ''
        : 'WHERE ${conditions.join(' AND ')}';

    final List<Map<String, Object?>> rows = await _db.rawQuery('''
      SELECT ct.*, c.full_name AS customer_name, c.phone_number AS customer_phone,
             u.username AS username
      FROM credit_transactions ct
      INNER JOIN customers c ON c.id = ct.customer_id
      LEFT JOIN users u ON u.id = ct.user_id
      $where
      ORDER BY ct.due_date ASC, ct.id DESC
    ''', args);

    final List<CreditTransaction> list = rows
        .map(CreditTransaction.fromMap)
        .toList();
    if (statusFilter != null && statusFilter.isNotEmpty) {
      return list
          .where((CreditTransaction c) => c.status == statusFilter)
          .toList();
    }
    return list;
  }

  /// Records a partial or full payment against a credit transaction.
  /// Never overwrites previous payments; appends a new payment row and updates
  /// `credit_transactions` inside an atomic SQLite transaction.
  Future<PaymentRecord> recordCreditPayment({
    required int creditId,
    required double amount,
    required String paymentMethod,
    String? notes,
    required int actorUserId,
  }) async {
    if (amount <= 0) {
      throw SalesException('Payment amount must be greater than 0');
    }
    final String now = DateTime.now().toIso8601String();
    final String receiptNumber = 'PAY-${DateTime.now().millisecondsSinceEpoch}';
    late int paymentId;

    await _db.transaction((Transaction txn) async {
      final List<Map<String, Object?>> rows = await txn.query(
        'credit_transactions',
        where: 'id = ?',
        whereArgs: <Object?>[creditId],
        limit: 1,
      );
      if (rows.isEmpty) {
        throw SalesException('Credit transaction not found');
      }
      final Map<String, Object?> credit = rows.first;
      final double outstanding = (credit['outstanding_balance'] as num)
          .toDouble();
      final double totalPaid = (credit['total_paid_amount'] as num).toDouble();
      final double totalAmount = (credit['total_amount'] as num).toDouble();
      final int customerId = credit['customer_id'] as int;
      final int? saleId = credit['sale_id'] as int?;

      if (amount > outstanding + 0.009) {
        throw SalesException(
          'Payment ($amount) exceeds outstanding balance ($outstanding)',
        );
      }

      final double newTotalPaid = totalPaid + amount;
      final double newOutstanding = (totalAmount - newTotalPaid).clamp(
        0,
        double.infinity,
      );
      final String newStatus = newOutstanding <= 0.009
          ? 'paid'
          : 'partially_paid';

      paymentId = await txn.insert('payments', <String, Object?>{
        'receipt_number': receiptNumber,
        'credit_id': creditId,
        'sale_id': saleId,
        'customer_id': customerId,
        'user_id': actorUserId,
        'amount': amount,
        'payment_method': paymentMethod,
        'notes': notes?.trim().isEmpty == true ? null : notes?.trim(),
        'payment_date': now,
        'created_at': now,
      });

      await txn.update(
        'credit_transactions',
        <String, Object?>{
          'total_paid_amount': newTotalPaid,
          'outstanding_balance': newOutstanding <= 0.009 ? 0.0 : newOutstanding,
          'status': newStatus,
          'updated_at': now,
        },
        where: 'id = ?',
        whereArgs: <Object?>[creditId],
      );

      if (saleId != null) {
        await txn.update(
          'sales',
          <String, Object?>{
            'paid_amount': newTotalPaid,
            'payment_status': newStatus,
          },
          where: 'id = ?',
          whereArgs: <Object?>[saleId],
        );
      }

      await _audit(
        txn,
        actorUserId,
        'RECORD_PAYMENT',
        'credit_transaction',
        creditId,
        'Recorded payment $receiptNumber of $amount (Remaining: $newOutstanding)',
      );
    });

    final List<PaymentRecord> list = await listPayments(creditId: creditId);
    return list.firstWhere((PaymentRecord p) => p.id == paymentId);
  }

  Future<List<PaymentRecord>> listPayments({
    int? creditId,
    int? customerId,
    String? query,
    DateTime? date,
    int limit = 200,
  }) async {
    final List<String> conditions = <String>[];
    final List<Object?> args = <Object?>[];
    if (creditId != null) {
      conditions.add('p.credit_id = ?');
      args.add(creditId);
    }
    if (customerId != null) {
      conditions.add('p.customer_id = ?');
      args.add(customerId);
    }
    if (date != null) {
      conditions.add('date(p.payment_date) = ?');
      args.add(date.toIso8601String().substring(0, 10));
    }
    if (query != null && query.trim().isNotEmpty) {
      final String q = '%${query.trim().toLowerCase()}%';
      conditions.add('''(
        LOWER(COALESCE(p.receipt_number, '')) LIKE ? OR
        LOWER(COALESCE(c.full_name, '')) LIKE ? OR
        LOWER(COALESCE(p.payment_method, '')) LIKE ? OR
        LOWER(COALESCE(u.username, '')) LIKE ?
      )''');
      args.addAll(<Object?>[q, q, q, q]);
    }
    final String where = conditions.isEmpty
        ? ''
        : 'WHERE ${conditions.join(' AND ')}';
    args.add(limit);

    final List<Map<String, Object?>> rows = await _db.rawQuery('''
      SELECT p.*, c.full_name AS customer_name, u.username AS username
      FROM payments p
      LEFT JOIN customers c ON c.id = p.customer_id
      LEFT JOIN users u ON u.id = p.user_id
      $where
      ORDER BY p.id DESC
      LIMIT ?
    ''', args);
    return rows.map(PaymentRecord.fromMap).toList();
  }

  Future<void> _audit(
    Transaction txn,
    int userId,
    String action,
    String entityType,
    int entityId,
    String details,
  ) async {
    await txn.insert('audit_logs', <String, Object?>{
      'user_id': userId,
      'action': action,
      'entity_type': entityType,
      'entity_id': entityId,
      'details': details,
      'created_at': DateTime.now().toIso8601String(),
    });
  }
}
