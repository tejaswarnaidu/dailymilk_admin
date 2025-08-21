class ProductAttributeModel {
  final String productTitle;
  final String productType;
  final double price;
  final double subscriptionPrice;
  final double discount;
  final bool outOfStock;
  final bool subscriptionRequired;

  ProductAttributeModel({
    required this.productTitle,
    required this.productType,
    required this.price,
    required this.subscriptionPrice,
    required this.discount,
    required this.outOfStock,
    required this.subscriptionRequired,
  });
}
