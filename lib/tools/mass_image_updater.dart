import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../widgets/custom_button.dart';

class MassImageUpdater extends ConsumerStatefulWidget {
  const MassImageUpdater({Key? key}) : super(key: key);

  @override
  ConsumerState<MassImageUpdater> createState() => _MassImageUpdaterState();
}

class _MassImageUpdaterState extends ConsumerState<MassImageUpdater> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool _isUpdating = false;
  List<Map<String, dynamic>> _products = [];
  List<Map<String, dynamic>> _updatedProducts = [];
  String _currentOperation = '';

  // Predefined image URLs for different categories
  final Map<String, List<String>> _categoryImages = {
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
      'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155848/teja_dailymilk/organic_milk_1L.jpg',
      'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155849/teja_dailymilk/low_fat_milk.jpg',
    ],
    'dairy': [
      'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155851/teja_dailymilk/organic_butter_500g.jpg',
      'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155852/teja_dailymilk/fresh_cheese_block.jpg',
      'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155853/teja_dailymilk/greek_yogurt_cup.jpg',
      'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155854/teja_dailymilk/cream_cheese.jpg',
      'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155855/teja_dailymilk/cottage_cheese.jpg',
    ],
    'bakery': [
      'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155854/teja_dailymilk/whole_wheat_bread.jpg',
      'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155855/teja_dailymilk/fresh_croissant.jpg',
      'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155856/teja_dailymilk/artisan_sourdough.jpg',
      'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155857/teja_dailymilk/dinner_rolls.jpg',
      'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155858/teja_dailymilk/bagels.jpg',
    ],
    'beverages': [
      'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155857/teja_dailymilk/fresh_orange_juice.jpg',
      'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155858/teja_dailymilk/apple_juice_1L.jpg',
      'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155859/teja_dailymilk/mixed_fruit_smoothie.jpg',
      'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155860/teja_dailymilk/green_tea.jpg',
      'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155861/teja_dailymilk/energy_drink.jpg',
    ],
  };

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    try {
      final snapshot = await _firestore.collection('products').get();
      _products = snapshot.docs.map((doc) {
        final data = doc.data();
        data['docId'] = doc.id;
        return data;
      }).toList();

      print('📊 Loaded ${_products.length} products');
      setState(() {});
    } catch (e) {
      _showMessage('Error loading products: $e');
    }
  }

  Future<void> _updateAllImageUrls() async {
    setState(() {
      _isUpdating = true;
      _currentOperation = 'Updating image URLs for all products...';
      _updatedProducts.clear();
    });

    try {
      int updatedCount = 0;
      int totalProducts = _products.length;

      for (int i = 0; i < _products.length; i++) {
        final product = _products[i];
        final docId = product['docId'];
        final productName = product['name'] ?? 'Unknown';
        final category = (product['category'] ?? '').toLowerCase();
        final currentImageUrl = product['imageUrl'] ?? '';

        setState(() {
          _currentOperation = 'Updating ${i + 1}/$totalProducts: $productName';
        });

        // Skip if product already has an image URL
        if (currentImageUrl.isNotEmpty && currentImageUrl.startsWith('http')) {
          print('⏭️ Skipping $productName - already has image URL');
          continue;
        }

        // Get appropriate image URL based on category
        String newImageUrl = _getImageUrlForProduct(product, i);

        if (newImageUrl.isNotEmpty) {
          try {
            // Update in Firestore
            await _firestore.collection('products').doc(docId).update({
              'imageUrl': newImageUrl,
              'image_updated_by': 'mass_updater',
              'image_updated_at': FieldValue.serverTimestamp(),
            });

            updatedCount++;
            _updatedProducts.add({
              'name': productName,
              'category': category,
              'imageUrl': newImageUrl,
              'docId': docId,
            });

            print('✅ Updated $productName: $newImageUrl');
          } catch (e) {
            print('❌ Failed to update $productName: $e');
          }
        }

        // Small delay to avoid overwhelming Firestore
        await Future.delayed(const Duration(milliseconds: 100));
      }

      _showMessage(
        'Successfully updated $updatedCount out of $totalProducts products!',
        isSuccess: true,
      );

      // Reload products to see updated data
      await _loadProducts();
    } catch (e) {
      _showMessage('Error during mass update: $e');
    } finally {
      setState(() {
        _isUpdating = false;
        _currentOperation = '';
      });
    }
  }

  String _getImageUrlForProduct(Map<String, dynamic> product, int index) {
    final category = (product['category'] ?? '').toLowerCase();
    final productName = (product['name'] ?? '').toLowerCase();

    // First, try to match by category
    if (_categoryImages.containsKey(category)) {
      final categoryUrls = _categoryImages[category]!;
      return categoryUrls[index % categoryUrls.length];
    }

    // Try to match by product name keywords
    for (final categoryKey in _categoryImages.keys) {
      if (productName.contains(categoryKey) || category.contains(categoryKey)) {
        final categoryUrls = _categoryImages[categoryKey]!;
        return categoryUrls[index % categoryUrls.length];
      }
    }

    // Fallback to fresh veg images
    final fallbackUrls = _categoryImages['fresh veg']!;
    return fallbackUrls[index % fallbackUrls.length];
  }

  Future<void> _previewUpdate() async {
    setState(() {
      _currentOperation = 'Generating preview...';
    });

    _updatedProducts.clear();

    for (int i = 0; i < _products.length; i++) {
      final product = _products[i];
      final productName = product['name'] ?? 'Unknown';
      final category = (product['category'] ?? '').toLowerCase();
      final currentImageUrl = product['imageUrl'] ?? '';

      if (currentImageUrl.isEmpty || !currentImageUrl.startsWith('http')) {
        String newImageUrl = _getImageUrlForProduct(product, i);

        _updatedProducts.add({
          'name': productName,
          'category': category,
          'currentUrl': currentImageUrl,
          'newUrl': newImageUrl,
          'docId': product['docId'],
        });
      }
    }

    setState(() {
      _currentOperation = '';
    });

    _showMessage(
      'Preview generated! ${_updatedProducts.length} products will be updated.',
      isSuccess: true,
    );
  }

  void _showMessage(String message, {bool isSuccess = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isSuccess ? Icons.check_circle : Icons.error,
              color: Colors.white,
            ),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: isSuccess ? Colors.green : Colors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        duration: Duration(seconds: isSuccess ? 3 : 5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Mass Image URL Updater'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Current Operation
            if (_currentOperation.isNotEmpty) ...[
              Card(
                color: Colors.blue[50],
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          _currentOperation,
                          style: const TextStyle(fontWeight: FontWeight.w500),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Statistics
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    'Total Products',
                    '${_products.length}',
                    Icons.inventory_2,
                    Colors.blue,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildStatCard(
                    'Missing Images',
                    '${_products.where((p) => (p['imageUrl'] ?? '').isEmpty).length}',
                    Icons.image_not_supported,
                    Colors.orange,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Action Buttons
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Mass Update Actions',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'This tool will automatically assign appropriate image URLs to all products based on their category and name.',
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: CustomButton(
                            text: 'Preview Update',
                            onPressed: _isUpdating ? null : _previewUpdate,
                            icon: Icons.preview,
                            type: ButtonType.info,
                            size: ButtonSize.large,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: CustomButton(
                            text: 'Update All Images',
                            onPressed: _isUpdating ? null : _updateAllImageUrls,
                            isLoading: _isUpdating,
                            icon: Icons.update,
                            type: ButtonType.primary,
                            size: ButtonSize.large,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Products Preview/Results
            if (_updatedProducts.isNotEmpty) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _isUpdating
                            ? 'Updated Products (${_updatedProducts.length})'
                            : 'Preview - Products to Update (${_updatedProducts.length})',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _updatedProducts.length.clamp(0, 10),
                        itemBuilder: (context, index) {
                          final product = _updatedProducts[index];
                          return ListTile(
                            dense: true,
                            leading: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: Colors.grey[300]!),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: Image.network(
                                  product['newUrl'] ??
                                      product['imageUrl'] ??
                                      '',
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return const Icon(Icons.image);
                                  },
                                ),
                              ),
                            ),
                            title: Text(
                              product['name'] ?? 'Unknown',
                              style: const TextStyle(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            subtitle: Text(
                              'Category: ${product['category'] ?? 'Unknown'}',
                              style: const TextStyle(fontSize: 12),
                            ),
                            trailing: Icon(
                              _isUpdating ? Icons.check_circle : Icons.preview,
                              color: _isUpdating ? Colors.green : Colors.blue,
                            ),
                          );
                        },
                      ),
                      if (_updatedProducts.length > 10) ...[
                        const SizedBox(height: 8),
                        Text(
                          'And ${_updatedProducts.length - 10} more...',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],

            const SizedBox(height: 24),

            // Instructions
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.info, color: Color(0xFF4ECDC4)),
                        const SizedBox(width: 8),
                        Text(
                          'How It Works',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      '1. Click "Preview Update" to see which products will be updated\n'
                      '2. Review the preview to ensure correct image assignments\n'
                      '3. Click "Update All Images" to apply changes to Firestore\n'
                      '4. Images are assigned based on product category and name\n'
                      '5. All images are hosted on Cloudinary for fast loading\n'
                      '6. Products with existing image URLs are skipped',
                      style: TextStyle(height: 1.5),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              title,
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
