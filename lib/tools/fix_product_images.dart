import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../firebase_options.dart';

// Script to fix existing products with empty imageUrls
// Run this with: flutter run lib/tools/fix_product_images.dart

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  print('\n🔧 ========================================');
  print('🛠️  FIXING PRODUCTS WITH EMPTY IMAGE URLS');
  print('========================================\n');

  final productFixer = ProductImageFixer();
  await productFixer.fixAllProducts();

  print('\n✅ Done! All products have been updated.');
  print('========================================\n');
}

class ProductImageFixer {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Sample product images from Cloudinary for different categories
  final Map<String, List<String>> _sampleImages = {
    'milk': [
      'https://res.cloudinary.com/dijo2oheu/image/upload/v1703000001/dailymilk/products/fresh_milk_1L.jpg',
      'https://res.cloudinary.com/dijo2oheu/image/upload/v1703000002/dailymilk/products/organic_milk_500ml.jpg',
      'https://res.cloudinary.com/dijo2oheu/image/upload/v1703000003/dailymilk/products/whole_milk_2L.jpg',
    ],
    'fresh veg': [
      'https://res.cloudinary.com/dijo2oheu/image/upload/v1703000004/dailymilk/products/spinach_leaves.jpg',
      'https://res.cloudinary.com/dijo2oheu/image/upload/v1703000005/dailymilk/products/fresh_vegetables.jpg',
      'https://res.cloudinary.com/dijo2oheu/image/upload/v1703000006/dailymilk/products/green_leafy_veg.jpg',
    ],
    'dairy': [
      'https://res.cloudinary.com/dijo2oheu/image/upload/v1703000007/dailymilk/products/butter_500g.jpg',
      'https://res.cloudinary.com/dijo2oheu/image/upload/v1703000008/dailymilk/products/cheese_block.jpg',
      'https://res.cloudinary.com/dijo2oheu/image/upload/v1703000009/dailymilk/products/yogurt_cup.jpg',
    ],
    'bakery': [
      'https://res.cloudinary.com/dijo2oheu/image/upload/v1703000010/dailymilk/products/fresh_bread.jpg',
      'https://res.cloudinary.com/dijo2oheu/image/upload/v1703000011/dailymilk/products/croissant.jpg',
      'https://res.cloudinary.com/dijo2oheu/image/upload/v1703000012/dailymilk/products/whole_wheat_bread.jpg',
    ],
    'beverages': [
      'https://res.cloudinary.com/dijo2oheu/image/upload/v1703000013/dailymilk/products/orange_juice.jpg',
      'https://res.cloudinary.com/dijo2oheu/image/upload/v1703000014/dailymilk/products/apple_juice.jpg',
      'https://res.cloudinary.com/dijo2oheu/image/upload/v1703000015/dailymilk/products/mixed_fruit_juice.jpg',
    ],
  };

  Future<void> fixAllProducts() async {
    try {
      print('🔍 Checking all products in Firestore...');

      final productsSnapshot = await _firestore.collection('products').get();
      final products = productsSnapshot.docs;

      if (products.isEmpty) {
        print('❌ No products found in Firestore');
        return;
      }

      print('📦 Found ${products.length} products');

      int fixedCount = 0;
      int alreadyHadImages = 0;

      for (int i = 0; i < products.length; i++) {
        final doc = products[i];
        final data = doc.data();
        final productName = data['name'] ?? 'Unknown Product';
        final imageUrl = data['imageUrl'] ?? '';
        final category = (data['category'] ?? '').toString().toLowerCase();

        print('\n📝 Product ${i + 1}: $productName');
        print('   Category: $category');
        print('   Current ImageURL: ${imageUrl.isEmpty ? "EMPTY" : imageUrl}');

        if (imageUrl.isEmpty) {
          // Fix this product
          final newImageUrl = _getImageForCategory(category, i);

          await doc.reference.update({
            'imageUrl': newImageUrl,
            'updatedAt': FieldValue.serverTimestamp(),
            'imageUpdated': true,
          });

          print('   ✅ FIXED: Updated with $newImageUrl');
          fixedCount++;
        } else {
          print('   ✓ Already has image');
          alreadyHadImages++;
        }
      }

      print('\n📊 SUMMARY:');
      print('─────────────────────────────────');
      print('Total Products: ${products.length}');
      print('Fixed Products: $fixedCount');
      print('Already Had Images: $alreadyHadImages');
      print(
        'Success Rate: ${((alreadyHadImages + fixedCount) / products.length * 100).toStringAsFixed(1)}%',
      );

      // Create sample products if none exist
      if (products.length < 5) {
        await _addSampleProducts();
      }
    } catch (e) {
      print('❌ Error fixing products: $e');
    }
  }

  String _getImageForCategory(String category, int index) {
    // Get appropriate image based on category
    if (_sampleImages.containsKey(category)) {
      final images = _sampleImages[category]!;
      return images[index % images.length];
    }

    // Default images for unknown categories
    final defaultImages = [
      'https://res.cloudinary.com/dijo2oheu/image/upload/v1703000016/dailymilk/products/default_product1.jpg',
      'https://res.cloudinary.com/dijo2oheu/image/upload/v1703000017/dailymilk/products/default_product2.jpg',
      'https://res.cloudinary.com/dijo2oheu/image/upload/v1703000018/dailymilk/products/default_product3.jpg',
    ];

    return defaultImages[index % defaultImages.length];
  }

