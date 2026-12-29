import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:wefcho_ms/core/database/app_database.dart';
import 'package:wefcho_ms/core/storage/app_storage_paths.dart';
import 'package:wefcho_ms/features/auth/data/repositories/auth_repository.dart';
import 'package:wefcho_ms/features/inventory/data/repositories/inventory_repository.dart';
import 'package:wefcho_ms/features/inventory/domain/entities/inventory_entities.dart';
import 'package:wefcho_ms/features/sales/data/repositories/sales_repository.dart';
import 'package:wefcho_ms/features/sales/domain/entities/sales_entities.dart';

void main() {
  test('Sales deduct stock atomically and credit payments update balance',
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
        await Directory.systemTemp.createTemp('wefcho_sales_test');
    final InventoryRepository invRepo = InventoryRepository(
      db,
      await AppStoragePaths.forDirectory(tempDir),
    );
    final SalesRepository salesRepo = SalesRepository(db);

    final Product teff = await invRepo.createProduct(
      name: 'Teff',
      sku: 'TEFF-${DateTime.now().microsecondsSinceEpoch}',
      purchasePrice: 200,
      sellingPrice: 250,
      initialQuantity: 50,
      minimumStockLevel: 5,
      unit: 'kg',
      actorUserId: session.user.id,
    );

    final Customer abebe = await salesRepo.createCustomer(
      fullName: 'Abebe',
      phoneNumber: '0911223344',
      actorUserId: session.user.id,
    );

    // Partial/credit sale: 2 kg * 250 = 500 ETB, paid 200 ETB -> 300 ETB credit.
    final SaleRecord sale = await salesRepo.createSale(
      items: <SaleItemInput>[
        SaleItemInput(
          productId: teff.id,
          productName: teff.name,
          unit: teff.unit,
          quantity: 2,
          unitPrice: 250,
        ),
      ],
      customerId: abebe.id,
      discount: 0,
      paidAmount: 200,
      paymentMethod: 'cash',
      creditDueDate: DateTime(2026, 12, 30),
      actorUserId: session.user.id,
    );
    expect(sale.totalAmount, 500);
    expect(sale.paymentStatus, 'partially_paid');

    // Stock decreased from 50 to 48
    final Product afterSale = (await invRepo.getProductById(teff.id))!;
    expect(afterSale.currentQuantity, 48);

    // Credit created with 300 outstanding
    List<CreditTransaction> credits =
        await salesRepo.listCredits(customerId: abebe.id);
    expect(credits.length, 1);
    expect(credits.first.outstandingBalance, 300);

    // Record 150 payment -> 150 remaining
    await salesRepo.recordCreditPayment(
      creditId: credits.first.id,
      amount: 150,
      paymentMethod: 'cash',
      actorUserId: session.user.id,
    );
    credits = await salesRepo.listCredits(customerId: abebe.id);
    expect(credits.first.outstandingBalance, 150);
    expect(credits.first.status, 'partially_paid');

    // Record final 150 payment -> paid
    await salesRepo.recordCreditPayment(
      creditId: credits.first.id,
      amount: 150,
      paymentMethod: 'bank_transfer',
      actorUserId: session.user.id,
    );
    credits = await salesRepo.listCredits(customerId: abebe.id);
    expect(credits.first.outstandingBalance, 0);
    expect(credits.first.status, 'paid');

    // Append-only payments: 1 initial + 2 credit payments = 3 records
    final List<PaymentRecord> payments =
        await salesRepo.listPayments(customerId: abebe.id);
    expect(payments.length, 3);

    await tempDir.delete(recursive: true);
    await db.close();
  });
}
