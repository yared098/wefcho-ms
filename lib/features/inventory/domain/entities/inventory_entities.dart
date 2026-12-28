import 'package:equatable/equatable.dart';

class ProductCategory extends Equatable {
  const ProductCategory({
    required this.id,
    required this.name,
    this.description,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final String name;
  final String? description;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory ProductCategory.fromMap(Map<String, Object?> map) {
    return ProductCategory(
      id: map['id'] as int,
      name: map['name'] as String,
      description: map['description'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  @override
  List<Object?> get props => <Object?>[id, name, description, createdAt, updatedAt];
}

class Product extends Equatable {
  const Product({
    required this.id,
    required this.name,
    required this.sku,
    this.barcode,
    this.categoryId,
    this.categoryName,
    this.description,
    this.imagePath,
    required this.purchasePrice,
    required this.sellingPrice,
    required this.currentQuantity,
    required this.minimumStockLevel,
    required this.unit,
    required this.isArchived,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final String name;
  final String sku;
  final String? barcode;
  final int? categoryId;
  final String? categoryName;
  final String? description;
  final String? imagePath;
  final double purchasePrice;
  final double sellingPrice;
  final double currentQuantity;
  final double minimumStockLevel;
  final String unit;
  final bool isArchived;
  final DateTime createdAt;
  final DateTime updatedAt;

  bool get isOutOfStock => currentQuantity <= 0;
  bool get isLowStock =>
      currentQuantity > 0 && currentQuantity <= minimumStockLevel;

  static const List<String> supportedUnits = <String>[
    'kg',
    'g',
    'L',
    'ml',
    'piece',
    'box',
    'packet',
    'meter',
  ];

  factory Product.fromMap(Map<String, Object?> map) {
    return Product(
      id: map['id'] as int,
      name: map['name'] as String,
      sku: map['sku'] as String,
      barcode: map['barcode'] as String?,
      categoryId: map['category_id'] as int?,
      categoryName: map['category_name'] as String?,
      description: map['description'] as String?,
      imagePath: map['image_path'] as String?,
      purchasePrice: (map['purchase_price'] as num).toDouble(),
      sellingPrice: (map['selling_price'] as num).toDouble(),
      currentQuantity: (map['current_quantity'] as num).toDouble(),
      minimumStockLevel: (map['minimum_stock_level'] as num).toDouble(),
      unit: map['unit'] as String? ?? 'piece',
      isArchived: (map['is_archived'] as int? ?? 0) == 1,
      createdAt: DateTime.parse(map['created_at'] as String),
      updatedAt: DateTime.parse(map['updated_at'] as String),
    );
  }

  @override
  List<Object?> get props => <Object?>[
        id,
        name,
        sku,
        barcode,
        categoryId,
        categoryName,
        description,
        imagePath,
        purchasePrice,
        sellingPrice,
        currentQuantity,
        minimumStockLevel,
        unit,
        isArchived,
        createdAt,
        updatedAt,
      ];
}

class StockMovement extends Equatable {
  const StockMovement({
    required this.id,
    required this.productId,
    required this.productName,
    required this.productUnit,
    required this.previousQuantity,
    required this.addedQuantity,
    required this.removedQuantity,
    required this.newQuantity,
    required this.movementType,
    this.reason,
    this.referenceType,
    this.referenceId,
    required this.userId,
    this.username,
    required this.createdAt,
  });

  final int id;
  final int productId;
  final String productName;
  final String productUnit;
  final double previousQuantity;
  final double addedQuantity;
  final double removedQuantity;
  final double newQuantity;
  final String movementType;
  final String? reason;
  final String? referenceType;
  final int? referenceId;
  final int userId;
  final String? username;
  final DateTime createdAt;

  factory StockMovement.fromMap(Map<String, Object?> map) {
    return StockMovement(
      id: map['id'] as int,
      productId: map['product_id'] as int,
      productName: map['product_name'] as String? ?? '',
      productUnit: map['product_unit'] as String? ?? '',
      previousQuantity: (map['previous_quantity'] as num).toDouble(),
      addedQuantity: (map['added_quantity'] as num).toDouble(),
      removedQuantity: (map['removed_quantity'] as num).toDouble(),
      newQuantity: (map['new_quantity'] as num).toDouble(),
      movementType: map['movement_type'] as String,
      reason: map['reason'] as String?,
      referenceType: map['reference_type'] as String?,
      referenceId: map['reference_id'] as int?,
      userId: map['user_id'] as int,
      username: map['username'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  @override
  List<Object?> get props => <Object?>[
        id,
        productId,
        previousQuantity,
        addedQuantity,
        removedQuantity,
        newQuantity,
        movementType,
        reason,
        referenceType,
        referenceId,
        userId,
        createdAt,
      ];
}

class InventoryValuation extends Equatable {
  const InventoryValuation({
    required this.totalProducts,
    required this.totalQuantity,
    required this.totalCostValue,
    required this.totalRetailValue,
    required this.lowStockCount,
    required this.outOfStockCount,
  });

  final int totalProducts;
  final double totalQuantity;
  final double totalCostValue;
  final double totalRetailValue;
  final int lowStockCount;
  final int outOfStockCount;

  @override
  List<Object?> get props => <Object?>[
        totalProducts,
        totalQuantity,
        totalCostValue,
        totalRetailValue,
        lowStockCount,
        outOfStockCount,
      ];
}
