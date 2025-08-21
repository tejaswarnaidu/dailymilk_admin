class PaymentGateway {
  final int id;
  final String name;
  final String subtitle;
  final String imageUrl;
  final bool isPublished;
  final bool showOnWallet;

  PaymentGateway({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.imageUrl,
    required this.isPublished,
    required this.showOnWallet,
  });
}
