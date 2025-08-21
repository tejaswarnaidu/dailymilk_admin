import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/cloudinary_service.dart';
import '../services/teja_api_service.dart';
import '../services/teja_app_product_service.dart';
import '../widgets/custom_button.dart';

class ConnectionTestScreen extends StatefulWidget {
  const ConnectionTestScreen({Key? key}) : super(key: key);

  @override
  State<ConnectionTestScreen> createState() => _ConnectionTestScreenState();
}

class _ConnectionTestScreenState extends State<ConnectionTestScreen> {
  final Map<String, String> _testResults = {};
  bool _isRunningTests = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Connection Tests'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
              'Test All Connections',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2D3748),
                ),
              ),
              const SizedBox(height: 16),
                      Text(
              'Run comprehensive tests to verify all integrations are working properly.',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 32),

            // Test button
            CustomButton(
              text: _isRunningTests ? 'Running Tests...' : 'Run All Tests',
              onPressed: _isRunningTests ? null : _runAllTests,
              isLoading: _isRunningTests,
              icon: Icons.play_arrow,
              type: ButtonType.primary,
              size: ButtonSize.large,
            ),

            const SizedBox(height: 32),

            // Test results
            if (_testResults.isNotEmpty) ...[
              const Text(
                'Test Results:',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  itemCount: _testResults.length,
                  itemBuilder: (context, index) {
                    final testName = _testResults.keys.elementAt(index);
                    final result = _testResults[testName]!;
                    final isSuccess = result.startsWith('✅');
                    
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: Icon(
                          isSuccess ? Icons.check_circle : Icons.error,
                          color: isSuccess ? Colors.green : Colors.red,
                        ),
                        title: Text(testName),
                        subtitle: Text(result),
                        trailing: isSuccess
                            ? const Icon(Icons.thumb_up, color: Colors.green)
                            : const Icon(Icons.thumb_down, color: Colors.red),
                      ),
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _runAllTests() async {
    setState(() {
      _isRunningTests = true;
      _testResults.clear();
    });

    await _testFirestoreConnection();
    await _testCloudinaryConnection();
    await _testTejaAppProductService();
    await _testTejaApiService();
    await _testImageUrls();

    setState(() {
      _isRunningTests = false;
    });

    // Show completion message
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('✅ All connection tests completed!'),
        backgroundColor: Colors.green,
      ),
    );
  }

  Future<void> _testFirestoreConnection() async {
    try {
      setState(() {
        _testResults['Firestore Connection'] = '🔄 Testing...';
      });

      final snapshot = await FirebaseFirestore.instance
          .collection('products')
          .limit(1)
          .get();

      setState(() {
        _testResults['Firestore Connection'] = 
            '✅ Connected successfully. Found ${snapshot.docs.length} test documents.';
      });
    } catch (e) {
      setState(() {
        _testResults['Firestore Connection'] = '❌ Failed: $e';
      });
    }
  }

  Future<void> _testCloudinaryConnection() async {
    try {
      setState(() {
        _testResults['Cloudinary Connection'] = '🔄 Testing...';
      });

      final cloudinaryService = CloudinaryService();
      
      // Test configuration
      final hasConfig = cloudinaryService.cloudName.isNotEmpty &&
          cloudinaryService.uploadPreset.isNotEmpty;

      if (hasConfig) {
        setState(() {
          _testResults['Cloudinary Connection'] = 
              '✅ Configuration valid. Cloud: ${cloudinaryService.cloudName}, Preset: ${cloudinaryService.uploadPreset}';
        });
      } else {
        setState(() {
          _testResults['Cloudinary Connection'] = '❌ Missing configuration';
        });
      }
    } catch (e) {
      setState(() {
        _testResults['Cloudinary Connection'] = '❌ Failed: $e';
      });
    }
  }

  Future<void> _testTejaAppProductService() async {
    try {
      setState(() {
        _testResults['Teja App Product Service'] = '🔄 Testing...';
      });

      final tejaService = TejaAppProductService();
      final homeData = await tejaService.getHomeScreenData();

      if (homeData['success'] == true) {
        final productCount = homeData['meta']['total_products'] ?? 0;
        final categoryCount = homeData['meta']['total_categories'] ?? 0;
        
        setState(() {
          _testResults['Teja App Product Service'] = 
              '✅ Service working. Products: $productCount, Categories: $categoryCount';
        });
      } else {
        setState(() {
          _testResults['Teja App Product Service'] = 
              '❌ Service failed: ${homeData['error'] ?? 'Unknown error'}';
        });
      }
    } catch (e) {
      setState(() {
        _testResults['Teja App Product Service'] = '❌ Failed: $e';
      });
    }
  }

  Future<void> _testTejaApiService() async {
    try {
      setState(() {
        _testResults['Teja API Service'] = '🔄 Testing...';
      });

      final tejaApiService = TejaApiService();
      
      // Test configuration (this service uses placeholder endpoints)
      setState(() {
        _testResults['Teja API Service'] = 
            '⚠️ Service configured but using placeholder endpoints. Update endpoints in production.';
      });
    } catch (e) {
      setState(() {
        _testResults['Teja API Service'] = '❌ Failed: $e';
      });
    }
  }

  Future<void> _testImageUrls() async {
    try {
      setState(() {
        _testResults['Product Images'] = '🔄 Testing...';
      });

      final snapshot = await FirebaseFirestore.instance
          .collection('products')
          .limit(5)
          .get();

      int withImages = 0;
      int withoutImages = 0;

      for (final doc in snapshot.docs) {
        final data = doc.data();
        final imageUrl = data['imageUrl'] ?? '';
        
        if (imageUrl.isNotEmpty && imageUrl.startsWith('http')) {
          withImages++;
        } else {
          withoutImages++;
        }
      }

      setState(() {
        _testResults['Product Images'] = 
            '✅ Sample check: $withImages products with images, $withoutImages without images';
      });
    } catch (e) {
      setState(() {
        _testResults['Product Images'] = '❌ Failed: $e';
      });
    }
  }
}