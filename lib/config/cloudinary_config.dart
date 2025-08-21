class CloudinaryConfig {
  // Your actual Cloudinary credentials
  static const String cloudName = 'dijo2oheu';
  static const String uploadPreset = 'teja_dailymilk';

  // API Key and Secret for signed uploads
  static const String apiKey = '762252672757543';
  static const String apiSecret = '2v0c47pkYW5YxrBMSJ7Tf91AFCs';

  // Folder structure for different image types
  static const String productImagesFolder = 'dailymilk/products';
  static const String categoryImagesFolder = 'dailymilk/categories';
  static const String bannerImagesFolder = 'dailymilk/banners';
  static const String userProfileFolder = 'dailymilk/users';

  // Image transformation presets
  static const Map<String, String> transformations = {
    'thumbnail': 'c_fill,w_150,h_150,q_auto',
    'medium': 'c_fill,w_400,h_400,q_auto',
    'large': 'c_fill,w_800,h_800,q_auto',
    'original': 'q_auto',
  };

  // Working demo image URLs for fallback
  static const List<String> demoImageUrls = [
    'https://res.cloudinary.com/demo/image/upload/v1312461204/sample.jpg',
    'https://res.cloudinary.com/demo/image/upload/v1554814550/milk_bottle.jpg',
    'https://res.cloudinary.com/demo/image/upload/v1312461200/icecloud_1.jpg',
    'https://res.cloudinary.com/demo/image/upload/v1312461204/sample.jpg',
    'https://res.cloudinary.com/demo/image/upload/v1554814550/milk_bottle.jpg',
  ];

  // Get transformed image URL
  static String getTransformedUrl(String publicId, String transformation) {
    return 'https://res.cloudinary.com/$cloudName/image/upload/$transformation/$publicId';
  }

  // Get original image URL
  static String getImageUrl(String publicId) {
    return 'https://res.cloudinary.com/$cloudName/image/upload/$publicId';
  }

  // Get working demo image URL for fallback
  static String getDemoImageUrl(int index) {
    return demoImageUrls[index % demoImageUrls.length];
  }

  // Check if URL is a working demo URL
  static bool isDemoUrl(String url) {
    return url.contains('res.cloudinary.com/demo/');
  }

  // Get fallback image URL based on product name and category
  static String getFallbackImageUrl(String productName, String category, int index) {
    final name = productName.toLowerCase();
    final cat = category.toLowerCase();

    // Specific product matching
    if (name.contains('milk') || name.contains('dairy')) {
      return 'https://res.cloudinary.com/demo/image/upload/v1554814550/milk_bottle.jpg';
    }
    if (name.contains('spinach') || name.contains('vegetable')) {
      return 'https://res.cloudinary.com/demo/image/upload/v1312461204/sample.jpg';
    }
    if (name.contains('fruit') || name.contains('apple') || name.contains('banana')) {
      return 'https://res.cloudinary.com/demo/image/upload/v1312461200/icecloud_1.jpg';
    }

    // Category-based fallback
    if (cat.contains('fresh') || cat.contains('veg')) {
      return 'https://res.cloudinary.com/demo/image/upload/v1312461204/sample.jpg';
    }
    if (cat.contains('dairy') || cat.contains('milk')) {
      return 'https://res.cloudinary.com/demo/image/upload/v1554814550/milk_bottle.jpg';
    }
    if (cat.contains('fruit')) {
      return 'https://res.cloudinary.com/demo/image/upload/v1312461200/icecloud_1.jpg';
    }

    // Default fallback
    return demoImageUrls[index % demoImageUrls.length];
  }
}