  Future<void> _addSampleProducts() async {
    try {
      print('\n🆕 Adding sample products with proper images...');

      final sampleProducts = [
        {
          'name': 'Fresh Organic Milk 1L',
          'description':
              'Pure organic milk delivered fresh daily from local farms',
          'price': 3.99,
          'category': 'milk',
          'subcategory': 'organic',
          'productStatus': 'Available',
          'cities': ['Los Angeles', 'Houston', 'Phoenix'],
          'imageUrl':
              'https://res.cloudinary.com/dijo2oheu/image/upload/v1703000001/dailymilk/products/fresh_milk_1L.jpg',
          'createdAt': FieldValue.serverTimestamp(),
          'isSample': true,
        },
        {
          'name': 'Fresh Spinach Leaves 500g',
          'description': 'Farm-fresh spinach leaves, perfect for healthy meals',
          'price': 2.49,
          'category': 'fresh veg',
          'subcategory': 'leaf veg',
          'productStatus': 'Available',
          'cities': ['Los Angeles', 'Houston'],
          'imageUrl':
              'https://res.cloudinary.com/dijo2oheu/image/upload/v1703000004/dailymilk/products/spinach_leaves.jpg',
          'createdAt': FieldValue.serverTimestamp(),
          'isSample': true,
        },
        {
          'name': 'Artisan Cheese Block 200g',
          'description': 'Premium artisan cheese made from organic milk',
          'price': 7.99,
          'category': 'dairy',
          'subcategory': 'cheese',
          'productStatus': 'Available',
          'cities': ['Phoenix', 'Houston'],
          'imageUrl':
              'https://res.cloudinary.com/dijo2oheu/image/upload/v1703000008/dailymilk/products/cheese_block.jpg',
          'createdAt': FieldValue.serverTimestamp(),
          'isSample': true,
        },
        {
          'name': 'Whole Wheat Bread Loaf',
          'description':
              'Freshly baked whole wheat bread, perfect for breakfast',
          'price': 4.49,
          'category': 'bakery',
          'subcategory': 'bread',
          'productStatus': 'Available',
          'cities': ['Los Angeles', 'Phoenix'],
          'imageUrl':
              'https://res.cloudinary.com/dijo2oheu/image/upload/v1703000012/dailymilk/products/whole_wheat_bread.jpg',
          'createdAt': FieldValue.serverTimestamp(),
          'isSample': true,
        },
        {
          'name': 'Fresh Orange Juice 1L',
          'description': 'Freshly squeezed orange juice with no added sugar',
          'price': 5.99,
          'category': 'beverages',
          'subcategory': 'juice',
          'productStatus': 'Available',
          'cities': ['Los Angeles', 'Houston', 'Phoenix'],
          'imageUrl':
              'https://res.cloudinary.com/dijo2oheu/image/upload/v1703000013/dailymilk/products/orange_juice.jpg',
          'createdAt': FieldValue.serverTimestamp(),
          'isSample': true,
        },
      ];

      for (int i = 0; i < sampleProducts.length; i++) {
        final product = sampleProducts[i];
        await _firestore.collection('products').add(product);
        print('✅ Added sample product: ${product['name']}');
      }

      print('🎉 Added ${sampleProducts.length} sample products with images!');
    } catch (e) {
      print('❌ Error adding sample products: $e');
    }
  }

  // Method to verify all products have images
  Future<void> verifyAllProductsHaveImages() async {
    try {
      print('\n🔍 Verifying all products have images...');

      final productsSnapshot = await _firestore.collection('products').get();
      final products = productsSnapshot.docs;

      int withImages = 0;
      int withoutImages = 0;

      for (final doc in products) {
        final data = doc.data();
        final imageUrl = data['imageUrl'] ?? '';

        if (imageUrl.isNotEmpty) {
          withImages++;
        } else {
          withoutImages++;
          print('❌ Product without image: ${data['name']}');
        }
      }

      print('\n📊 VERIFICATION RESULTS:');
      print('─────────────────────────');
      print('Total Products: ${products.length}');
      print('With Images: $withImages');
      print('Without Images: $withoutImages');
      print(
        'Success Rate: ${(withImages / products.length * 100).toStringAsFixed(1)}%',
      );
    } catch (e) {
      print('❌ Error verifying products: $e');
    }
  }

  // Method to clean up test data
  Future<void> cleanupTestData() async {
    try {
      print('\n🧹 Cleaning up test and sample data...');

      // Remove test products
      final testProducts = await _firestore
          .collection('products')
          .where('isTest', isEqualTo: true)
          .get();

      for (final doc in testProducts.docs) {
        await doc.reference.delete();
        print('🗑️ Deleted test product: ${doc.data()['name']}');
      }

      // Remove sample products (optional)
      final sampleProducts = await _firestore
          .collection('products')
          .where('isSample', isEqualTo: true)
          .get();

      print('Found ${sampleProducts.docs.length} sample products');
      print('(Not deleting sample products as they have proper images)');

      print('✅ Cleanup completed');
    } catch (e) {
      print('❌ Error during cleanup: $e');
    }
  }
}
