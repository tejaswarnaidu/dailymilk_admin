import 'package:cloud_firestore/cloud_firestore.dart';

class ImageListHelper {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Quick method to print all image names to console
  static Future<void> printAllImageNames() async {
    print('\n🖼️ =================================');
    print('📋 ALL IMAGES IN FIRESTORE DATABASE');
    print('=================================\n');

    try {
      // 1. Get Cloudinary Images
      print('📁 CLOUDINARY STORAGE IMAGES:');
      print('─────────────────────────────');
      final cloudinaryImages = await _getCloudinaryImages();
      if (cloudinaryImages.isNotEmpty) {
        for (int i = 0; i < cloudinaryImages.length; i++) {
          final image = cloudinaryImages[i];
          final filename = image['cloudinary']?['original_filename'] ?? 'Unknown';
          final url = image['secureUrl'] ?? '';
          print('${i + 1}. $filename');
          print('   URL: $url');
          print('   Folder: ${image['folder'] ?? 'N/A'}');
          print('');
        }
      } else {
        print('   No images found in Cloudinary storage\n');
      }

      // 2. Get Product Images
      print('🥛 PRODUCT IMAGES:');
      print('─────────────────');
      final productImages = await _getProductImages();
      if (productImages.isNotEmpty) {
        for (int i = 0; i < productImages.length; i++) {
          final product = productImages[i];
          print('${i + 1}. ${product['name']} (ID: ${product['id']})');
          print('   URL: ${product['imageUrl']}');
          print('');
        }
      } else {
        print('   No product images found\n');
      }

      // 3. Get Category Images
      print('📂 CATEGORY IMAGES:');
      print('─────────────────');
      final categoryImages = await _getCategoryImages();
      if (categoryImages.isNotEmpty) {
        for (int i = 0; i < categoryImages.length; i++) {
          final category = categoryImages[i];
          print('${i + 1}. ${category['name']} (ID: ${category['id']})');
          print('   URL: ${category['imageUrl']}');
          print('');
        }
      } else {
        print('   No category images found\n');
      }

      // 4. Get Banner Images
      print('🎯 BANNER IMAGES:');
      print('────────────────');
      final bannerImages = await _getBannerImages();
      if (bannerImages.isNotEmpty) {
        for (int i = 0; i < bannerImages.length; i++) {
          final banner = bannerImages[i];
          print('${i + 1}. ${banner['title'] ?? banner['name'] ?? 'Unknown'} (ID: ${banner['id']})');
          print('   URL: ${banner['imageUrl']}');
          print('');
        }
      } else {
        print('   No banner images found\n');
      }

      // 5. Summary
      final totalCount = cloudinaryImages.length + productImages.length + categoryImages.length + bannerImages.length;
      print('📊 SUMMARY:');
      print('───────────');
      print('Total Images: $totalCount');
      print('├─ Cloudinary Storage: ${cloudinaryImages.length}');
      print('├─ Products: ${productImages.length}');
      print('├─ Categories: ${categoryImages.length}');
      print('└─ Banners: ${bannerImages.length}');
      print('\n=================================\n');

    } catch (e) {
      print('❌ Error fetching images: $e');
    }
  }

  // Get just the names as a simple list
  static Future<List<String>> getAllImageNames() async {
    List<String> names = [];

    try {
      // Cloudinary images
      final cloudinaryImages = await _getCloudinaryImages();
      for (final image in cloudinaryImages) {
        final filename = image['cloudinary']?['original_filename'] ?? 'Unknown';
        names.add(filename);
      }

      // Product images
      final productImages = await _getProductImages();
      for (final product in productImages) {
        names.add('${product['name']} (Product)');
      }

      // Category images
      final categoryImages = await _getCategoryImages();
      for (final category in categoryImages) {
        names.add('${category['name']} (Category)');
      }

      // Banner images
      final bannerImages = await _getBannerImages();
      for (final banner in bannerImages) {
        names.add('${banner['title'] ?? banner['name'] ?? 'Unknown'} (Banner)');
      }

      return names;
    } catch (e) {
      print('❌ Error getting image names: $e');
      return [];
    }
  }

