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
