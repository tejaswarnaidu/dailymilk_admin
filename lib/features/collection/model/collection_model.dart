class Collection {
  final String id;
  final String name;
  final String city;
  final List<String> products;
  final String status; // e.g., 'Publish', 'Draft'
  final String? imagePath; // local path or URL for image

  Collection({
    required this.id,
    required this.name,
    required this.city,
    required this.products,
    required this.status,
    this.imagePath,
  });
}