  // Get just the URLs as a simple list
  static Future<List<String>> getAllImageUrls() async {
    List<String> urls = [];

    try {
      // Cloudinary images
      final cloudinaryImages = await _getCloudinaryImages();
      for (final image in cloudinaryImages) {
        final url = image['secureUrl'] ?? '';
        if (url.isNotEmpty) urls.add(url);
      }

      // Product images
      final productImages = await _getProductImages();
      for (final product in productImages) {
        if (product['imageUrl'] != null && product['imageUrl'].toString().isNotEmpty) {
          urls.add(product['imageUrl']);
        }
      }

      // Category images
      final categoryImages = await _getCategoryImages();
      for (final category in categoryImages) {
        if (category['imageUrl'] != null && category['imageUrl'].toString().isNotEmpty) {
          urls.add(category['imageUrl']);
        }
      }

      // Banner images
      final bannerImages = await _getBannerImages();
      for (final banner in bannerImages) {
        if (banner['imageUrl'] != null && banner['imageUrl'].toString().isNotEmpty) {
          urls.add(banner['imageUrl']);
        }
      }

      return urls;
    } catch (e) {
      print('❌ Error getting image URLs: $e');
      return [];
    }
  }

  // Print simple name list for easy copying
  static Future<void> printSimpleNamesList() async {
    print('\n📋 SIMPLE IMAGE NAMES LIST:');
    print('(Copy and paste friendly format)\n');

    final names = await getAllImageNames();
    for (int i = 0; i < names.length; i++) {
      print('${i + 1}. ${names[i]}');
    }

    print('\n📝 Total: ${names.length} images\n');
  }

  // Private helper methods
  static Future<List<Map<String, dynamic>>> _getCloudinaryImages() async {
    try {
      final snapshot = await _firestore
          .collection('cloudinary_images')
          .where('isActive', isEqualTo: true)
          .orderBy('uploadedAt', descending: true)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      print('Error fetching cloudinary images: $e');
      return [];
    }
  }

  static Future<List<Map<String, dynamic>>> _getProductImages() async {
    try {
      final snapshot = await _firestore.collection('products').get();
      return snapshot.docs
          .where((doc) {
            final data = doc.data();
            return data['imageUrl'] != null && data['imageUrl'].toString().isNotEmpty;
          })
          .map((doc) {
            final data = doc.data();
            data['id'] = doc.id;
            return data;
          })
          .toList();
    } catch (e) {
      print('Error fetching product images: $e');
      return [];
    }
  }

  static Future<List<Map<String, dynamic>>> _getCategoryImages() async {
    try {
      final snapshot = await _firestore.collection('categories').get();
      return snapshot.docs
          .where((doc) {
            final data = doc.data();
            return data['imageUrl'] != null && data['imageUrl'].toString().isNotEmpty;
          })
          .map((doc) {
            final data = doc.data();
            data['id'] = doc.id;
            return data;
          })
          .toList();
    } catch (e) {
      print('Error fetching category images: $e');
      return [];
    }
  }

  static Future<List<Map<String, dynamic>>> _getBannerImages() async {
    try {
      final snapshot = await _firestore.collection('banners').get();
      return snapshot.docs
          .where((doc) {
            final data = doc.data();
            return data['imageUrl'] != null && data['imageUrl'].toString().isNotEmpty;
          })
          .map((doc) {
            final data = doc.data();
            data['id'] = doc.id;
            return data;
          })
          .toList();
    } catch (e) {
      print('Error fetching banner images: $e');
      return [];
    }
  }

  // Quick method to call from anywhere in your app
  static Future<void> debugPrintAllImages() async {
    await printAllImageNames();
  }

  // Export to a format that can be easily shared
  static Future<String> exportImagesList() async {
    try {
      final names = await getAllImageNames();
      final urls = await getAllImageUrls();

      final buffer = StringBuffer();
      buffer.writeln('DAILY MILK ADMIN - IMAGE LIST');
      buffer.writeln('Generated: ${DateTime.now()}');
      buffer.writeln('Total Images: ${names.length}');
      buffer.writeln('=' * 50);
      buffer.writeln();

      for (int i = 0; i < names.length && i < urls.length; i++) {
        buffer.writeln('${i + 1}. ${names[i]}');
        buffer.writeln('   ${urls[i]}');
        buffer.writeln();
      }

      return buffer.toString();
    } catch (e) {
      return 'Error generating export: $e';
    }
  }
}
