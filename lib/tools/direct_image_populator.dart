import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DirectImagePopulator extends StatefulWidget {
  const DirectImagePopulator({Key? key}) : super(key: key);

  @override
  State<DirectImagePopulator> createState() => _DirectImagePopulatorState();
}

class _DirectImagePopulatorState extends State<DirectImagePopulator> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool _isRunning = false;
  String _status = '';
  int _totalProducts = 0;
  int _updatedProducts = 0;
  List<String> _updateLog = [];

  // Direct Cloudinary URLs for immediate use
  final List<String> _imageUrls = [
    'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155848/teja_dailymilk/fresh_spinach_leaves.jpg',
    'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155849/teja_dailymilk/organic_lettuce.jpg',
    'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155850/teja_dailymilk/mixed_green_vegetables.jpg',
    'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155851/teja_dailymilk/fresh_tomatoes.jpg',
    'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155852/teja_dailymilk/organic_carrots.jpg',
    'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155853/teja_dailymilk/green_bell_peppers.jpg',
    'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155854/teja_dailymilk/fresh_broccoli.jpg',
    'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155855/teja_dailymilk/organic_onions.jpg',
    'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155845/teja_dailymilk/fresh_organic_milk_1L.jpg',
    'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155846/teja_dailymilk/whole_milk_2L.jpg',
    'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155847/teja_dailymilk/skimmed_milk_500ml.jpg',
    'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155851/teja_dailymilk/organic_butter_500g.jpg',
    'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155852/teja_dailymilk/fresh_cheese_block.jpg',
    'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155853/teja_dailymilk/greek_yogurt_cup.jpg',
    'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155854/teja_dailymilk/whole_wheat_bread.jpg',
    'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155855/teja_dailymilk/fresh_croissant.jpg',
    'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155856/teja_dailymilk/artisan_sourdough.jpg',
    'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155857/teja_dailymilk/fresh_orange_juice.jpg',
    'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155858/teja_dailymilk/apple_juice_1L.jpg',
    'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155859/teja_dailymilk/mixed_fruit_smoothie.jpg',
  ];

  Future<void> _populateAllImages() async {
    setState(() {
      _isRunning = true;
      _status = 'Starting image population...';
      _totalProducts = 0;
      _updatedProducts = 0;
      _updateLog.clear();
    });

    try {
      // Get ALL products from Firestore
      setState(() => _status = 'Fetching all products...');
      final snapshot = await _firestore.collection('products').get();

      _totalProducts = snapshot.docs.length;
      setState(() => _status = 'Found $_totalProducts products. Updating...');

      // Update each product with an image URL
      for (int i = 0; i < snapshot.docs.length; i++) {
        final doc = snapshot.docs[i];
        final data = doc.data();
        final productName = data['name'] ?? 'Unknown Product';
        final currentImageUrl = data['imageUrl'] ?? '';

        setState(
          () => _status = 'Updating ${i + 1}/$_totalProducts: $productName',
        );

        try {
          // Skip if already has a valid image URL
          if (currentImageUrl.isNotEmpty &&
              currentImageUrl.startsWith('http')) {
            _updateLog.add('SKIPPED: $productName (already has image)');
            continue;
          }

          // Get image URL for this product
          String imageUrl = _getImageUrlForProduct(data, i);

          // Update the document in Firestore
          await _firestore.collection('products').doc(doc.id).update({
            'imageUrl': imageUrl,
            'imageUpdatedAt': FieldValue.serverTimestamp(),
            'imageUpdatedBy': 'direct_populator',
          });

          _updatedProducts++;
          _updateLog.add(
            'UPDATED: $productName -> ${imageUrl.split('/').last}',
          );

          setState(() {});

          // Small delay to avoid overwhelming Firestore
          await Future.delayed(const Duration(milliseconds: 50));
        } catch (e) {
          _updateLog.add('ERROR: $productName - $e');
          print('Error updating $productName: $e');
        }
      }

      setState(
        () => _status =
            'Completed! Updated $_updatedProducts out of $_totalProducts products.',
      );

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Successfully updated $_updatedProducts products with image URLs!',
          ),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 5),
        ),
      );
    } catch (e) {
      setState(() => _status = 'Error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    } finally {
      setState(() => _isRunning = false);
    }
  }

  String _getImageUrlForProduct(Map<String, dynamic> data, int index) {
    final category = (data['category'] ?? '').toString().toLowerCase();
    final productName = (data['name'] ?? '').toString().toLowerCase();

    // Specific matching for known products
    if (productName.contains('spinach')) {
      return 'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155848/teja_dailymilk/fresh_spinach_leaves.jpg';
    }
    if (productName.contains('milk')) {
      return 'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155845/teja_dailymilk/fresh_organic_milk_1L.jpg';
    }
    if (productName.contains('cheese')) {
      return 'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155852/teja_dailymilk/fresh_cheese_block.jpg';
    }
    if (productName.contains('lettuce')) {
      return 'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155849/teja_dailymilk/organic_lettuce.jpg';
    }
    if (productName.contains('tomato')) {
      return 'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155851/teja_dailymilk/fresh_tomatoes.jpg';
    }
    if (productName.contains('carrot')) {
      return 'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155852/teja_dailymilk/organic_carrots.jpg';
    }
    if (productName.contains('yogurt')) {
      return 'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155853/teja_dailymilk/greek_yogurt_cup.jpg';
    }
    if (productName.contains('bread')) {
      return 'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155854/teja_dailymilk/whole_wheat_bread.jpg';
    }
    if (productName.contains('juice')) {
      return 'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155857/teja_dailymilk/fresh_orange_juice.jpg';
    }

    // Category-based assignment
    if (category.contains('fresh') || category.contains('veg')) {
      final vegImages = [
        'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155848/teja_dailymilk/fresh_spinach_leaves.jpg',
        'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155849/teja_dailymilk/organic_lettuce.jpg',
        'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155850/teja_dailymilk/mixed_green_vegetables.jpg',
        'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155851/teja_dailymilk/fresh_tomatoes.jpg',
        'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155852/teja_dailymilk/organic_carrots.jpg',
      ];
      return vegImages[index % vegImages.length];
    }

    if (category.contains('milk') || category.contains('dairy')) {
      final dairyImages = [
        'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155845/teja_dailymilk/fresh_organic_milk_1L.jpg',
        'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155846/teja_dailymilk/whole_milk_2L.jpg',
        'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155852/teja_dailymilk/fresh_cheese_block.jpg',
        'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155853/teja_dailymilk/greek_yogurt_cup.jpg',
      ];
      return dairyImages[index % dairyImages.length];
    }

    // Default: cycle through all available images
    return _imageUrls[index % _imageUrls.length];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Direct Image Populator'),
        backgroundColor: Colors.red[700],
        foregroundColor: Colors.white,
        elevation: 1,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Warning Card
            Card(
              color: Colors.orange[50],
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.warning, color: Colors.orange[700]),
                        const SizedBox(width: 8),
                        Text(
                          'Direct Image Population',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.orange[700],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'This will directly populate ALL products in Firestore with image URLs. This action will immediately fix the image display issue in your Teja application.',
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Status Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Status',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (_status.isNotEmpty) ...[
                      Text(_status),
                      const SizedBox(height: 8),
                    ],
                    if (_totalProducts > 0) ...[
                      Text('Total Products: $_totalProducts'),
                      Text('Updated Products: $_updatedProducts'),
                      LinearProgressIndicator(
                        value: _totalProducts > 0
                            ? _updatedProducts / _totalProducts
                            : 0,
                        backgroundColor: Colors.grey[300],
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Action Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isRunning ? null : _populateAllImages,
                icon: _isRunning
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.cloud_upload),
                label: Text(
                  _isRunning
                      ? 'Populating Images...'
                      : 'POPULATE ALL IMAGES NOW',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red[700],
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(16),
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Update Log
            if (_updateLog.isNotEmpty) ...[
              Text(
                'Update Log',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: ListView.builder(
                      itemCount: _updateLog.length,
                      itemBuilder: (context, index) {
                        final log = _updateLog[index];
                        final isError = log.startsWith('ERROR');
                        final isSkipped = log.startsWith('SKIPPED');
                        final isUpdated = log.startsWith('UPDATED');

                        return Text(
                          log,
                          style: TextStyle(
                            fontSize: 12,
                            fontFamily: 'monospace',
                            color: isError
                                ? Colors.red
                                : isSkipped
                                ? Colors.orange
                                : isUpdated
                                ? Colors.green
                                : Colors.black,
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ],

            const SizedBox(height: 16),

            // Instructions
            Card(
              color: Colors.blue[50],
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.info, color: Colors.blue[700]),
                        const SizedBox(width: 8),
                        Text(
                          'Instructions',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue[700],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      '1. Click "POPULATE ALL IMAGES NOW" button\n'
                      '2. Wait for the process to complete\n'
                      '3. Check your Firestore - imageUrl fields will be populated\n'
                      '4. Open Teja application - images should now display\n'
                      '5. Categories and deals will show actual product photos',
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
}
