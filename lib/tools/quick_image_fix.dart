import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class QuickImageFix {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Predefined image URLs for different products
  static final Map<String, String> _productImages = {
    'spinach_leaves':
        'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155848/teja_dailymilk/fresh_spinach_leaves.jpg',
    'organic_lettuce':
        'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155849/teja_dailymilk/organic_lettuce.jpg',
    'mixed_vegetables':
        'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155850/teja_dailymilk/mixed_green_vegetables.jpg',
    'fresh_tomatoes':
        'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155851/teja_dailymilk/fresh_tomatoes.jpg',
    'organic_carrots':
        'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155852/teja_dailymilk/organic_carrots.jpg',
    'bell_peppers':
        'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155853/teja_dailymilk/green_bell_peppers.jpg',
    'fresh_broccoli':
        'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155854/teja_dailymilk/fresh_broccoli.jpg',
    'organic_onions':
        'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155855/teja_dailymilk/organic_onions.jpg',
    'fresh_milk':
        'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155845/teja_dailymilk/fresh_organic_milk_1L.jpg',
    'whole_milk':
        'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155846/teja_dailymilk/whole_milk_2L.jpg',
    'skimmed_milk':
        'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155847/teja_dailymilk/skimmed_milk_500ml.jpg',
    'organic_butter':
        'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155851/teja_dailymilk/organic_butter_500g.jpg',
    'fresh_cheese':
        'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155852/teja_dailymilk/fresh_cheese_block.jpg',
    'greek_yogurt':
        'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155853/teja_dailymilk/greek_yogurt_cup.jpg',
    'wheat_bread':
        'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155854/teja_dailymilk/whole_wheat_bread.jpg',
    'fresh_croissant':
        'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155855/teja_dailymilk/fresh_croissant.jpg',
    'orange_juice':
        'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155857/teja_dailymilk/fresh_orange_juice.jpg',
    'apple_juice':
        'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155858/teja_dailymilk/apple_juice_1L.jpg',
  };

  // Category-based image assignment
  static final Map<String, List<String>> _categoryImages = {
    'fresh veg': [
      'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155848/teja_dailymilk/fresh_spinach_leaves.jpg',
      'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155849/teja_dailymilk/organic_lettuce.jpg',
      'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155850/teja_dailymilk/mixed_green_vegetables.jpg',
      'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155851/teja_dailymilk/fresh_tomatoes.jpg',
      'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155852/teja_dailymilk/organic_carrots.jpg',
      'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155853/teja_dailymilk/green_bell_peppers.jpg',
      'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155854/teja_dailymilk/fresh_broccoli.jpg',
      'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155855/teja_dailymilk/organic_onions.jpg',
    ],
    'milk': [
      'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155845/teja_dailymilk/fresh_organic_milk_1L.jpg',
      'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155846/teja_dailymilk/whole_milk_2L.jpg',
      'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155847/teja_dailymilk/skimmed_milk_500ml.jpg',
    ],
    'dairy': [
      'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155851/teja_dailymilk/organic_butter_500g.jpg',
      'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155852/teja_dailymilk/fresh_cheese_block.jpg',
      'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155853/teja_dailymilk/greek_yogurt_cup.jpg',
    ],
    'bakery': [
      'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155854/teja_dailymilk/whole_wheat_bread.jpg',
      'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155855/teja_dailymilk/fresh_croissant.jpg',
      'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155856/teja_dailymilk/artisan_sourdough.jpg',
    ],
    'beverages': [
      'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155857/teja_dailymilk/fresh_orange_juice.jpg',
      'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155858/teja_dailymilk/apple_juice_1L.jpg',
      'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155859/teja_dailymilk/mixed_fruit_smoothie.jpg',
    ],
  };

  /// Fix all products with empty imageUrl fields
  static Future<Map<String, dynamic>> fixAllProductImages() async {
    print('🚀 Starting quick image fix for all products...');

    int totalUpdated = 0;
    int totalProcessed = 0;
    List<String> updatedProducts = [];
    List<String> errors = [];

    try {
      // Get all products with empty imageUrl
      final snapshot = await _firestore
          .collection('products')
          .where('imageUrl', isEqualTo: '')
          .get();

      print('📋 Found ${snapshot.docs.length} products with empty imageUrl');

      // Also get products where imageUrl field doesn't exist
      final allSnapshot = await _firestore.collection('products').get();
      final missingImageUrl = allSnapshot.docs
          .where(
            (doc) =>
                !doc.data().containsKey('imageUrl') ||
                (doc.data()['imageUrl'] ?? '').toString().isEmpty,
          )
          .toList();

      print('📋 Total products needing image URLs: ${missingImageUrl.length}');

      for (int i = 0; i < missingImageUrl.length; i++) {
        final doc = missingImageUrl[i];
        final data = doc.data();
        final productName = data['name'] ?? 'Unknown Product';
        final category = (data['category'] ?? 'fresh veg').toLowerCase();

        totalProcessed++;

        try {
          // Get appropriate image URL
          String imageUrl = _getImageUrlForProduct(data, i);

          // Update the document
          await _firestore.collection('products').doc(doc.id).update({
            'imageUrl': imageUrl,
            'image_updated_by': 'quick_fix',
            'image_updated_at': FieldValue.serverTimestamp(),
          });

          totalUpdated++;
          updatedProducts.add('$productName -> $imageUrl');

          print('✅ Updated: $productName');
          print('   Category: $category');
          print('   Image: $imageUrl');
        } catch (e) {
          errors.add('Failed to update $productName: $e');
          print('❌ Error updating $productName: $e');
        }

        // Small delay to avoid overwhelming Firestore
        if (i % 10 == 0) {
          await Future.delayed(const Duration(milliseconds: 200));
        }
      }

      final results = {
        'success': true,
        'total_processed': totalProcessed,
        'total_updated': totalUpdated,
        'updated_products': updatedProducts,
        'errors': errors,
      };

      print('🎉 Quick fix completed!');
      print('   Processed: $totalProcessed products');
      print('   Updated: $totalUpdated products');
      print('   Errors: ${errors.length}');

      return results;
    } catch (e) {
      print('❌ Quick fix failed: $e');
      return {
        'success': false,
        'error': e.toString(),
        'total_processed': totalProcessed,
        'total_updated': totalUpdated,
      };
    }
  }

  /// Get appropriate image URL for a product
  static String _getImageUrlForProduct(
    Map<String, dynamic> productData,
    int index,
  ) {
    final category = (productData['category'] ?? 'fresh veg').toLowerCase();
    final productName = (productData['name'] ?? '').toLowerCase();

    // Try to match by specific product name first
    for (final key in _productImages.keys) {
      if (productName.contains(key.replaceAll('_', ' ')) ||
          productName.contains(key.replaceAll('_', ''))) {
        return _productImages[key]!;
      }
    }

    // Match by category
    if (_categoryImages.containsKey(category)) {
      final categoryUrls = _categoryImages[category]!;
      return categoryUrls[index % categoryUrls.length];
    }

    // Try partial category matching
    for (final categoryKey in _categoryImages.keys) {
      if (category.contains(categoryKey) || categoryKey.contains(category)) {
        final categoryUrls = _categoryImages[categoryKey]!;
        return categoryUrls[index % categoryUrls.length];
      }
    }

    // Default to fresh veg
    final defaultUrls = _categoryImages['fresh veg']!;
    return defaultUrls[index % defaultUrls.length];
  }

  /// Fix specific product by ID
  static Future<bool> fixProductImage(
    String productId, {
    String? specificImageUrl,
  }) async {
    try {
      final doc = await _firestore.collection('products').doc(productId).get();

      if (!doc.exists) {
        print('❌ Product not found: $productId');
        return false;
      }

      final data = doc.data()!;
      final productName = data['name'] ?? 'Unknown';

      String imageUrl;
      if (specificImageUrl != null) {
        imageUrl = specificImageUrl;
      } else {
        imageUrl = _getImageUrlForProduct(data, 0);
      }

      await _firestore.collection('products').doc(productId).update({
        'imageUrl': imageUrl,
        'image_updated_by': 'quick_fix_single',
        'image_updated_at': FieldValue.serverTimestamp(),
      });

      print('✅ Fixed single product: $productName -> $imageUrl');
      return true;
    } catch (e) {
      print('❌ Error fixing product $productId: $e');
      return false;
    }
  }

  /// Fix specific product by name
  static Future<bool> fixProductByName(
    String productName, {
    String? specificImageUrl,
  }) async {
    try {
      final snapshot = await _firestore
          .collection('products')
          .where('name', isEqualTo: productName)
          .get();

      if (snapshot.docs.isEmpty) {
        print('❌ Product not found: $productName');
        return false;
      }

      final doc = snapshot.docs.first;
      return await fixProductImage(doc.id, specificImageUrl: specificImageUrl);
    } catch (e) {
      print('❌ Error fixing product by name "$productName": $e');
      return false;
    }
  }

  /// Get statistics about products needing image fixes
  static Future<Map<String, dynamic>> getImageStats() async {
    try {
      final allSnapshot = await _firestore.collection('products').get();
      final totalProducts = allSnapshot.docs.length;

      final withImages = allSnapshot.docs
          .where(
            (doc) =>
                doc.data().containsKey('imageUrl') &&
                (doc.data()['imageUrl'] ?? '').toString().isNotEmpty &&
                doc.data()['imageUrl'].toString().startsWith('http'),
          )
          .length;

      final withoutImages = totalProducts - withImages;

      return {
        'total_products': totalProducts,
        'with_images': withImages,
        'without_images': withoutImages,
        'percentage_with_images': totalProducts > 0
            ? ((withImages / totalProducts) * 100).round()
            : 0,
      };
    } catch (e) {
      print('❌ Error getting image stats: $e');
      return {
        'error': e.toString(),
        'total_products': 0,
        'with_images': 0,
        'without_images': 0,
        'percentage_with_images': 0,
      };
    }
  }

  /// Test function to verify the fix will work
  static Future<bool> testImageUrls() async {
    print('🧪 Testing image URLs...');

    bool allValid = true;
    int testedCount = 0;

    for (final category in _categoryImages.keys) {
      for (final url in _categoryImages[category]!) {
        testedCount++;
        try {
          // Simple URL validation
          final uri = Uri.parse(url);
          if (!uri.hasScheme || !uri.host.contains('cloudinary.com')) {
            print('❌ Invalid URL format: $url');
            allValid = false;
          } else {
            print('✅ Valid URL: $url');
          }
        } catch (e) {
          print('❌ URL parse error: $url - $e');
          allValid = false;
        }
      }
    }

    print('🧪 Test completed: $testedCount URLs tested');
    print(allValid ? '✅ All URLs are valid' : '❌ Some URLs are invalid');

    return allValid;
  }
}

