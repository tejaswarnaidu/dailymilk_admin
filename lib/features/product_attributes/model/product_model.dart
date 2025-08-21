class ProductAttributeModel {
  final String id;
  final String productId;
  final String productType; // make sure this field exists
  final double productDiscount;
  final double productPrice;
  final double productSubscriptionPrice;
  final bool outOfStock;
  final bool subscriptionRequired;

  ProductAttributeModel({
    required this.id,
    required this.productId,
    required this.productType,
    required this.productDiscount,
    required this.productPrice,
    required this.productSubscriptionPrice,
    required this.outOfStock,
    required this.subscriptionRequired,
  });
}
