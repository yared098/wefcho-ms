import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:intl/intl.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../../core/database/app_database.dart';

class AppNotification extends Equatable {
  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    this.dedupKey,
    this.referenceType,
    this.referenceId,
    required this.isRead,
    required this.createdAt,
  });

  final int id;
  final String type;
  final String title;
  final String message;
  final String? dedupKey;
  final String? referenceType;
  final int? referenceId;
  final bool isRead;
  final DateTime createdAt;

  factory AppNotification.fromMap(Map<String, Object?> map) {
    return AppNotification(
      id: map['id'] as int,
      type: map['type'] as String,
      title: map['title'] as String,
      message: map['message'] as String,
      dedupKey: map['dedup_key'] as String?,
      referenceType: map['reference_type'] as String?,
      referenceId: map['reference_id'] as int?,
      isRead: (map['is_read'] as int? ?? 0) == 1,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  @override
  List<Object?> get props => <Object?>[
        id,
        type,
        title,
        message,
        dedupKey,
        isRead,
        createdAt,
      ];
}

/// Offline notification & reminder service with SQLite deduplication
/// and cross-platform desktop notifications (Linux `notify-send` / Windows Toast).
class NotificationService {
  NotificationService(this._database);

  final AppDatabase _database;
  Database get _db => _database.raw;

  Future<List<AppNotification>> listNotifications({bool unreadOnly = false}) async {
    final List<Map<String, Object?>> rows = await _db.query(
      'notifications',
      where: unreadOnly ? 'is_read = 0' : null,
      orderBy: 'id DESC',
      limit: 200,
    );
    return rows.map(AppNotification.fromMap).toList();
  }

  Future<void> markAsRead(int id) async {
    await _db.update(
      'notifications',
      <String, Object?>{'is_read': 1},
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
  }

  Future<void> markAllAsRead() async {
    await _db.update('notifications', <String, Object?>{'is_read': 1});
  }

  /// Generates deduplicated notifications for low stock, out of stock,
  /// and upcoming/overdue customer credits. Returns newly created notifications.
  Future<List<AppNotification>> evaluateAndDispatch({
    bool sendDesktopAlerts = true,
  }) async {
    final DateTime now = DateTime.now();
    final String todayKey = DateFormat('yyyy-MM-dd').format(now);
    final DateTime today = DateTime(now.year, now.month, now.day);

    final List<Map<String, Object?>> settingsRows =
        await _db.query('business_settings', where: 'id = 1', limit: 1);
    final int reminderDays = settingsRows.isNotEmpty
        ? (settingsRows.first['reminder_days_before'] as int? ?? 1)
        : 1;
    final String currency = settingsRows.isNotEmpty
        ? (settingsRows.first['currency_code'] as String? ?? 'ETB')
        : 'ETB';

    final List<AppNotification> created = <AppNotification>[];

    // 1. Low-stock & Out-of-stock
    final List<Map<String, Object?>> stockRows = await _db.rawQuery('''
      SELECT id, name, current_quantity, minimum_stock_level, unit
      FROM products
      WHERE is_archived = 0 AND current_quantity <= minimum_stock_level
    ''');
    for (final Map<String, Object?> row in stockRows) {
      final int id = row['id'] as int;
      final String name = row['name'] as String;
      final double qty = (row['current_quantity'] as num).toDouble();
      final String unit = row['unit'] as String;
      final bool isOut = qty <= 0;
      final String type = isOut ? 'out_of_stock' : 'low_stock';
      final String dedupKey = '${type}_${id}_$todayKey';
      final String title =
          isOut ? 'Out of Stock: $name' : 'Low Stock: $name';
      final String message = isOut
          ? '$name is out of stock (0 $unit).'
          : '$name is running low ($qty $unit remaining).';

      final AppNotification? n = await _insertIfNew(
        type: type,
        title: title,
        message: message,
        dedupKey: dedupKey,
        referenceType: 'product',
        referenceId: id,
      );
      if (n != null) created.add(n);
    }

    // 2. Credit due today, upcoming, or overdue
    final List<Map<String, Object?>> creditRows = await _db.rawQuery('''
      SELECT ct.id, ct.outstanding_balance, ct.due_date, c.full_name, c.phone_number
      FROM credit_transactions ct
      INNER JOIN customers c ON c.id = ct.customer_id
      WHERE ct.outstanding_balance > 0.009
    ''');
    for (final Map<String, Object?> row in creditRows) {
      final int id = row['id'] as int;
      final double balance = (row['outstanding_balance'] as num).toDouble();
      final DateTime dueRaw = DateTime.parse(row['due_date'] as String);
      final DateTime dueDay = DateTime(dueRaw.year, dueRaw.month, dueRaw.day);
      final int diffDays = dueDay.difference(today).inDays;
      final String customer = row['full_name'] as String;
      final String phone = row['phone_number'] as String;

      String? type;
      String? title;
      if (diffDays < 0) {
        type = 'credit_overdue';
        title = 'Overdue Credit: $customer';
      } else if (diffDays == 0) {
        type = 'credit_due_today';
        title = 'Payment Due Today: $customer';
      } else if (diffDays <= reminderDays) {
        type = 'credit_due_soon';
        title = 'Upcoming Payment: $customer';
      }

      if (type != null && title != null) {
        final String dedupKey = '${type}_${id}_$todayKey';
        final String message =
            '$customer ($phone) owes ${balance.toStringAsFixed(2)} $currency (Due: ${DateFormat('yyyy-MM-dd').format(dueDay)}).';
        final AppNotification? n = await _insertIfNew(
          type: type,
          title: title,
          message: message,
          dedupKey: dedupKey,
          referenceType: 'credit_transaction',
          referenceId: id,
        );
        if (n != null) created.add(n);
      }
    }

    if (sendDesktopAlerts && created.isNotEmpty) {
      for (final AppNotification n in created.take(3)) {
        await sendDesktopNotification(title: n.title, body: n.message);
      }
    }

    return created;
  }

  Future<AppNotification?> _insertIfNew({
    required String type,
    required String title,
    required String message,
    required String dedupKey,
    required String referenceType,
    required int referenceId,
  }) async {
    final List<Map<String, Object?>> existing = await _db.query(
      'notifications',
      columns: <String>['id'],
      where: 'dedup_key = ?',
      whereArgs: <Object?>[dedupKey],
      limit: 1,
    );
    if (existing.isNotEmpty) return null;

    final String now = DateTime.now().toIso8601String();
    final int id = await _db.insert('notifications', <String, Object?>{
      'type': type,
      'title': title,
      'message': message,
      'dedup_key': dedupKey,
      'reference_type': referenceType,
      'reference_id': referenceId,
      'is_read': 0,
      'created_at': now,
    });
    final List<Map<String, Object?>> rows = await _db.query(
      'notifications',
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
    return AppNotification.fromMap(rows.first);
  }

  /// Sends a native OS notification without requiring extra C dev headers.
  Future<void> sendDesktopNotification({
    required String title,
    required String body,
  }) async {
    try {
      if (Platform.isLinux) {
        await Process.run('notify-send', <String>[title, body]);
      } else if (Platform.isWindows) {
        final String safeTitle = title.replaceAll("'", "''");
        final String safeBody = body.replaceAll("'", "''");
        final String script = '''
[Windows.UI.Notifications.ToastNotificationManager, Windows.UI.Notifications, ContentType = WindowsRuntime] | Out-Null
\$template = [Windows.UI.Notifications.ToastNotificationManager]::GetTemplateContent([Windows.UI.Notifications.ToastTemplateType]::ToastText02)
\$toastXml = \$template
\$toastXml.GetElementsByTagName("text")[0].AppendChild(\$toastXml.CreateTextNode('$safeTitle')) | Out-Null
\$toastXml.GetElementsByTagName("text")[1].AppendChild(\$toastXml.CreateTextNode('$safeBody')) | Out-Null
\$toast = [Windows.UI.Notifications.ToastNotification]::new(\$toastXml)
[Windows.UI.Notifications.ToastNotificationManager]::CreateToastNotifier("Wefcho-MS").Show(\$toast)
''';
        await Process.run(
          'powershell',
          <String>['-NoProfile', '-NonInteractive', '-Command', script],
        );
      }
    } catch (_) {
      // Desktop notification is best-effort; in-app notification is already persisted.
    }
  }
}
