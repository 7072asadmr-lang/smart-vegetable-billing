class Product {
  const Product({
    this.id,
    required this.name,
    required this.categoryId,
    required this.categoryName,
    required this.pricePerKg,
    this.pricePerPiece,
    this.imagePath,
    this.isActive = true,
    this.isFavorite = false,
    this.isArchived = false,
    this.stockQuantity = 0,
    this.displayOrder = 0,
    this.searchKeywords = '',
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? createdAt ?? DateTime.now();

  final int? id;
  final String name;
  final int categoryId;
  final String categoryName;
  final double pricePerKg;
  final double? pricePerPiece;
  final String? imagePath;
  final bool isActive;
  final bool isFavorite;
  final bool isArchived;
  final double stockQuantity;
  final int displayOrder;
  final String searchKeywords;
  final DateTime createdAt;
  final DateTime updatedAt;

  Product copyWith({
    int? id,
    String? name,
    int? categoryId,
    String? categoryName,
    double? pricePerKg,
    double? pricePerPiece,
    String? imagePath,
    bool? isActive,
    bool? isFavorite,
    bool? isArchived,
    double? stockQuantity,
    int? displayOrder,
    String? searchKeywords,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      pricePerKg: pricePerKg ?? this.pricePerKg,
      pricePerPiece: pricePerPiece ?? this.pricePerPiece,
      imagePath: imagePath ?? this.imagePath,
      isActive: isActive ?? this.isActive,
      isFavorite: isFavorite ?? this.isFavorite,
      isArchived: isArchived ?? this.isArchived,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      displayOrder: displayOrder ?? this.displayOrder,
      searchKeywords: searchKeywords ?? this.searchKeywords,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'name': name.trim(),
        'category_id': categoryId,
        'category_name': categoryName,
        'price_per_kg': pricePerKg,
        'price_per_piece': pricePerPiece,
        'image_path': imagePath,
        'is_active': isActive ? 1 : 0,
        'is_favorite': isFavorite ? 1 : 0,
        'is_archived': isArchived ? 1 : 0,
        'stock_quantity': stockQuantity,
        'display_order': displayOrder,
        'search_keywords': searchKeywords.trim(),
        'created_at': createdAt.millisecondsSinceEpoch,
        'updated_at': updatedAt.millisecondsSinceEpoch,
      };

  factory Product.fromMap(Map<String, Object?> map) => Product(
        id: map['id'] as int?,
        name: map['name'] as String,
        categoryId: map['category_id'] as int,
        categoryName: map['category_name'] as String? ?? '',
        pricePerKg: (map['price_per_kg'] as num).toDouble(),
        pricePerPiece: (map['price_per_piece'] as num?)?.toDouble(),
        imagePath: map['image_path'] as String?,
        isActive: (map['is_active'] as int? ?? 1) == 1,
        isFavorite: (map['is_favorite'] as int? ?? 0) == 1,
        isArchived: (map['is_archived'] as int? ?? 0) == 1,
        stockQuantity: (map['stock_quantity'] as num? ?? 0).toDouble(),
        displayOrder: map['display_order'] as int? ?? 0,
        searchKeywords: map['search_keywords'] as String? ?? '',
        createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
        updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updated_at'] as int),
      );
}
