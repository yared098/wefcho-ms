import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:wefcho_ms/core/database/app_database.dart';
import 'package:wefcho_ms/core/storage/app_storage_paths.dart';
import 'package:wefcho_ms/features/auth/data/repositories/auth_repository.dart';
import 'package:wefcho_ms/features/inventory/data/repositories/inventory_repository.dart';
import 'package:wefcho_ms/features/inventory/domain/entities/inventory_entities.dart';

void main() {
  test('InventoryRepository manages categories, products, and atomic stock',
      () async {
    final AppDatabase db = await AppDatabase.open(path: inMemoryDatabasePath);
    final AuthRepository authRepo = AuthRepository(db);
    final AuthSession session = await authRepo.completeInitialSetup(
      businessName: 'Wefcho',
      adminFullName: 'Admin',
      username: 'admin',
      password: 'Password123',
      phoneNumber: '0911000000',
      currencyCode: 'ETB',
    );

    final Directory tempDir =
        await Directory.systemTemp.createTemp('wefcho_inv_test');
    // AppStoragePaths is only used for image copying; test repo directly.
    final InventoryRepository repo = InventoryRepository(
      db,
      await AppStoragePaths.initialize(),
    );

    final ProductCategory cat = await repo.createCategory(
      name: 'Grains_${DateTime.now().microsecondsSinceEpoch}',
      actorUserId: session.user.id,
    );

    final Product teff = await repo.createProduct(
      name: 'White Teff',
      sku: 'TEFF-${DateTime.now().microsecondsSinceEpoch}',
      categoryId: cat.id,
      purchasePrice: 200,
      sellingPrice: 250,
      initialQuantity: 50,
      minimumStockLevel: 10,
      unit: 'kg',
      actorUserId: session.user.id,
    );
    expect(teff.currentQuantity, 50);

    await repo.recordStockMovement(
      productId: teff.id,
      movementType: 'stock_in',
      deltaQuantity: 25,
      reason: 'New supplier delivery',
      actorUserId: session.user.id,
    );
    Product updated = (await repo.getProductById(teff.id))!;
    expect(updated.currentQuantity, 75);

    await expectLater(
      repo.recordStockMovement(
        productId: teff.id,
        movementType: 'stock_out',
        deltaQuantity: 100,
        reason: 'Over-removal',
        actorUserId: session.user.id,
      ),
      throwsA(isA<InventoryException>()),
    );

    await repo.recordStockMovement(
      productId: teff.id,
      movementType: 'reconciliation',
      targetNewQuantity: 60,
      reason: 'Physical count',
      actorUserId: session.user.id,
    );
    updated = (await repo.getProductById(teff.id))!;
    expect(updated.currentQuantity, 60);

    final List<StockMovement> history =
        await repo.listStockMovements(productId: teff.id);
    expect(history.length, 3);

    // Product with history cannot be hard-deleted.
    await expectLater(
      repo.deleteOrArchiveProduct(
        productId: teff.id,
        archiveOnly: false,
        actorUserId: session.user.id,
      ),
      throwsA(isA<InventoryException>()),
    );

    await tempDir.delete(recursive: true);
    await db.close();
  });

  test('p.join smoke', () {
    expect(p.join('a', 'b'), isNotEmpty);
  });
}
