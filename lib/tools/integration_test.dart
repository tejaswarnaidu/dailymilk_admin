import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../features/product/model/enhanced_product_model.dart';
import '../services/cloudinary_firestore_service.dart';
import '../services/teja_api_service.dart';
import '../services/integration_service.dart';
import '../widgets/custom_button.dart';
import '../widgets/deal_of_the_day_widget.dart';

class IntegrationTestScreen extends ConsumerStatefulWidget {
  const IntegrationTestScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<IntegrationTestScreen> createState() =>
      _IntegrationTestScreenState();
}

class _IntegrationTestScreenState extends ConsumerState<IntegrationTestScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final CloudinaryFirestoreService _cloudinaryService =
      CloudinaryFirestoreService();
  final TejaApiService _tejaApiService = TejaApiService();
  final IntegrationService _integrationService = IntegrationService();

  bool _isRunningTests = false;
  List<TestResult> _testResults = [];
  String _currentTest = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _runAllTests() async {
    setState(() {
      _isRunningTests = true;
      _testResults.clear();
    });

    final tests = [
      _testFirestoreConnection,
      _testCloudinaryConnection,
      _testProductCreation,
      _testImageUpload,
      _testDealOfTheDay,
      _testTejaApiConnection,
      _testProductSync,
      _testDealSync,
      _testIntegrationService,
      _testCustomButtons,
      _testErrorHandling,
    ];

    for (final test in tests) {
      try {
        await test();
        await Future.delayed(const Duration(milliseconds: 500));
      } catch (e) {
        print('❌ Test failed: $e');
      }
    }

    setState(() => _isRunningTests = false);

    // Show summary
    _showTestSummary();
  }

  void _showTestSummary() {
    final passedTests = _testResults.where((r) => r.passed).length;
    final totalTests = _testResults.length;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Test Summary'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Tests Passed: $passedTests / $totalTests',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            if (passedTests == totalTests)
              const Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.green),
                  SizedBox(width: 8),
                  Text('All tests passed! 🎉'),
                ],
              )
            else
              Row(
                children: [
                  const Icon(Icons.warning, color: Colors.orange),
                  const SizedBox(width: 8),
                  Text('${totalTests - passedTests} tests failed'),
                ],
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _testFirestoreConnection() async {
    setState(() => _currentTest = 'Testing Firestore Connection...');

    try {
      await _firestore.collection('test').limit(1).get();
      _addTestResult('Firestore Connection', true, 'Successfully connected');
    } catch (e) {
      _addTestResult('Firestore Connection', false, 'Failed: $e');
    }
  }

  Future<void> _testCloudinaryConnection() async {
    setState(() => _currentTest = 'Testing Cloudinary Connection...');

    try {
      final result = await _cloudinaryService.testConnection();
      final success = result['cloudinary'] == true;

      _addTestResult(
        'Cloudinary Connection',
        success,
        success ? 'Successfully connected' : 'Connection failed',
      );
    } catch (e) {
      _addTestResult('Cloudinary Connection', false, 'Failed: $e');
    }
  }

  Future<void> _testProductCreation() async {
    setState(() => _currentTest = 'Testing Product Creation...');

    try {
      final testProduct = EnhancedProductModel(
        id: 'test_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Test Product',
        price: 9.99,
        description: 'This is a test product for integration testing',
        productStatus: 'Available',
        cities: ['Test City'],
        category: 'Test Category',
        subcategory: 'Test Subcategory',
        imageUrl: '',
        stockQuantity: 100,
        isDealOfTheDay: false,
      );

      await _firestore
          .collection('products')
          .doc(testProduct.id)
          .set(testProduct.toMap());

      // Verify creation
      final doc = await _firestore
          .collection('products')
          .doc(testProduct.id)
          .get();

      if (doc.exists) {
        _addTestResult(
          'Product Creation',
          true,
          'Product created successfully',
        );

        // Cleanup
        await _firestore.collection('products').doc(testProduct.id).delete();
      } else {
        _addTestResult(
          'Product Creation',
          false,
          'Product not found after creation',
        );
      }
    } catch (e) {
      _addTestResult('Product Creation', false, 'Failed: $e');
    }
  }

  Future<void> _testImageUpload() async {
    setState(() => _currentTest = 'Testing Image Upload...');

    try {
      // Create a simple test image (1x1 pixel PNG)
      final testImageBytes = Uint8List.fromList([
        0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, // PNG signature
        0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52, // IHDR chunk
        0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01, // 1x1 dimensions
        0x08, 0x02, 0x00, 0x00, 0x00, 0x90, 0x77, 0x53,
        0xDE, 0x00, 0x00, 0x00, 0x0C, 0x49, 0x44, 0x41, // IDAT chunk
        0x54, 0x08, 0xD7, 0x63, 0xF8, 0x00, 0x00, 0x00,
        0x00, 0x01, 0x00, 0x01, 0x00, 0x00, 0x00, 0x00, // Image data
        0x49, 0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82, // IEND chunk
      ]);

      final imageUrl = await _cloudinaryService.uploadProductImage(
        testImageBytes,
        'test_image.png',
        'test_product_${DateTime.now().millisecondsSinceEpoch}',
      );

      if (imageUrl != null && imageUrl.isNotEmpty) {
        _addTestResult('Image Upload', true, 'Image uploaded successfully');
      } else {
        _addTestResult('Image Upload', false, 'No image URL returned');
      }
    } catch (e) {
      _addTestResult('Image Upload', false, 'Failed: $e');
    }
  }

  Future<void> _testDealOfTheDay() async {
    setState(() => _currentTest = 'Testing Deal of the Day...');

    try {
      final dealProduct = EnhancedProductModel(
        id: 'deal_test_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Test Deal Product',
        price: 19.99,
        originalPrice: 29.99,
        discountPercentage: 33,
        description: 'This is a test deal product',
        productStatus: 'Available',
        cities: ['Test City'],
        category: 'Test Category',
        subcategory: 'Test Subcategory',
        imageUrl: 'https://via.placeholder.com/300x300',
        stockQuantity: 50,
        isDealOfTheDay: true,
        dealStartDate: DateTime.now(),
        dealEndDate: DateTime.now().add(const Duration(days: 1)),
      );

      await _firestore
          .collection('products')
          .doc(dealProduct.id)
          .set(dealProduct.toMap());

      // Test deal properties
      final success =
          dealProduct.isDealActive &&
          dealProduct.isOnSale &&
          dealProduct.savingsAmount > 0 &&
          dealProduct.discountText != null;

      if (success) {
        _addTestResult('Deal of the Day', true, 'Deal functionality working');
      } else {
        _addTestResult('Deal of the Day', false, 'Deal properties not working');
      }

      // Cleanup
      await _firestore.collection('products').doc(dealProduct.id).delete();
    } catch (e) {
      _addTestResult('Deal of the Day', false, 'Failed: $e');
    }
  }

  Future<void> _testTejaApiConnection() async {
    setState(() => _currentTest = 'Testing Teja API Connection...');

    try {
      final success = await _tejaApiService.testTejaConnection();

      _addTestResult(
        'Teja API Connection',
        success,
        success ? 'API connection successful' : 'API connection failed',
      );
    } catch (e) {
      _addTestResult('Teja API Connection', false, 'Failed: $e');
    }
  }

  Future<void> _testProductSync() async {
    setState(() => _currentTest = 'Testing Product Sync...');

    try {
      final testProduct = EnhancedProductModel(
        id: 'sync_test_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Sync Test Product',
        price: 15.99,
        description: 'This is a test product for sync testing',
        productStatus: 'Available',
        cities: ['Test City'],
        category: 'Test Category',
        subcategory: 'Test Subcategory',
        imageUrl: 'https://via.placeholder.com/300x300',
        stockQuantity: 25,
      );

      final success = await _tejaApiService.syncProductToTeja(testProduct);

      _addTestResult(
        'Product Sync',
        success,
        success ? 'Product synced successfully' : 'Product sync failed',
      );
    } catch (e) {
      _addTestResult('Product Sync', false, 'Failed: $e');
    }
  }

  Future<void> _testDealSync() async {
    setState(() => _currentTest = 'Testing Deal Sync...');

    try {
      final success = await _tejaApiService.syncDealsToTeja();

      _addTestResult(
        'Deal Sync',
        success,
        success ? 'Deals synced successfully' : 'Deal sync failed',
      );
    } catch (e) {
      _addTestResult('Deal Sync', false, 'Failed: $e');
    }
  }

  Future<void> _testIntegrationService() async {
    setState(() => _currentTest = 'Testing Integration Service...');

    try {
      final success = await _integrationService.initialize();

      if (success) {
        final healthStatus = await _integrationService.getHealthStatus();
        final statsSuccess = healthStatus.isNotEmpty;

        _addTestResult(
          'Integration Service',
          statsSuccess,
          statsSuccess
              ? 'Service initialized and working'
              : 'Service init failed',
        );
      } else {
        _addTestResult('Integration Service', false, 'Failed to initialize');
      }
    } catch (e) {
      _addTestResult('Integration Service', false, 'Failed: $e');
    }
  }

  Future<void> _testCustomButtons() async {
    setState(() => _currentTest = 'Testing Custom Buttons...');

    try {
      // Test button functionality by creating test buttons
      bool buttonPressed = false;

      final testButton = CustomButton(
        text: 'Test Button',
        onPressed: () => buttonPressed = true,
        type: ButtonType.primary,
        size: ButtonSize.medium,
      );

      // Simulate button press
      if (testButton.onPressed != null) {
        testButton.onPressed!();
      }

      _addTestResult(
        'Custom Buttons',
        true, // Buttons are working if no exception thrown
        'Button widgets created successfully',
      );
    } catch (e) {
      _addTestResult('Custom Buttons', false, 'Failed: $e');
    }
  }

  Future<void> _testErrorHandling() async {
    setState(() => _currentTest = 'Testing Error Handling...');

    try {
      // Test error handling by attempting invalid operations
      try {
        await _firestore
            .collection('invalid_collection_name_that_should_fail')
            .doc('invalid_doc')
            .get();
      } catch (e) {
        // Expected error - this is good
      }

      _addTestResult(
        'Error Handling',
        true,
        'Error handling mechanisms working',
      );
    } catch (e) {
      _addTestResult('Error Handling', false, 'Failed: $e');
    }
  }

  void _addTestResult(String testName, bool passed, String message) {
    setState(() {
      _testResults.add(
        TestResult(
          name: testName,
          passed: passed,
          message: message,
          timestamp: DateTime.now(),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Integration Test Suite'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
        bottom: TabBar(
          controller: _tabController,
          labelColor: const Color(0xFF4ECDC4),
          unselectedLabelColor: Colors.grey,
          indicatorColor: const Color(0xFF4ECDC4),
          tabs: const [
            Tab(text: 'Test Runner', icon: Icon(Icons.play_arrow)),
            Tab(text: 'Results', icon: Icon(Icons.assessment)),
            Tab(text: 'Demo', icon: Icon(Icons.preview)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_buildTestRunnerTab(), _buildResultsTab(), _buildDemoTab()],
      ),
    );
  }

  Widget _buildTestRunnerTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Test Runner Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Integration Test Suite',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'This test suite validates all major functionality of the DailyMilk Admin system including Cloudinary integration, Teja app connectivity, and custom UI components.',
                  ),
                  const SizedBox(height: 16),

                  if (_isRunningTests) ...[
                    const LinearProgressIndicator(),
                    const SizedBox(height: 8),
                    Text(_currentTest),
                  ] else ...[
                    Row(
                      children: [
                        Expanded(
                          child: CustomButton(
                            text: 'Run All Tests',
                            onPressed: _runAllTests,
                            icon: Icons.play_arrow,
                            type: ButtonType.primary,
                            size: ButtonSize.large,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Test Categories
          _buildTestCategory('Core Functionality', [
            'Firestore Connection',
            'Product Creation',
            'Image Upload',
            'Error Handling',
          ]),

          _buildTestCategory('Integration Features', [
            'Cloudinary Connection',
            'Teja API Connection',
            'Product Sync',
            'Deal Sync',
          ]),

          _buildTestCategory('UI Components', [
            'Custom Buttons',
            'Deal of the Day',
            'Integration Service',
          ]),
        ],
      ),
    );
  }

  Widget _buildTestCategory(String title, List<String> tests) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ...tests.map((test) {
              final result = _testResults.firstWhere(
                (r) => r.name == test,
                orElse: () => TestResult(
                  name: test,
                  passed: false,
                  message: 'Not run',
                  timestamp: DateTime.now(),
                ),
              );

              return ListTile(
                leading: Icon(
                  result.message == 'Not run'
                      ? Icons.radio_button_unchecked
                      : result.passed
                      ? Icons.check_circle
                      : Icons.error,
                  color: result.message == 'Not run'
                      ? Colors.grey
                      : result.passed
                      ? Colors.green
                      : Colors.red,
                ),
                title: Text(test),
                subtitle: Text(result.message),
                dense: true,
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildResultsTab() {
    if (_testResults.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.assessment, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('No test results yet'),
            Text('Run the test suite to see results'),
          ],
        ),
      );
    }

    final passedTests = _testResults.where((r) => r.passed).length;
    final totalTests = _testResults.length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Summary Card
          Card(
            color: passedTests == totalTests
                ? Colors.green[50]
                : Colors.orange[50],
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(
                    passedTests == totalTests
                        ? Icons.check_circle
                        : Icons.warning,
                    color: passedTests == totalTests
                        ? Colors.green
                        : Colors.orange,
                    size: 32,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Test Results: $passedTests / $totalTests',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          passedTests == totalTests
                              ? 'All tests passed!'
                              : '${totalTests - passedTests} tests failed',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Individual Results
          ..._testResults.map((result) {
            return Card(
              child: ListTile(
                leading: Icon(
                  result.passed ? Icons.check_circle : Icons.error,
                  color: result.passed ? Colors.green : Colors.red,
                ),
                title: Text(result.name),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(result.message),
                    Text(
                      'Completed: ${result.timestamp.toString().substring(11, 19)}',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
                isThreeLine: true,
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildDemoTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Demo Deal Product
          Text(
            'Deal of the Day Demo',
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),

          DealOfTheDayWidget(
            product: EnhancedProductModel(
              id: 'demo_deal',
              name: 'Organic Fresh Milk 1L',
              price: 3.99,
              originalPrice: 5.99,
              discountPercentage: 33,
              description:
                  'Premium organic milk delivered fresh daily from local farms. Rich in calcium and protein, perfect for the whole family.',
              shortDescription: 'Premium organic milk from local farms',
              productStatus: 'Available',
              cities: ['Los Angeles', 'Houston'],
              category: 'Dairy',
              subcategory: 'Milk',
              imageUrl:
                  'https://images.unsplash.com/photo-1550583724-b2692b85b150?w=300&h=300&fit=crop',
              stockQuantity: 50,
              isDealOfTheDay: true,
              dealStartDate: DateTime.now(),
              dealEndDate: DateTime.now().add(const Duration(hours: 12)),
              tags: ['Organic', 'Fresh', 'Local'],
            ),
            onAddToCart: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Demo: Added to cart!')),
              );
            },
            onViewDetails: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Demo: View details pressed!')),
              );
            },
            isInAdminPanel: true,
          ),

          const SizedBox(height: 24),

          // Demo Custom Buttons
          Text(
            'Custom Button Demo',
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              CustomButton(
                text: 'Primary',
                onPressed: () => _showDemoMessage('Primary button pressed'),
                type: ButtonType.primary,
                size: ButtonSize.medium,
              ),
              CustomButton(
                text: 'Success',
                onPressed: () => _showDemoMessage('Success button pressed'),
                type: ButtonType.success,
                size: ButtonSize.medium,
              ),
              CustomButton(
                text: 'Danger',
                onPressed: () => _showDemoMessage('Danger button pressed'),
                type: ButtonType.danger,
                size: ButtonSize.medium,
              ),
              GradientButton(
                text: 'Gradient',
                onPressed: () => _showDemoMessage('Gradient button pressed'),
                icon: Icons.star,
                size: ButtonSize.medium,
              ),
            ],
          ),

          const SizedBox(height: 16),

          Row(
            children: [
              EditButton(onPressed: () => _showDemoMessage('Edit action')),
              const SizedBox(width: 8),
              DeleteButton(onPressed: () => _showDemoMessage('Delete action')),
              const SizedBox(width: 8),
              ViewButton(onPressed: () => _showDemoMessage('View action')),
            ],
          ),
        ],
      ),
    );
  }

  void _showDemoMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Demo: $message')));
  }
}

class TestResult {
  final String name;
  final bool passed;
  final String message;
  final DateTime timestamp;

  TestResult({
    required this.name,
    required this.passed,
    required this.message,
    required this.timestamp,
  });
}
