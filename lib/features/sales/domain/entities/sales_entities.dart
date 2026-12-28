import 'package:equatable/equatable.dart';

class Customer extends Equatable {
  const Customer({
    required this.id,
    required this.fullName,
    required this.phoneNumber,
    this.address,
    this.notes,
    required this.registeredAt,
    required this.updatedAt,
    this.outstandingBalance = 0,
  });

  final int id;
  final String fullName;
  final String phoneNumber;
  final String? address;
  final String? notes;
  final DateTime registeredAt;
  final DateTime updatedAt;
  final double outstandingBalance;

  factory Customer.fromMap(Map<String, Object?> map) {
    return Customer(
      id: map['id'] as int,
      fullName: map['full_name'] as String,
      phoneNumber: map['phone_number'] as String,
      address: map['address'] as String?,
      notes: map['notes'] as String?,
      registeredAt: DateTime.parse(map['registered_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
      outstandingBalance:
          (map['outstanding_balance'] as num?)?.toDouble() ?? 0,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        id,
        fullName,
        phoneNumber,
        address,
        notes,
        registeredAt,
        updatedAt,
        outstandingBalance,
      ];
}

class SaleItemInput {
  const SaleItemInput({
    required this.productId,
    required this.productName,
    required this.unit,
    required this.quantity,
    required this.unitPrice,
  });

  final int productId;
  final String productName;
  final String unit;
  final double quantity;
  final double unitPrice;

  double get lineTotal => quantity * unitPrice;
}

class SaleItemRecord extends Equatable {
  const SaleItemRecord({
    required this.id,
    required this.saleId,
    required this.productId,
    required this.productName,
    required this.unit,
    required this.quantity,
    required this.unitPrice,
    required this.lineTotal,
  });

  final int id;
  final int saleId;
  final int productId;
  final String productName;
  final String unit;
  final double quantity;
  final double unitPrice;
  final double lineTotal;

  factory SaleItemRecord.fromMap(Map<String, Object?> map) {
    return SaleItemRecord(
      id: map['id'] as int,
      saleId: map['sale_id'] as int,
      productId: map['product_id'] as int,
      productName: map['product_name'] as String? ?? '',
      unit: map['unit'] as String? ?? '',
      quantity: (map['quantity'] as num).toDouble(),
      unitPrice: (map['unit_price'] as num).toDouble(),
      lineTotal: (map['line_total'] as num).toDouble(),
    );
  }

  @override
  List<Object?> get props =>
      <Object?>[id, saleId, productId, quantity, unitPrice, lineTotal];
}

class SaleRecord extends Equatable {
  const SaleRecord({
    required this.id,
    required this.receiptNumber,
    this.customerId,
    this.customerName,
    required this.userId,
    this.username,
    required this.subtotal,
    required this.discount,
    required this.totalAmount,
    required this.paidAmount,
    required this.paymentMethod,
    required this.paymentStatus,
    this.notes,
    required this.saleDate,
    required this.createdAt,
  });

  final int id;
  final String receiptNumber;
  final int? customerId;
  final String? customerName;
  final int userId;
  final String? username;
  final double subtotal;
  final double discount;
  final double totalAmount;
  final double paidAmount;
  final String paymentMethod;
  final String paymentStatus;
  final String? notes;
  final DateTime saleDate;
  final DateTime createdAt;

  factory SaleRecord.fromMap(Map<String, Object?> map) {
    return SaleRecord(
      id: map['id'] as int,
      receiptNumber: map['receipt_number'] as String,
      customerId: map['customer_id'] as int?,
      customerName: map['customer_name'] as String?,
      userId: map['user_id'] as int,
      username: map['username'] as String?,
      subtotal: (map['subtotal'] as num).toDouble(),
      discount: (map['discount'] as num).toDouble(),
      totalAmount: (map['total_amount'] as num).toDouble(),
      paidAmount: (map['paid_amount'] as num).toDouble(),
      paymentMethod: map['payment_method'] as String,
      paymentStatus: map['payment_status'] as String,
      notes: map['notes'] as String?,
      saleDate: DateTime.parse(map['sale_date'] as String),
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  @override
  List<Object?> get props => <Object?>[
        id,
        receiptNumber,
        customerId,
        userId,
        subtotal,
        discount,
        totalAmount,
        paidAmount,
        paymentMethod,
        paymentStatus,
        saleDate,
      ];
}

class CreditTransaction extends Equatable {
  const CreditTransaction({
    required this.id,
    this.saleId,
    required this.customerId,
    required this.customerName,
    required this.customerPhone,
    required this.userId,
    this.username,
    required this.totalAmount,
    required this.initialPaidAmount,
    required this.totalPaidAmount,
    required this.outstandingBalance,
    this.reason,
    this.notes,
    required this.status,
    required this.creditDate,
    required this.dueDate,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final int? saleId;
  final int customerId;
  final String customerName;
  final String customerPhone;
  final int userId;
  final String? username;
  final double totalAmount;
  final double initialPaidAmount;
  final double totalPaidAmount;
  final double outstandingBalance;
  final String? reason;
  final String? notes;
  final String status;
  final DateTime creditDate;
  final DateTime dueDate;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isOverdue =>
      outstandingBalance > 0 &&
      dueDate.isBefore(DateTime(
        DateTime.now().year,
        DateTime.now().month,
        DateTime.now().day,
      ));

  factory CreditTransaction.fromMap(Map<String, Object?> map) {
    final DateTime due = DateTime.parse(map['due_date'] as String);
    final double outstanding = (map['outstanding_balance'] as num).toDouble();
    final String rawStatus = map['status'] as String;
    final DateTime today = DateTime(
      DateTime.now().year,
      DateTime.now().month,
      DateTime.now().day,
    );
    final String effectiveStatus =
        outstanding > 0 && due.isBefore(today) ? 'overdue' : rawStatus;

    return CreditTransaction(
      id: map['id'] as int,
      saleId: map['sale_id'] as int?,
      customerId: map['customer_id'] as int,
      customerName: map['customer_name'] as String? ?? '',
      customerPhone: map['customer_phone'] as String? ?? '',
      userId: map['user_id'] as int,
      username: map['username'] as String?,
      totalAmount: (map['total_amount'] as num).toDouble(),
      initialPaidAmount: (map['initial_paid_amount'] as num).toDouble(),
      totalPaidAmount: (map['total_paid_amount'] as num).toDouble(),
      outstandingBalance: outstanding,
      reason: map['reason'] as String?,
      notes: map['notes'] as String?,
      status: effectiveStatus,
      creditDate: DateTime.parse(map['credit_date'] as String),
      dueDate: due,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  @override
  List<Object?> get props => <Object?>[
        id,
        saleId,
        customerId,
        totalAmount,
        totalPaidAmount,
        outstandingBalance,
        status,
        creditDate,
        dueDate,
      ];
}

class PaymentRecord extends Equatable {
  const PaymentRecord({
    required this.id,
    required this.receiptNumber,
    this.creditId,
    this.saleId,
    this.customerId,
    this.customerName,
    required this.userId,
    this.username,
    required this.amount,
    required this.paymentMethod,
    this.notes,
    required this.paymentDate,
    required this.createdAt,
  });

  final int id;
  final String receiptNumber;
  final int? creditId;
  final int? saleId;
  final int? customerId;
  final String? customerName;
  final int userId;
  final String? username;
  final double amount;
  final String paymentMethod;
  final String? notes;
  final DateTime paymentDate;
  final DateTime createdAt;

  factory PaymentRecord.fromMap(Map<String, Object?> map) {
    return PaymentRecord(
      id: map['id'] as int,
      receiptNumber: map['receipt_number'] as String,
      creditId: map['credit_id'] as int?,
      saleId: map['sale_id'] as int?,
      customerId: map['customer_id'] as int?,
      customerName: map['customer_name'] as String?,
      userId: map['user_id'] as int,
      username: map['username'] as String?,
      amount: (map['amount'] as num).toDouble(),
      paymentMethod: map['payment_method'] as String,
      notes: map['notes'] as String?,
      paymentDate: DateTime.parse(map['payment_date'] as String),
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  @override
  List<Object?> get props => <Object?>[
        id,
        receiptNumber,
        creditId,
        saleId,
        customerId,
        amount,
        paymentMethod,
        paymentDate,
      ];
}
