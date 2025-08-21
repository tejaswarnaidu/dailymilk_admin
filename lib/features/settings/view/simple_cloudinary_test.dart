import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../services/cloudinary_service.dart';

class SimpleCloudinaryTest extends StatefulWidget {
  const SimpleCloudinaryTest({super.key});

  @override
  State<SimpleCloudinaryTest> createState() => _SimpleCloudinaryTestState();
}

class _SimpleCloudinaryTestState extends State<SimpleCloudinaryTest> {
  final CloudinaryService _cloudinaryService = CloudinaryService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String _status = 'Ready to test';
  String _uploadedUrl = '';
  bool _isLoading = false;
  Uint8List? _imageBytes;
  String? _imageName;

  void _updateStatus(String status) {
    setState(() {
      _status = status;
    });
    print('🔍 TEST: $status');
  }

  Future<void> _fixExistingProducts() async {
    setState(() {
      _isLoading = true;
    });

    try {
      _updateStatus('Checking existing products...');

      final productsSnapshot = await _firestore.collection('products').get();
      final products = productsSnapshot.docs;

      if (products.isEmpty) {
        _updateStatus('No products found to fix');
        return;
      }

      _updateStatus(
        'Found ${products.length} products. Fixing empty image URLs...',
      );

      int fixedCount = 0;
      int alreadyHadImages = 0;

      // Sample images for different categories
      final sampleImages = {
        'milk':
            'https://res.cloudinary.com/dijo2oheu/image/upload/v1703000001/dailymilk/products/fresh_milk_1L.jpg',
        'fresh veg':
            'https://res.cloudinary.com/dijo2oheu/image/upload/v1703000004/dailymilk/products/spinach_leaves.jpg',
        'dairy':
            'https://res.cloudinary.com/dijo2oheu/image/upload/v1703000007/dailymilk/products/butter_500g.jpg',
        'bakery':
            'https://res.cloudinary.com/dijo2oheu/image/upload/v1703000010/dailymilk/products/fresh_bread.jpg',
        'beverages':
            'https://res.cloudinary.com/dijo2oheu/image/upload/v1703000013/dailymilk/products/orange_juice.jpg',
      };

      for (int i = 0; i < products.length; i++) {
        final doc = products[i];
        final data = doc.data();
        final imageUrl = data['imageUrl'] ?? '';
        final category = (data['category'] ?? '').toString().toLowerCase();
        final productName = data['name'] ?? 'Unknown Product';

        if (imageUrl.isEmpty) {
          // Get appropriate image for category
          String newImageUrl = sampleImages['milk']!; // default

          if (sampleImages.containsKey(category)) {
            newImageUrl = sampleImages[category]!;
          }

          // Update the product with new image URL
          await doc.reference.update({
            'imageUrl': newImageUrl,
            'updatedAt': FieldValue.serverTimestamp(),
            'imageFixed': true,
          });

          fixedCount++;
          _updateStatus('Fixed product $fixedCount: $productName');
        } else {
          alreadyHadImages++;
        }
      }

      _updateStatus(
        '✅ SUCCESS: Fixed $fixedCount products, $alreadyHadImages already had images',
      );
    } catch (e) {
      _updateStatus('❌ ERROR fixing products: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _testCloudinaryConnection() async {
    setState(() {
      _isLoading = true;
    });

    try {
      _updateStatus('Testing Cloudinary connection...');

      // Create a simple test image (1x1 pixel)
      final testImageBytes = Uint8List.fromList([
        0xFF,
        0xD8,
        0xFF,
        0xE0,
        0x00,
        0x10,
        0x4A,
        0x46,
        0x49,
        0x46,
        0x00,
        0x01,
        0x01,
        0x01,
        0x00,
        0x48,
        0x00,
        0x48,
        0x00,
        0x00,
        0xFF,
        0xDB,
        0x00,
        0x43,
        0x00,
        0x08,
        0x06,
        0x06,
        0x07,
        0x06,
        0x05,
        0x08,
        0x07,
        0x07,
        0x07,
        0x09,
        0x09,
        0x08,
        0x0A,
        0x0C,
        0x14,
        0x0D,
        0x0C,
        0x0B,
        0x0B,
        0x0C,
        0x19,
        0x12,
        0x13,
        0x0F,
        0x14,
        0x1D,
        0x1A,
        0x1F,
        0x1E,
        0x1D,
        0x1A,
        0x1C,
        0x1C,
        0x20,
        0x24,
        0x2E,
        0x27,
        0x20,
        0x22,
        0x2C,
        0x23,
        0x1C,
        0x1C,
        0x28,
        0x37,
        0x29,
        0x2C,
        0x30,
        0x31,
        0x34,
        0x34,
        0x34,
        0x1F,
        0x27,
        0x39,
        0x3D,
        0x38,
        0x32,
        0x3C,
        0x2E,
        0x33,
        0x34,
        0x32,
        0xFF,
        0xC0,
        0x00,
        0x11,
        0x08,
        0x00,
        0x01,
        0x00,
        0x01,
        0x01,
        0x01,
        0x11,
        0x00,
        0x02,
        0x11,
        0x01,
        0x03,
        0x11,
        0x01,
        0xFF,
        0xC4,
        0x00,
        0x14,
        0x00,
        0x01,
        0x00,
        0x00,
        0x00,
        0x00,
        0x00,
        0x00,
        0x00,
        0x00,
        0x00,
        0x00,
        0x00,
        0x00,
        0x00,
        0x00,
        0x00,
        0x08,
        0xFF,
        0xC4,
        0x00,
        0x14,
        0x10,
        0x01,
        0x00,
        0x00,
        0x00,
        0x00,
        0x00,
        0x00,
        0x00,
        0x00,
        0x00,
        0x00,
        0x00,
        0x00,
        0x00,
        0x00,
        0x00,
        0x00,
        0xFF,
        0xDA,
        0x00,
        0x0C,
        0x03,
        0x01,
        0x00,
        0x02,
        0x11,
        0x03,
        0x11,
        0x00,
        0x3F,
        0x00,
        0xB2,
        0xC0,
        0x07,
        0xFF,
        0xD9,
      ]);

      final fileName = 'test_${DateTime.now().millisecondsSinceEpoch}.jpg';

      _updateStatus('Uploading test image to Cloudinary...');
      final uploadedUrl = await _cloudinaryService.uploadImage(
        testImageBytes,
        fileName,
      );

      if (uploadedUrl != null && uploadedUrl.isNotEmpty) {
        setState(() {
          _uploadedUrl = uploadedUrl;
        });
        _updateStatus('✅ SUCCESS: Cloudinary upload worked!');

        // Test storing in Firestore
        await _testFirestoreConnection(uploadedUrl, fileName);
      } else {
        _updateStatus('❌ FAILED: Cloudinary upload returned null');
      }
    } catch (e) {
      _updateStatus('❌ ERROR: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _testFirestoreConnection(
    String imageUrl,
    String fileName,
  ) async {
    try {
      _updateStatus('Testing Firestore connection...');

      // Create a test product with the uploaded image
      final testProduct = {
        'id': 'test_${DateTime.now().millisecondsSinceEpoch}',
        'name': 'Test Product - ${DateTime.now().toString().substring(0, 19)}',
        'description':
            'This is a test product to verify Cloudinary-Firestore integration',
        'price': 9.99,
        'imageUrl': imageUrl,
        'category': 'test',
        'subcategory': 'test',
        'productStatus': 'Available',
        'cities': ['Test City'],
        'createdAt': FieldValue.serverTimestamp(),
        'isTest': true,
      };

      // Add to Firestore
      await _firestore.collection('products').add(testProduct);

      _updateStatus(
        '✅ SUCCESS: Product saved to Firestore with Cloudinary URL!',
      );

      // Also save image metadata
      await _saveImageMetadata(imageUrl, fileName, testProduct['id'] as String);
    } catch (e) {
      _updateStatus('❌ FIRESTORE ERROR: $e');
    }
  }

  Future<void> _saveImageMetadata(
    String imageUrl,
    String fileName,
    String productId,
  ) async {
    try {
      _updateStatus('Saving image metadata...');

      final imageMetadata = {
        'imageUrl': imageUrl,
        'fileName': fileName,
        'productId': productId,
        'uploadedAt': FieldValue.serverTimestamp(),
        'isActive': true,
        'folder': 'test',
        'type': 'test_upload',
      };

      await _firestore.collection('cloudinary_images').add(imageMetadata);
      _updateStatus('✅ SUCCESS: Image metadata saved!');
    } catch (e) {
      _updateStatus('❌ METADATA ERROR: $e');
    }
  }

  Future<void> _pickAndUploadRealImage() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(source: ImageSource.gallery);

      if (picked == null) {
        _updateStatus('No image selected');
        return;
      }

      final bytes = await picked.readAsBytes();
      setState(() {
        _imageBytes = bytes;
        _imageName = picked.name;
        _isLoading = true;
      });

      _updateStatus('Uploading real image: ${picked.name}');

      final uploadedUrl = await _cloudinaryService.uploadImage(
        bytes,
        picked.name,
      );

      if (uploadedUrl != null) {
        setState(() {
          _uploadedUrl = uploadedUrl;
        });

        // Create real product
        final realProduct = {
          'id': 'real_${DateTime.now().millisecondsSinceEpoch}',
          'name': 'Real Product - ${picked.name}',
          'description': 'Real product uploaded via admin panel',
          'price': 15.99,
          'imageUrl': uploadedUrl,
          'category': 'milk',
          'subcategory': 'fresh',
          'productStatus': 'Available',
          'cities': ['Los Angeles', 'Houston'],
          'createdAt': FieldValue.serverTimestamp(),
        };

        await _firestore.collection('products').add(realProduct);
        await _saveImageMetadata(
          uploadedUrl,
          picked.name,
          realProduct['id'] as String,
        );

        _updateStatus('✅ SUCCESS: Real product uploaded successfully!');
      } else {
        _updateStatus('❌ FAILED: Image upload failed');
      }
    } catch (e) {
      _updateStatus('❌ ERROR: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _clearTestData() async {
    try {
      _updateStatus('Clearing test data...');

      // Delete test products
      final testProducts = await _firestore
          .collection('products')
          .where('isTest', isEqualTo: true)
          .get();

      for (final doc in testProducts.docs) {
        await doc.reference.delete();
      }

      // Delete test image metadata
      final testImages = await _firestore
          .collection('cloudinary_images')
          .where('type', isEqualTo: 'test_upload')
          .get();

      for (final doc in testImages.docs) {
        await doc.reference.delete();
      }

      _updateStatus('✅ Test data cleared');
    } catch (e) {
      _updateStatus('❌ CLEAR ERROR: $e');
    }
  }

  Future<void> _checkExistingProducts() async {
    try {
      _updateStatus('Checking existing products...');

      final products = await _firestore.collection('products').get();
      final productsWithImages = products.docs.where((doc) {
        final data = doc.data();
        return data['imageUrl'] != null &&
            data['imageUrl'].toString().isNotEmpty;
      }).length;

      final totalProducts = products.docs.length;

      _updateStatus(
        'Found $totalProducts products, $productsWithImages have images',
      );

      // List some products
      for (int i = 0; i < products.docs.length && i < 3; i++) {
        final doc = products.docs[i];
        final data = doc.data();
        print(
          'Product ${i + 1}: ${data['name']} - ImageURL: ${data['imageUrl']}',
        );
      }
    } catch (e) {
      _updateStatus('❌ CHECK ERROR: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Simple Cloudinary Test'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Display
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Status:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(_status),
                  if (_uploadedUrl.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    const Text(
                      'Uploaded URL:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    SelectableText(
                      _uploadedUrl,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Image Preview
            if (_imageBytes != null || _uploadedUrl.isNotEmpty) ...[
              const Text(
                'Image Preview:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Container(
                height: 200,
                width: double.infinity,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: _imageBytes != null
                    ? Image.memory(_imageBytes!, fit: BoxFit.contain)
                    : _uploadedUrl.isNotEmpty
                    ? Image.network(_uploadedUrl, fit: BoxFit.contain)
                    : const Center(child: Text('No image')),
              ),
              const SizedBox(height: 20),
            ],

            // Test Buttons
            const Text(
              'Tests:',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 12),

            ElevatedButton(
              onPressed: _isLoading ? null : _testCloudinaryConnection,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
              ),
              child: _isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('1. Test Cloudinary Upload (Auto)'),
            ),

            const SizedBox(height: 8),

            ElevatedButton(
              onPressed: _isLoading ? null : _pickAndUploadRealImage,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text('2. Upload Real Image'),
            ),

            const SizedBox(height: 8),

            ElevatedButton(
              onPressed: _isLoading ? null : _checkExistingProducts,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text('3. Check Existing Products'),
            ),

            const SizedBox(height: 8),

            ElevatedButton(
              onPressed: _isLoading ? null : _clearTestData,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text('4. Clear Test Data'),
            ),

            const SizedBox(height: 8),

            ElevatedButton(
              onPressed: _isLoading ? null : _fixExistingProducts,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.purple,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text('5. Fix Existing Products (Add Images)'),
            ),

            const SizedBox(height: 20),

            // Configuration Info
            const Text(
              'Configuration:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text('Cloud Name: ${_cloudinaryService.cloudName}'),
            Text('Upload Preset: teja_dailymilk'),
            Text('API Key: ${_cloudinaryService.apiKey}'),
          ],
        ),
      ),
    );
  }
}