/// Widget to run quick fix with UI
class QuickImageFixWidget extends StatefulWidget {
  const QuickImageFixWidget({Key? key}) : super(key: key);

  @override
  State<QuickImageFixWidget> createState() => _QuickImageFixWidgetState();
}

class _QuickImageFixWidgetState extends State<QuickImageFixWidget> {
  bool _isRunning = false;
  Map<String, dynamic>? _results;
  Map<String, dynamic>? _stats;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final stats = await QuickImageFix.getImageStats();
    setState(() => _stats = stats);
  }

  Future<void> _runQuickFix() async {
    setState(() => _isRunning = true);

    try {
      final results = await QuickImageFix.fixAllProductImages();
      setState(() => _results = results);

      // Reload stats
      await _loadStats();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            results['success'] == true
                ? 'Successfully updated ${results['total_updated']} products!'
                : 'Fix failed: ${results['error']}',
          ),
          backgroundColor: results['success'] == true
              ? Colors.green
              : Colors.red,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    } finally {
      setState(() => _isRunning = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quick Image Fix'),
        backgroundColor: Colors.orange[700],
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Stats Card
            if (_stats != null) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Image Statistics',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text('Total Products: ${_stats!['total_products']}'),
                      Text('With Images: ${_stats!['with_images']}'),
                      Text('Without Images: ${_stats!['without_images']}'),
                      Text('Coverage: ${_stats!['percentage_with_images']}%'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Action Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isRunning ? null : _runQuickFix,
                icon: _isRunning
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.auto_fix_high),
                label: Text(_isRunning ? 'Fixing Images...' : 'Fix All Images'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange[700],
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(16),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Results
            if (_results != null) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _results!['success'] == true
                            ? 'Fix Completed ✅'
                            : 'Fix Failed ❌',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text('Processed: ${_results!['total_processed'] ?? 0}'),
                      Text('Updated: ${_results!['total_updated'] ?? 0}'),
                      if (_results!['errors'] != null &&
                          _results!['errors'].isNotEmpty)
                        Text('Errors: ${(_results!['errors'] as List).length}'),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
