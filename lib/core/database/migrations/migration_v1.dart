import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../database_migration.dart';

/// Initial database schema (version 1) containing all core tables,
/// foreign key constraints, and indexes for Wefcho-MS.
class MigrationV1 extends DatabaseMigration {
  @override
  int get version => 1;

  @override
  Future<void> up(DatabaseExecutor db) async {
    // 1. Roles
    await db.execute('''
      CREATE TABLE roles (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE,
        description TEXT,
        is_system INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL
      )
    ''');

    // 2. Permissions
    await db.execute('''
      CREATE TABLE permissions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        role_id INTEGER NOT NULL,
        module_key TEXT NOT NULL,
        can_view INTEGER NOT NULL DEFAULT 0,
        can_create INTEGER NOT NULL DEFAULT 0,
        can_edit INTEGER NOT NULL DEFAULT 0,
        can_delete INTEGER NOT NULL DEFAULT 0,
        UNIQUE(role_id, module_key),
        FOREIGN KEY (role_id) REFERENCES roles(id) ON DELETE CASCADE
      )
    ''');

    // 3. Users
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        full_name TEXT NOT NULL,
        username TEXT NOT NULL UNIQUE,
        password_hash TEXT NOT NULL,
        password_salt TEXT NOT NULL,
        role_id INTEGER NOT NULL,
        is_active INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (role_id) REFERENCES roles(id) ON DELETE RESTRICT
      )
    ''');

    // 4. Business Settings (single-row configuration + app preferences)
    await db.execute('''
      CREATE TABLE business_settings (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        business_name TEXT NOT NULL DEFAULT 'Wefcho',
        phone_number TEXT,
        address TEXT,
        currency_code TEXT NOT NULL DEFAULT 'ETB',
        language_code TEXT NOT NULL DEFAULT 'en',
        theme_mode TEXT NOT NULL DEFAULT 'system',
        allow_negative_stock INTEGER NOT NULL DEFAULT 0,
        reminder_days_before INTEGER NOT NULL DEFAULT 1,
        auto_backup_enabled INTEGER NOT NULL DEFAULT 0,
        auto_backup_interval_hours INTEGER NOT NULL DEFAULT 24,
        last_backup_at TEXT,
        setup_completed INTEGER NOT NULL DEFAULT 0,
        updated_at TEXT NOT NULL
      )
    ''');

    // 5. Categories
    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE,
        description TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    // 6. Products
    await db.execute('''
      CREATE TABLE products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        sku TEXT NOT NULL UNIQUE,
        barcode TEXT UNIQUE,
        category_id INTEGER,
        description TEXT,
        image_path TEXT,
        purchase_price REAL NOT NULL DEFAULT 0,
        selling_price REAL NOT NULL DEFAULT 0,
        current_quantity REAL NOT NULL DEFAULT 0,
        minimum_stock_level REAL NOT NULL DEFAULT 0,
        unit TEXT NOT NULL DEFAULT 'piece',
        is_archived INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE SET NULL
      )
    ''');

    // 7. Customers
    await db.execute('''
      CREATE TABLE customers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        full_name TEXT NOT NULL,
        phone_number TEXT NOT NULL,
        address TEXT,
        notes TEXT,
        registered_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    // 8. Sales
    await db.execute('''
      CREATE TABLE sales (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        receipt_number TEXT NOT NULL UNIQUE,
        customer_id INTEGER,
        user_id INTEGER NOT NULL,
        subtotal REAL NOT NULL DEFAULT 0,
        discount REAL NOT NULL DEFAULT 0,
        total_amount REAL NOT NULL DEFAULT 0,
        paid_amount REAL NOT NULL DEFAULT 0,
        payment_method TEXT NOT NULL DEFAULT 'cash',
        payment_status TEXT NOT NULL DEFAULT 'paid',
        notes TEXT,
        sale_date TEXT NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE RESTRICT,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE RESTRICT
      )
    ''');

    // 9. Sale Items
    await db.execute('''
      CREATE TABLE sale_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        sale_id INTEGER NOT NULL,
        product_id INTEGER NOT NULL,
        quantity REAL NOT NULL,
        unit_price REAL NOT NULL,
        line_total REAL NOT NULL,
        FOREIGN KEY (sale_id) REFERENCES sales(id) ON DELETE CASCADE,
        FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE RESTRICT
      )
    ''');

    // 10. Credit Transactions
    await db.execute('''
      CREATE TABLE credit_transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        sale_id INTEGER,
        customer_id INTEGER NOT NULL,
        user_id INTEGER NOT NULL,
        total_amount REAL NOT NULL,
        initial_paid_amount REAL NOT NULL DEFAULT 0,
        total_paid_amount REAL NOT NULL DEFAULT 0,
        outstanding_balance REAL NOT NULL,
        reason TEXT,
        notes TEXT,
        status TEXT NOT NULL DEFAULT 'unpaid',
        credit_date TEXT NOT NULL,
        due_date TEXT NOT NULL,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (sale_id) REFERENCES sales(id) ON DELETE RESTRICT,
        FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE RESTRICT,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE RESTRICT
      )
    ''');

    // 11. Credit Items
    await db.execute('''
      CREATE TABLE credit_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        credit_id INTEGER NOT NULL,
        product_id INTEGER NOT NULL,
        quantity REAL NOT NULL,
        unit_price REAL NOT NULL,
        line_total REAL NOT NULL,
        FOREIGN KEY (credit_id) REFERENCES credit_transactions(id) ON DELETE CASCADE,
        FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE RESTRICT
      )
    ''');

    // 12. Payments (append-only financial ledger)
    await db.execute('''
      CREATE TABLE payments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        receipt_number TEXT NOT NULL UNIQUE,
        credit_id INTEGER,
        sale_id INTEGER,
        customer_id INTEGER,
        user_id INTEGER NOT NULL,
        amount REAL NOT NULL,
        payment_method TEXT NOT NULL DEFAULT 'cash',
        notes TEXT,
        payment_date TEXT NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (credit_id) REFERENCES credit_transactions(id) ON DELETE RESTRICT,
        FOREIGN KEY (sale_id) REFERENCES sales(id) ON DELETE RESTRICT,
        FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE RESTRICT,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE RESTRICT
      )
    ''');

    // 13. Stock Movements
    await db.execute('''
      CREATE TABLE stock_movements (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        product_id INTEGER NOT NULL,
        previous_quantity REAL NOT NULL,
        added_quantity REAL NOT NULL DEFAULT 0,
        removed_quantity REAL NOT NULL DEFAULT 0,
        new_quantity REAL NOT NULL,
        movement_type TEXT NOT NULL,
        reason TEXT,
        reference_type TEXT,
        reference_id INTEGER,
        user_id INTEGER NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE RESTRICT,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE RESTRICT
      )
    ''');

    // 14. Notifications
    await db.execute('''
      CREATE TABLE notifications (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        type TEXT NOT NULL,
        title TEXT NOT NULL,
        message TEXT NOT NULL,
        dedup_key TEXT UNIQUE,
        reference_type TEXT,
        reference_id INTEGER,
        is_read INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL
      )
    ''');

    // 15. Audit Logs
    await db.execute('''
      CREATE TABLE audit_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER,
        action TEXT NOT NULL,
        entity_type TEXT NOT NULL,
        entity_id INTEGER,
        details TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL
      )
    ''');

    // Indexes for query performance
    await db.execute(
      'CREATE INDEX idx_products_category ON products(category_id)',
    );
    await db.execute(
      'CREATE INDEX idx_products_name ON products(name)',
    );
    await db.execute(
      'CREATE INDEX idx_stock_movements_product_date ON stock_movements(product_id, created_at)',
    );
    await db.execute(
      'CREATE INDEX idx_sales_date ON sales(sale_date)',
    );
    await db.execute(
      'CREATE INDEX idx_sales_customer ON sales(customer_id)',
    );
    await db.execute(
      'CREATE INDEX idx_credit_customer_status ON credit_transactions(customer_id, status)',
    );
    await db.execute(
      'CREATE INDEX idx_credit_due_date ON credit_transactions(due_date)',
    );
    await db.execute(
      'CREATE INDEX idx_payments_credit ON payments(credit_id)',
    );
    await db.execute(
      'CREATE INDEX idx_audit_logs_created ON audit_logs(created_at)',
    );

    // Seed default business_settings row
    final String now = DateTime.now().toIso8601String();
    await db.insert('business_settings', <String, Object?>{
      'id': 1,
      'business_name': 'Wefcho',
      'currency_code': 'ETB',
      'language_code': 'en',
      'theme_mode': 'system',
      'allow_negative_stock': 0,
      'reminder_days_before': 1,
      'auto_backup_enabled': 0,
      'auto_backup_interval_hours': 24,
      'setup_completed': 0,
      'updated_at': now,
    });
  }
}
