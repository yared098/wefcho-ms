import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:uuid/uuid.dart';
import 'package:wefcho_ms/features/inventory/domain/entities/inventory_entities.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/storage/app_storage_paths.dart';

// import '../../domain/entities/inventory_entities.dart';

class InventoryException implements Exception {
  InventoryException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// SQLite-backed repository for categories, products, images, and warehouse stock.
class InventoryRepository {
  InventoryRepository(this._database, this._storagePaths);

  final AppDatabase _database;
  final AppStoragePaths _storagePaths;
  static const Uuid _uuid = Uuid();

  Database get _db => _database.raw;

  // --- Categories ---

  Future<List<ProductCategory>> listCategories({String? query}) async {
    final bool hasQuery = query != null && query.trim().isNotEmpty;
    final List<Map<String, Object?>> rows = await _db.query(
      'categories',
      where: hasQuery ? 'LOWER(name) LIKE ?' : null,
      whereArgs: hasQuery ? <Object?>['%${query.trim().toLowerCase()}%'] : null,
      orderBy: 'name ASC',
    );
    return rows.map(ProductCategory.fromMap).toList();
  }

  Future<ProductCategory> createCategory({
    required String name,
    String? description,
    required int actorUserId,
  }) async {
    final String now = DateTime.now().toIso8601String();
    late int id;
    await _db.transaction((Transaction txn) async {
      id = await txn.insert('categories', <String, Object?>{
        'name': name.trim(),
        'description': description?.trim().isEmpty == true
            ? null
            : description?.trim(),
        'created_at': now,
        'updated_at': now,
      });
      await _audit(
        txn,
        actorUserId,
        'CREATE_CATEGORY',
        'category',
        id,
        'Created category ${name.trim()}',
      );
    });
    final List<Map<String, Object?>> rows = await _db.query(
      'categories',
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
    return ProductCategory.fromMap(rows.first);
  }

  Future<void> updateCategory({
    required int id,
    required String name,
    String? description,
    required int actorUserId,
  }) async {
    final String now = DateTime.now().toIso8601String();
    await _db.transaction((Transaction txn) async {
      await txn.update(
        'categories',
        <String, Object?>{
          'name': name.trim(),
          'description': description?.trim().isEmpty == true
              ? null
              : description?.trim(),
          'updated_at': now,
        },
        where: 'id = ?',
        whereArgs: <Object?>[id],
      );
      await _audit(
        txn,
        actorUserId,
        'UPDATE_CATEGORY',
        'category',
        id,
        'Updated category ${name.trim()}',
      );
    });
  }

  Future<void> deleteCategory({
    required int id,
    required int actorUserId,
  }) async {
    await _db.transaction((Transaction txn) async {
      await txn.delete('categories', where: 'id = ?', whereArgs: <Object?>[id]);
      await _audit(
        txn,
        actorUserId,
        'DELETE_CATEGORY',
        'category',
        id,
        'Deleted category #$id',
      );
    });
  }

  // --- Product Images ---

  /// Copies a selected image file into the local app data directory.
  Future<String> saveProductImage(String sourceFilePath) async {
    final File source = File(sourceFilePath);
    if (!await source.exists()) {
      throw InventoryException('Selected image file does not exist');
    }
    final String ext = p.extension(sourceFilePath).toLowerCase();
    final String fileName = '${_uuid.v4()}${ext.isEmpty ? '.png' : ext}';
    final String targetPath = p.join(
      _storagePaths.productImagesDir.path,
      fileName,
    );
    await source.copy(targetPath);
    return targetPath;
  }

  /// Saves image bytes provided by Android's Storage Access Framework.
  Future<String> saveProductImageBytes(
    Uint8List bytes,
    String originalName,
  ) async {
    final String ext = p.extension(originalName).toLowerCase();
    final String fileName = '${_uuid.v4()}${ext.isEmpty ? '.png' : ext}';
    final String targetPath = p.join(
      _storagePaths.productImagesDir.path,
      fileName,
    );
    await File(targetPath).writeAsBytes(bytes, flush: true);
    return targetPath;
  }

  // --- Products ---

  Future<List<Product>> listProducts({
    String? query,
    int? categoryId,
    bool includeArchived = false,
  }) async {
    final List<String> conditions = <String>[];
    final List<Object?> args = <Object?>[];

    if (!includeArchived) {
      conditions.add('p.is_archived = 0');
    }
    if (categoryId != null) {
      conditions.add('p.category_id = ?');
      args.add(categoryId);
    }
    if (query != null && query.trim().isNotEmpty) {
      final String q = '%${query.trim().toLowerCase()}%';
      conditions.add(
        '(LOWER(p.name) LIKE ? OR LOWER(p.sku) LIKE ? OR LOWER(COALESCE(p.barcode, \'\')) LIKE ?)',
      );
      args.addAll(<Object?>[q, q, q]);
    }

    final String whereClause = conditions.isEmpty
        ? ''
        : 'WHERE ${conditions.join(' AND ')}';

    final List<Map<String, Object?>> rows = await _db.rawQuery('''
      SELECT p.*, c.name AS category_name
      FROM products p
      LEFT JOIN categories c ON c.id = p.category_id
      $whereClause
      ORDER BY p.name ASC
    ''', args);

    return rows.map(Product.fromMap).toList();
  }

  Future<Product?> getProductById(int id) async {
    final List<Map<String, Object?>> rows = await _db.rawQuery(
      '''
      SELECT p.*, c.name AS category_name
      FROM products p
      LEFT JOIN categories c ON c.id = p.category_id
      WHERE p.id = ?
      LIMIT 1
      ''',
      <Object?>[id],
    );
    if (rows.isEmpty) return null;
    return Product.fromMap(rows.first);
  }

  Future<Product> createProduct({
    required String name,
    required String sku,
    String? barcode,
    int? categoryId,
    String? description,
    String? imagePath,
    required double purchasePrice,
    required double sellingPrice,
    required double initialQuantity,
    required double minimumStockLevel,
    required String unit,
    required int actorUserId,
  }) async {
    final String now = DateTime.now().toIso8601String();
    late int productId;

    await _db.transaction((Transaction txn) async {
      productId = await txn.insert('products', <String, Object?>{
        'name': name.trim(),
        'sku': sku.trim(),
        'barcode': barcode?.trim().isEmpty == true ? null : barcode?.trim(),
        'category_id': categoryId,
        'description': description?.trim().isEmpty == true
            ? null
            : description?.trim(),
        'image_path': imagePath,
        'purchase_price': purchasePrice,
        'selling_price': sellingPrice,
        'current_quantity': initialQuantity,
        'minimum_stock_level': minimumStockLevel,
        'unit': unit,
        'is_archived': 0,
        'created_at': now,
        'updated_at': now,
      });

      if (initialQuantity > 0) {
        await txn.insert('stock_movements', <String, Object?>{
          'product_id': productId,
          'previous_quantity': 0,
          'added_quantity': initialQuantity,
          'removed_quantity': 0,
          'new_quantity': initialQuantity,
          'movement_type': 'initial_stock',
          'reason': 'Initial product registration',
          'reference_type': 'product',
          'reference_id': productId,
          'user_id': actorUserId,
          'created_at': now,
        });
      }

      await _audit(
        txn,
        actorUserId,
        'CREATE_PRODUCT',
        'product',
        productId,
        'Created product ${name.trim()} (SKU: ${sku.trim()})',
      );
    });

    return (await getProductById(productId))!;
  }

  Future<void> updateProduct({
    required int id,
    required String name,
    required String sku,
    String? barcode,
    int? categoryId,
    String? description,
    String? imagePath,
    required double purchasePrice,
    required double sellingPrice,
    required double minimumStockLevel,
    required String unit,
    required bool isArchived,
    required int actorUserId,
  }) async {
    final String now = DateTime.now().toIso8601String();
    await _db.transaction((Transaction txn) async {
      await txn.update(
        'products',
        <String, Object?>{
          'name': name.trim(),
          'sku': sku.trim(),
          'barcode': barcode?.trim().isEmpty == true ? null : barcode?.trim(),
          'category_id': categoryId,
          'description': description?.trim().isEmpty == true
              ? null
              : description?.trim(),
          'image_path': imagePath,
          'purchase_price': purchasePrice,
          'selling_price': sellingPrice,
          'minimum_stock_level': minimumStockLevel,
          'unit': unit,
          'is_archived': isArchived ? 1 : 0,
          'updated_at': now,
        },
        where: 'id = ?',
        whereArgs: <Object?>[id],
      );
      await _audit(
        txn,
        actorUserId,
        'UPDATE_PRODUCT',
        'product',
        id,
        'Updated product ${name.trim()}',
      );
    });
  }

  Future<bool> hasTransactionHistory(int productId) async {
    final List<Map<String, Object?>> sales = await _db.query(
      'sale_items',
      columns: <String>['id'],
      where: 'product_id = ?',
      whereArgs: <Object?>[productId],
      limit: 1,
    );
    if (sales.isNotEmpty) return true;

    final List<Map<String, Object?>> credits = await _db.query(
      'credit_items',
      columns: <String>['id'],
      where: 'product_id = ?',
      whereArgs: <Object?>[productId],
      limit: 1,
    );
    if (credits.isNotEmpty) return true;

    final List<Map<String, Object?>> movements = await _db.query(
      'stock_movements',
      columns: <String>['id'],
      where: 'product_id = ?',
      whereArgs: <Object?>[productId],
      limit: 1,
    );
    return movements.isNotEmpty;
  }

  /// Deletes product if it has no transaction history; otherwise throws [InventoryException].
  Future<void> deleteOrArchiveProduct({
    required int productId,
    required bool archiveOnly,
    required int actorUserId,
  }) async {
    if (archiveOnly) {
      await _db.transaction((Transaction txn) async {
        await txn.update(
          'products',
          <String, Object?>{
            'is_archived': 1,
            'updated_at': DateTime.now().toIso8601String(),
          },
          where: 'id = ?',
          whereArgs: <Object?>[productId],
        );
        await _audit(
          txn,
          actorUserId,
          'ARCHIVE_PRODUCT',
          'product',
          productId,
          'Archived product #$productId',
        );
      });
      return;
    }

    final bool hasHistory = await hasTransactionHistory(productId);
    if (hasHistory) {
      throw InventoryException(
        'Cannot delete product with transaction history. Archive it instead.',
      );
    }

    await _db.transaction((Transaction txn) async {
      await txn.delete(
        'products',
        where: 'id = ?',
        whereArgs: <Object?>[productId],
      );
      await _audit(
        txn,
        actorUserId,
        'DELETE_PRODUCT',
        'product',
        productId,
        'Deleted product #$productId',
      );
    });
  }

  // --- Warehouse & Stock Movements ---

  /// Adjusts stock atomically inside a SQLite transaction.
  ///
  /// [movementType]: `stock_in`, `stock_out`, `adjustment`, `reconciliation`.
  /// For `reconciliation` or `adjustment` with [targetNewQuantity] != null,
  /// computes the delta from current quantity.
  Future<void> recordStockMovement({
    required int productId,
    required String movementType,
    double? deltaQuantity,
    double? targetNewQuantity,
    required String reason,
    required int actorUserId,
    bool allowNegativeStock = false,
  }) async {
    final String now = DateTime.now().toIso8601String();

    await _db.transaction((Transaction txn) async {
      final List<Map<String, Object?>> rows = await txn.query(
        'products',
        where: 'id = ?',
        whereArgs: <Object?>[productId],
        limit: 1,
      );
      if (rows.isEmpty) {
        throw InventoryException('Product not found');
      }

      final double prevQty = (rows.first['current_quantity'] as num).toDouble();
      double added = 0;
      double removed = 0;
      late double newQty;

      if (targetNewQuantity != null) {
        newQty = targetNewQuantity;
        final double diff = newQty - prevQty;
        if (diff >= 0) {
          added = diff;
        } else {
          removed = -diff;
        }
      } else if (deltaQuantity != null) {
        if (movementType == 'stock_in') {
          added = deltaQuantity.abs();
          newQty = prevQty + added;
        } else if (movementType == 'stock_out') {
          removed = deltaQuantity.abs();
          newQty = prevQty - removed;
        } else {
          if (deltaQuantity >= 0) {
            added = deltaQuantity;
          } else {
            removed = -deltaQuantity;
          }
          newQty = prevQty + deltaQuantity;
        }
      } else {
        throw InventoryException('Quantity is required');
      }

      if (newQty < 0 && !allowNegativeStock) {
        throw InventoryException(
          'Insufficient stock. Available: $prevQty, requested removal: $removed',
        );
      }

      await txn.update(
        'products',
        <String, Object?>{'current_quantity': newQty, 'updated_at': now},
        where: 'id = ?',
        whereArgs: <Object?>[productId],
      );

      await txn.insert('stock_movements', <String, Object?>{
        'product_id': productId,
        'previous_quantity': prevQty,
        'added_quantity': added,
        'removed_quantity': removed,
        'new_quantity': newQty,
        'movement_type': movementType,
        'reason': reason.trim(),
        'reference_type': 'manual',
        'reference_id': null,
        'user_id': actorUserId,
        'created_at': now,
      });

      await _audit(
        txn,
        actorUserId,
        'STOCK_MOVEMENT',
        'product',
        productId,
        '$movementType: $prevQty -> $newQty ($reason)',
      );
    });
  }

  Future<List<StockMovement>> listStockMovements({
    int? productId,
    String? movementType,
    String? query,
    DateTime? date,
    int limit = 200,
  }) async {
    final List<String> conditions = <String>[];
    final List<Object?> args = <Object?>[];

    if (productId != null) {
      conditions.add('m.product_id = ?');
      args.add(productId);
    }
    if (movementType != null && movementType.isNotEmpty) {
      conditions.add('m.movement_type = ?');
      args.add(movementType);
    }
    if (date != null) {
      conditions.add('date(m.created_at) = ?');
      args.add(date.toIso8601String().substring(0, 10));
    }
    if (query != null && query.trim().isNotEmpty) {
      final String q = '%${query.trim().toLowerCase()}%';
      conditions.add('''(
        LOWER(p.name) LIKE ? OR LOWER(p.sku) LIKE ? OR
        LOWER(COALESCE(m.movement_type, '')) LIKE ? OR
        LOWER(COALESCE(m.reason, '')) LIKE ? OR
        LOWER(COALESCE(u.username, '')) LIKE ?
      )''');
      args.addAll(<Object?>[q, q, q, q, q]);
    }

    final String whereClause = conditions.isEmpty
        ? ''
        : 'WHERE ${conditions.join(' AND ')}';
    args.add(limit);

    final List<Map<String, Object?>> rows = await _db.rawQuery('''
      SELECT m.*, p.name AS product_name, p.unit AS product_unit, u.username AS username
      FROM stock_movements m
      INNER JOIN products p ON p.id = m.product_id
      LEFT JOIN users u ON u.id = m.user_id
      $whereClause
      ORDER BY m.id DESC
      LIMIT ?
    ''', args);

    return rows.map(StockMovement.fromMap).toList();
  }

  Future<InventoryValuation> getInventoryValuation() async {
    final List<Map<String, Object?>> rows = await _db.rawQuery('''
      SELECT
        COUNT(*) AS total_products,
        COALESCE(SUM(current_quantity), 0) AS total_quantity,
        COALESCE(SUM(current_quantity * purchase_price), 0) AS total_cost,
        COALESCE(SUM(current_quantity * selling_price), 0) AS total_retail,
        COALESCE(SUM(CASE WHEN current_quantity > 0 AND current_quantity <= minimum_stock_level THEN 1 ELSE 0 END), 0) AS low_stock,
        COALESCE(SUM(CASE WHEN current_quantity <= 0 THEN 1 ELSE 0 END), 0) AS out_of_stock
      FROM products
      WHERE is_archived = 0
    ''');
    final Map<String, Object?> r = rows.first;
    return InventoryValuation(
      totalProducts: (r['total_products'] as num).toInt(),
      totalQuantity: (r['total_quantity'] as num).toDouble(),
      totalCostValue: (r['total_cost'] as num).toDouble(),
      totalRetailValue: (r['total_retail'] as num).toDouble(),
      lowStockCount: (r['low_stock'] as num).toInt(),
      outOfStockCount: (r['out_of_stock'] as num).toInt(),
    );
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
