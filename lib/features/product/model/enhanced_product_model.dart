class EnhancedProductModel {
  final String id;
  final String name;
  final double price;
  final double? originalPrice;
  final double? discountPercentage;
  final String description;
  final String shortDescription;
  final String productStatus;
  final List<String> cities;
  final String category;
  final String subcategory;
  final String imageUrl;
  final List<String> additionalImages;
  final bool isDealOfTheDay;
  final DateTime? dealStartDate;
  final DateTime? dealEndDate;
  final int stockQuantity;
  final String unit; // e.g., "L", "kg", "piece"
  final double rating;
  final int reviewCount;
  final Map<String, dynamic> nutritionalInfo;
  final List<String> tags;
  final bool isOrganic;
  final bool isFeatured;
  final int sortOrder;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String createdBy;
  final String updatedBy;

  EnhancedProductModel({
    required this.id,
    required this.name,
    required this.price,
    this.originalPrice,
    this.discountPercentage,
    required this.description,
    this.shortDescription = '',
    required this.productStatus,
    required this.cities,
    required this.category,
    required this.subcategory,
    required this.imageUrl,
    this.additionalImages = const [],
    this.isDealOfTheDay = false,
    this.dealStartDate,
    this.dealEndDate,
    this.stockQuantity = 0,
    this.unit = 'piece',
    this.rating = 0.0,
    this.reviewCount = 0,
    this.nutritionalInfo = const {},
    this.tags = const [],
    this.isOrganic = false,
    this.isFeatured = false,
    this.sortOrder = 0,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.createdBy = '',
    this.updatedBy = '',
  }) : createdAt = createdAt ?? DateTime.now(),
       updatedAt = updatedAt ?? DateTime.now();

  // Calculate effective price after discount
  double get effectivePrice {
    if (discountPercentage != null && discountPercentage! > 0) {
      return price * (1 - discountPercentage! / 100);
    }
    if (originalPrice != null && originalPrice! > price) {
      return price;
    }
    return price;
  }

  // Calculate savings amount
  double get savingsAmount {
    if (originalPrice != null && originalPrice! > price) {
      return originalPrice! - price;
    }
    if (discountPercentage != null && discountPercentage! > 0) {
      return price * (discountPercentage! / 100);
    }
    return 0.0;
  }

  // Check if product is on sale
  bool get isOnSale {
    return savingsAmount > 0;
  }

  // Check if deal is active
  bool get isDealActive {
    if (!isDealOfTheDay) return false;
    final now = DateTime.now();

    if (dealStartDate != null && now.isBefore(dealStartDate!)) {
      return false;
    }

    if (dealEndDate != null && now.isAfter(dealEndDate!)) {
      return false;
    }

    return true;
  }

  // Check if product is available
  bool get isAvailable {
    return productStatus.toLowerCase() == 'available' && stockQuantity > 0;
  }

  // Get formatted price string
  String get formattedPrice {
    return '\$${effectivePrice.toStringAsFixed(2)}';
  }

  // Get formatted original price string
  String? get formattedOriginalPrice {
    if (originalPrice != null && originalPrice! > effectivePrice) {
      return '\$${originalPrice!.toStringAsFixed(2)}';
    }
    return null;
  }

  // Get discount text
  String? get discountText {
    if (discountPercentage != null && discountPercentage! > 0) {
      return '${discountPercentage!.toInt()}% OFF';
    }
    if (savingsAmount > 0) {
      final percentage = ((savingsAmount / (originalPrice ?? price)) * 100)
          .round();
      return '$percentage% OFF';
    }
    return null;
  }

  // Convert to map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'originalPrice': originalPrice,
      'discountPercentage': discountPercentage,
      'description': description,
      'shortDescription': shortDescription,
      'productStatus': productStatus,
      'cities': cities,
      'category': category,
      'subcategory': subcategory,
      'imageUrl': imageUrl,
      'additionalImages': additionalImages,
      'isDealOfTheDay': isDealOfTheDay,
      'dealStartDate': dealStartDate?.toIso8601String(),
      'dealEndDate': dealEndDate?.toIso8601String(),
      'stockQuantity': stockQuantity,
      'unit': unit,
      'rating': rating,
      'reviewCount': reviewCount,
      'nutritionalInfo': nutritionalInfo,
      'tags': tags,
      'isOrganic': isOrganic,
      'isFeatured': isFeatured,
      'sortOrder': sortOrder,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'createdBy': createdBy,
      'updatedBy': updatedBy,
    };
  }

  // Create from Firestore map
  factory EnhancedProductModel.fromMap(Map<String, dynamic> map) {
    return EnhancedProductModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      originalPrice: map['originalPrice']?.toDouble(),
      discountPercentage: map['discountPercentage']?.toDouble(),
      description: map['description'] ?? '',
      shortDescription: map['shortDescription'] ?? '',
      productStatus: map['productStatus'] ?? 'Available',
      cities: List<String>.from(map['cities'] ?? []),
      category: map['category'] ?? '',
      subcategory: map['subcategory'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      additionalImages: List<String>.from(map['additionalImages'] ?? []),
      isDealOfTheDay: map['isDealOfTheDay'] ?? false,
      dealStartDate: map['dealStartDate'] != null
          ? DateTime.parse(map['dealStartDate'])
          : null,
      dealEndDate: map['dealEndDate'] != null
          ? DateTime.parse(map['dealEndDate'])
          : null,
      stockQuantity: map['stockQuantity'] ?? 0,
      unit: map['unit'] ?? 'piece',
      rating: (map['rating'] ?? 0.0).toDouble(),
      reviewCount: map['reviewCount'] ?? 0,
      nutritionalInfo: Map<String, dynamic>.from(map['nutritionalInfo'] ?? {}),
      tags: List<String>.from(map['tags'] ?? []),
      isOrganic: map['isOrganic'] ?? false,
      isFeatured: map['isFeatured'] ?? false,
      sortOrder: map['sortOrder'] ?? 0,
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
      updatedAt: map['updatedAt'] != null
          ? DateTime.parse(map['updatedAt'])
          : DateTime.now(),
      createdBy: map['createdBy'] ?? '',
      updatedBy: map['updatedBy'] ?? '',
    );
  }

  // Copy with method for updates
  EnhancedProductModel copyWith({
    String? id,
    String? name,
    double? price,
    double? originalPrice,
    double? discountPercentage,
    String? description,
    String? shortDescription,
    String? productStatus,
    List<String>? cities,
    String? category,
    String? subcategory,
    String? imageUrl,
    List<String>? additionalImages,
    bool? isDealOfTheDay,
    DateTime? dealStartDate,
    DateTime? dealEndDate,
    int? stockQuantity,
    String? unit,
    double? rating,
    int? reviewCount,
    Map<String, dynamic>? nutritionalInfo,
    List<String>? tags,
    bool? isOrganic,
    bool? isFeatured,
    int? sortOrder,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? createdBy,
    String? updatedBy,
  }) {
    return EnhancedProductModel(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      originalPrice: originalPrice ?? this.originalPrice,
      discountPercentage: discountPercentage ?? this.discountPercentage,
      description: description ?? this.description,
      shortDescription: shortDescription ?? this.shortDescription,
      productStatus: productStatus ?? this.productStatus,
      cities: cities ?? this.cities,
      category: category ?? this.category,
      subcategory: subcategory ?? this.subcategory,
      imageUrl: imageUrl ?? this.imageUrl,
      additionalImages: additionalImages ?? this.additionalImages,
      isDealOfTheDay: isDealOfTheDay ?? this.isDealOfTheDay,
      dealStartDate: dealStartDate ?? this.dealStartDate,
      dealEndDate: dealEndDate ?? this.dealEndDate,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      unit: unit ?? this.unit,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
      nutritionalInfo: nutritionalInfo ?? this.nutritionalInfo,
      tags: tags ?? this.tags,
      isOrganic: isOrganic ?? this.isOrganic,
      isFeatured: isFeatured ?? this.isFeatured,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      createdBy: createdBy ?? this.createdBy,
      updatedBy: updatedBy ?? this.updatedBy,
    );
  }

  // Convert to simple ProductModel for backward compatibility
  ProductModel toProductModel() {
    return ProductModel(
      id: id,
      name: name,
      price: price,
      description: description,
      productStatus: productStatus,
      cities: cities,
      category: category,
      subcategory: subcategory,
      imageUrl: imageUrl,
    );
  }

  // Create from simple ProductModel
  factory EnhancedProductModel.fromProductModel(ProductModel product) {
    return EnhancedProductModel(
      id: product.id,
      name: product.name,
      price: product.price,
      description: product.description,
      productStatus: product.productStatus,
      cities: product.cities,
      category: product.category,
      subcategory: product.subcategory,
      imageUrl: product.imageUrl,
    );
  }

  @override
  String toString() {
    return 'EnhancedProductModel(id: $id, name: $name, price: $price, isDealOfTheDay: $isDealOfTheDay)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is EnhancedProductModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

// Import the original ProductModel for compatibility
class ProductModel {
  final String id;
  final String name;
  final double price;
  final String description;
  final String productStatus;
  final List<String> cities;
  final String category;
  final String subcategory;
  final String imageUrl;

  ProductModel({
    required this.id,
    required this.name,
    required this.price,
    required this.description,
    required this.productStatus,
    required this.cities,
    required this.category,
    required this.subcategory,
    required this.imageUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'description': description,
      'productStatus': productStatus,
      'cities': cities,
      'category': category,
      'subcategory': subcategory,
      'imageUrl': imageUrl,
    };
  }

  factory ProductModel.fromMap(Map<String, dynamic> map) {
    return ProductModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      price: map['price']?.toDouble() ?? 0.0,
      description: map['description'] ?? '',
      productStatus: map['productStatus'] ?? '',
      cities: List<String>.from(map['cities'] ?? []),
      category: map['category'] ?? '',
      subcategory: map['subcategory'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
    );
  }

  ProductModel copyWith({String? id}) {
    return ProductModel(
      id: id ?? this.id,
      name: name,
      price: price,
      description: description,
      productStatus: productStatus,
      cities: cities,
      category: category,
      subcategory: subcategory,
      imageUrl: imageUrl,
    );
  }
}
