import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../../services/cloudinary_firestore_service.dart';
import '../../../utils/image_list_helper.dart';

class CloudinaryTestScreen extends StatefulWidget {
  const CloudinaryTestScreen({super.key});

  @override
  State<CloudinaryTestScreen> createState() => _CloudinaryTestScreenState();
}

class _CloudinaryTestScreenState extends State<CloudinaryTestScreen> {
  final CloudinaryFirestoreService _cloudinaryService = CloudinaryFirestoreService();

  bool _isInitialized = false;
  bool _isLoading = false;
  bool _firestoreConnected = false;
  bool _cloudinaryConnected = false;

  Uint8List? _testImageBytes;
  String? _testImageName;
  String? _uploadedImageUrl;

  final List<String> _logs = [];

  @override
  void initState() {
    super.initState();
    _initializeService();
  }

  void _addLog(String message) {
    setState(() {
      _logs.add('${DateTime.now().toString().substring(11, 19)}: $message');
    });
    print(message);
  }

  Future<void> _initializeService() async {
    setState(() {
      _isLoading = true;
      _logs.clear();
    });

    _addLog('🚀 Starting CloudinaryFirestoreService initialization...');

    try {
      final success = await _cloudinaryService.initialize();

      if (success) {
        _addLog('✅ Service initialized successfully!');

        // Test individual connections
        final connectionStatus = await _cloudinaryService.testConnection();

        setState(() {
          _firestoreConnected = connectionStatus['firestore'] ?? false;
          _cloudinaryConnected = connectionStatus['cloudinary'] ?? false;
          _isInitialized = success;
        });

        if (_firestoreConnected) {
          _addLog('✅ Firestore connection verified');
        } else {
          _addLog('❌ Firestore connection failed');
        }

        if (_cloudinaryConnected) {
          _addLog('✅ Cloudinary connection verified');
        } else {
          _addLog('❌ Cloudinary connection failed');
        }
      } else {
        _addLog('❌ Service initialization failed');
        setState(() {
          _isInitialized = false;
        });
      }
    } catch (e) {
      _addLog('❌ Error during initialization: $e');
      setState(() {
        _isInitialized = false;
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _pickTestImage() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(source: ImageSource.gallery);

      if (picked != null) {
        final bytes = await picked.readAsBytes();
        setState(() {
          _testImageBytes = bytes;
          _testImageName = picked.name;
          _uploadedImageUrl = null; // Reset previous upload
        });
        _addLog('📷 Test image selected: ${picked.name} (${bytes.length} bytes)');
      } else {
        _addLog('⚠️ No image selected');
      }
    } catch (e) {
      _addLog('❌ Error picking image: $e');
    }
  }

  Future<void> _testImageUpload() async {
    if (_testImageBytes == null || _testImageName == null) {
      _addLog('⚠️ Please select an image first');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      _addLog('📤 Starting test image upload...');

      final testProductId = 'test_product_${DateTime.now().millisecondsSinceEpoch}';

      final imageUrl = await _cloudinaryService.uploadProductImage(
        _testImageBytes!,
        _testImageName!,
        testProductId,
      );

      if (imageUrl != null && imageUrl.isNotEmpty) {
        setState(() {
          _uploadedImageUrl = imageUrl;
        });
        _addLog('✅ Image uploaded successfully!');
        _addLog('🔗 Image URL: $imageUrl');

        // Test transformations
        final thumbnailUrl = _cloudinaryService.getThumbnailUrl(imageUrl);
        final mediumUrl = _cloudinaryService.getMediumUrl(imageUrl);

        _addLog('🖼️ Thumbnail URL: $thumbnailUrl');
        _addLog('🖼️ Medium URL: $mediumUrl');

      } else {
        _addLog('❌ Image upload failed - no URL returned');
      }
    } catch (e) {
      _addLog('❌ Error during image upload: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _debugPrintAllImages() async {
    _addLog('🔍 Fetching all images from Firestore...');
    try {
      await ImageListHelper.debugPrintAllImages();
      _addLog('✅ All images printed to console - check your IDE/terminal');
    } catch (e) {
      _addLog('❌ Error printing images: $e');
    }
  }

  Widget _buildConnectionStatus() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Connection Status',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  _firestoreConnected ? Icons.check_circle : Icons.error,
                  color: _firestoreConnected ? Colors.green : Colors.red,
                ),
                const SizedBox(width: 8),
                Text(
                  'Firestore: ${_firestoreConnected ? "Connected" : "Failed"}',
                  style: TextStyle(
                    color: _firestoreConnected ? Colors.green : Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  _cloudinaryConnected ? Icons.check_circle : Icons.error,
                  color: _cloudinaryConnected ? Colors.green : Colors.red,
                ),
                const SizedBox(width: 8),
                Text(
                  'Cloudinary: ${_cloudinaryConnected ? "Connected" : "Failed"}',
                  style: TextStyle(
                    color: _cloudinaryConnected ? Colors.green : Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  _isInitialized ? Icons.verified : Icons.warning,
                  color: _isInitialized ? Colors.green : Colors.orange,
                ),
                const SizedBox(width: 8),
                Text(
                  'Service: ${_isInitialized ? "Ready" : "Not Ready"}',
                  style: TextStyle(
                    color: _isInitialized ? Colors.green : Colors.orange,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTestControls() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Test Image Upload',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),

            ElevatedButton.icon(
              onPressed: _isLoading ? null : _pickTestImage,
              icon: const Icon(Icons.image),
              label: const Text('Select Test Image'),
            ),

            if (_testImageName != null) ...[
              const SizedBox(height: 8),
              Text('Selected: $_testImageName'),
            ],

            if (_testImageBytes != null) ...[
              const SizedBox(height: 12),
              Container(
                height: 100,
                width: 100,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.memory(
                    _testImageBytes!,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: _isLoading || !_isInitialized ? null : _testImageUpload,
                icon: _isLoading
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.cloud_upload),
                label: Text(_isLoading ? 'Uploading...' : 'Test Upload to Cloudinary'),
              ),
            ],

            if (_uploadedImageUrl != null) ...[
              const SizedBox(height: 16),
              Text(
                'Uploaded Image:',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Container(
                height: 150,
                width: 150,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    _uploadedImageUrl!,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return const Center(child: CircularProgressIndicator());
                    },
                    errorBuilder: (context, error, stackTrace) {
                      return const Center(
                        child: Icon(Icons.error, color: Colors.red),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SelectableText(
                _uploadedImageUrl!,
                style: const TextStyle(fontSize: 12),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildLogViewer() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Connection Logs',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Container(
              height: 200,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey[100],
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(8),
              ),
              child: ListView.builder(
                padding: const EdgeInsets.all(8),
                itemCount: _logs.length,
                itemBuilder: (context, index) {
                  final log = _logs[index];
                  Color textColor = Colors.black;

                  if (log.contains('❌')) {
                    textColor = Colors.red;
                  } else if (log.contains('✅')) {
                    textColor = Colors.green;
                  } else if (log.contains('⚠️')) {
                    textColor = Colors.orange;
                  }

                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Text(
                      log,
                      style: TextStyle(
                        fontSize: 12,
                        fontFamily: 'monospace',
                        color: textColor,
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: () {
                    setState(() {
                      _logs.clear();
                    });
                  },
                  icon: const Icon(Icons.clear),
                  label: const Text('Clear Logs'),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: _debugPrintAllImages,
                  icon: const Icon(Icons.bug_report),
                  label: const Text('Debug: Print All Images'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cloudinary-Firestore Test'),
        actions: [
          IconButton(
            onPressed: _isLoading ? null : _initializeService,
            icon: const Icon(Icons.refresh),
            tooltip: 'Reinitialize Connection',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Text(
              'Cloudinary & Firestore Integration Test',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Use this screen to test the connection between Cloudinary and Firestore.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 20),

            // Connection Status
            _buildConnectionStatus(),
            const SizedBox(height: 16),

            // Test Controls
            _buildTestControls(),
            const SizedBox(height: 16),

            // Log Viewer
            _buildLogViewer(),

            const SizedBox(height: 20),

            // Configuration Info
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Configuration',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    Text('Cloud Name: dijo2oheu'),
                    Text('Upload Preset: teja_dailymilk'),
                    Text('API Key: 762252672757543'),
                    Text('Product Folder: dailymilk/products'),
                    const SizedBox(height: 8),
                    Text(
                      'Note: All uploads will be stored in Cloudinary and metadata will be saved in Firestore.',
                      style: Theme.of(context).textTheme.bodySmall,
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
