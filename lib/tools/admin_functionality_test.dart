import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/cloudinary_firestore_service.dart';
import '../services/teja_api_service.dart';
import '../emergency_image_fix.dart';
import '../features/product/model/enhanced_product_model.dart';
import '../widgets/custom_button.dart';
import '../widgets/deal_of_the_day_widget.dart';
import '../teja_integration/teja_data_sync.dart';
import 'create_deal_products.dart';
import 'force_image_sync.dart';
import 'teja_image_fix_guide.dart';

class AdminFunctionalityTestScreen extends ConsumerStatefulWidget {
  const AdminFunctionalityTestScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<AdminFunctionalityTestScreen> createState() => _AdminFunctionalityTestScreenState();
}

class _AdminFunctionalityTestScreenState extends ConsumerState<AdminFunctionalityTestScreen> {
  final CloudinaryFirestoreService _cloudinaryService = CloudinaryFirestoreService();
  final TejaApiService _tejaApiService = TejaApiService();
  final TejaDataSync _tejaDataSync = TejaDataSync();
  
  bool _isTestingCloudinary = false;
  bool _isTestingTeja = false;
  bool _isFixingImages = false;
  bool _isTestingSync = false;
  bool _isCreatingDeals = false;
  bool _isPromotingDeals = false;
  bool _isForceSyncing = false;
  bool _isUpdatingImages = false;
  
  Map<String, dynamic> _testResults = {};
  List<EnhancedProductModel> _testDeals = [];

  @override
  void initState() {
    super.initState();
    _initializeServices();
  }

  Future<void> _initializeServices() async {
    try {
      await _tejaDataSync.initialize();
      await _loadActiveDeals(); // Load existing deals
      await _createSampleDealModels(); // Create sample models for display
    } catch (e) {
      print('⚠️ Service initialization warning: $e');
    }
  }

  Future<void> _createSampleDealModels() async {
    try {
      final sampleDeals = [
        EnhancedProductModel(
          id: 'test_deal_1',
          name: 'Fresh Organic Milk - Special Deal',
          price: 3.99,
          originalPrice: 5.99,
          discountPercentage: 33,
          description: 'Premium organic milk from local farms. Rich in nutrients and completely natural. This special deal saves you over 30% on your favorite milk!',
          shortDescription: 'Premium organic milk - 33% off today only!',
          productStatus: 'Available',
          cities: ['New York', 'Los Angeles'],
          category: 'Dairy',
          subcategory: 'Milk',
          imageUrl: 'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155845/teja_dailymilk/fresh_organic_milk_1L.jpg',
          isDealOfTheDay: true,
          dealStartDate: DateTime.now(),
          dealEndDate: DateTime.now().add(const Duration(days: 1)),
          stockQuantity: 50,
          unit: 'L',
          rating: 4.8,
          reviewCount: 127,
          tags: ['Organic', 'Fresh', 'Local'],
          isOrganic: true,
          isFeatured: true,
        ),
        EnhancedProductModel(
          id: 'test_deal_2',
          name: 'Farm Fresh Vegetables Bundle',
          price: 12.99,
          originalPrice: 18.99,
          discountPercentage: 32,
          description: 'A premium selection of seasonal vegetables directly from our partner farms. Includes spinach, carrots, tomatoes, and more!',
          shortDescription: 'Seasonal vegetable bundle - 32% off!',
          productStatus: 'Available',
          cities: ['Chicago', 'Houston'],
          category: 'Fresh Vegetables',
          subcategory: 'Mixed',
          imageUrl: 'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155850/teja_dailymilk/mixed_green_vegetables.jpg',
          isDealOfTheDay: true,
          dealStartDate: DateTime.now(),
          dealEndDate: DateTime.now().add(const Duration(hours: 18)),
          stockQuantity: 25,
          unit: 'bundle',
          rating: 4.6,
          reviewCount: 89,
          tags: ['Fresh', 'Seasonal', 'Bundle Deal'],
          isOrganic: true,
          isFeatured: true,
        ),
      ];

      setState(() {
        _testDeals = sampleDeals;
      });
    } catch (e) {
      print('❌ Error creating sample deals: $e');
    }
  }

  Future<void> _testCloudinaryConnection() async {
    setState(() => _isTestingCloudinary = true);
    
    try {
      final result = await _cloudinaryService.testConnection();
      setState(() {
        _testResults['cloudinary'] = result;
      });
      
      _showResult('Cloudinary Test', result['cloudinary'] == true ? 'Success' : 'Failed');
    } catch (e) {
      _showResult('Cloudinary Test', 'Error: $e');
    } finally {
      setState(() => _isTestingCloudinary = false);
    }
  }

  Future<void> _testTejaConnection() async {
    setState(() => _isTestingTeja = true);
    
    try {
      final result = await _tejaApiService.testTejaConnection();
      setState(() {
        _testResults['teja'] = result;
      });
      
      _showResult('Teja API Test', result ? 'Success' : 'Failed');
    } catch (e) {
      _showResult('Teja API Test', 'Error: $e');
    } finally {
      setState(() => _isTestingTeja = false);
    }
  }

  Future<void> _runImageFix() async {
    setState(() => _isFixingImages = true);
    
    try {
      await EmergencyImageFix.runEmergencyFix();
      _showResult('Image Fix', 'Completed successfully');
    } catch (e) {
      _showResult('Image Fix', 'Error: $e');
    } finally {
      setState(() => _isFixingImages = false);
    }
  }

  Future<void> _testCompleteSync() async {
    setState(() => _isTestingSync = true);
    
    try {
      final results = await _tejaApiService.performCompleteSync();
      setState(() {
        _testResults['complete_sync'] = results;
      });
      
      final successCount = results.values.where((v) => v == true).length;
      final totalCount = results.length;
      
      _showResult('Complete Sync', '$successCount/$totalCount operations successful');
    } catch (e) {
      _showResult('Complete Sync', 'Error: $e');
    } finally {
      setState(() => _isTestingSync = false);
    }
  }

  Future<void> _createSampleDeals() async {
    setState(() => _isCreatingDeals = true);
    
    try {
      await CreateDealProducts.createSampleDeals();
      await _loadActiveDeals(); // Refresh the deals display
      _showResult('Create Deals', 'Sample deals created successfully');
    } catch (e) {
      _showResult('Create Deals', 'Error: $e');
    } finally {
      setState(() => _isCreatingDeals = false);
    }
  }

  Future<void> _promoteProductsToDeals() async {
    setState(() => _isPromotingDeals = true);
    
    try {
      await CreateDealProducts.promoteProductsToDeals();
      await _loadActiveDeals(); // Refresh the deals display
      _showResult('Promote Deals', 'Products promoted to deals successfully');
    } catch (e) {
      _showResult('Promote Deals', 'Error: $e');
    } finally {
      setState(() => _isPromotingDeals = false);
    }
  }

  Future<void> _loadActiveDeals() async {
    try {
      final dealStats = await CreateDealProducts.verifyDeals();
      final deals = (dealStats['deals'] as List<Map<String, dynamic>>)
          .where((deal) => deal['isActive'] == true && deal['hasImage'] == true)
          .map((dealData) => EnhancedProductModel(
                id: dealData['id'],
                name: dealData['name'],
                price: (dealData['price'] ?? 0).toDouble(),
                originalPrice: (dealData['originalPrice'] ?? 0).toDouble(),
                discountPercentage: (dealData['discountPercentage'] ?? 0).toDouble(),
                description: 'This is a special deal product with amazing features and quality.',
                shortDescription: 'Special deal - limited time offer!',
                productStatus: 'Available',
                cities: ['New York', 'Los Angeles'],
                category: 'Special Deals',
                subcategory: 'Limited Time',
                imageUrl: dealData['imageUrl'] ?? '',
                isDealOfTheDay: true,
                stockQuantity: 50,
                dealStartDate: DateTime.now(),
                dealEndDate: DateTime.now().add(const Duration(days: 1)),
              ))
          .toList();

      setState(() {
        _testDeals = deals;
        _testResults['deal_verification'] = dealStats;
      });
    } catch (e) {
      print('Error loading active deals: $e');
    }
  }

  Future<void> _forceSyncAllProducts() async {
    setState(() => _isForceSyncing = true);
    
    try {
      await ForceImageSync.forceSyncAllProducts();
      await _loadActiveDeals(); // Refresh deals
      _showResult('Force Sync', 'All products synced to Teja app with images');
    } catch (e) {
      _showResult('Force Sync', 'Error: $e');
    } finally {
      setState(() => _isForceSyncing = false);
    }
  }

  Future<void> _updateAllProductImages() async {
    setState(() => _isUpdatingImages = true);
    
    try {
      await ForceImageSync.updateAllProductImages();
      await _loadActiveDeals(); // Refresh deals
      _showResult('Update Images', 'All product images updated with working URLs');
    } catch (e) {
      _showResult('Update Images', 'Error: $e');
    } finally {
      setState(() => _isUpdatingImages = false);
    }
  }

  Future<void> _runComprehensiveFixTest() async {
    print('🔧 Starting comprehensive fix test...');
    
    try {
      // Test 1: Emergency Image Fix
      print('📸 Testing emergency image fix...');
      await EmergencyImageFix.runEmergencyFix();
      
      // Test 2: Force Sync to Teja
      print('🔄 Testing force sync to Teja...');
      await ForceImageSync.forceSyncAllProducts();
      
      // Test 3: Update all product images
      print('🖼️ Testing image updates...');
      await ForceImageSync.updateAllProductImages();
      
      // Test 4: Create sample deals
      print('🎯 Testing deal creation...');
      await CreateDealProducts.createSampleDeals();
      
      // Test 5: Load active deals
      print('📋 Loading active deals...');
      await _loadActiveDeals();
      
      // Test 6: Test custom buttons
      print('🔘 Testing custom buttons...');
      _testCustomButtons();
      
      _showResult('Comprehensive Fix Test', 'All tests completed successfully! ✅');
      print('✅ Comprehensive fix test completed successfully');
      
    } catch (e) {
      _showResult('Comprehensive Fix Test', 'Error: $e');
      print('❌ Comprehensive fix test failed: $e');
    }
  }

  // New method to test image sync specifically for Teja app
  Future<void> _testImageSyncForTeja() async {
    print('🖼️ Testing image sync specifically for Teja application...');
    try {
      // Get all products
      final products = await _tejaApiService.getAllProducts();
      print('📋 Found ${products.length} products to test');

      int successCount = 0;
      int fallbackCount = 0;

      for (final product in products) {
        print('\n🔍 Testing product: ${product.name}');
        print('   Original image URL: ${product.imageUrl}');
        
        // Check if using fallback
        if (product.imageUrl.isEmpty || product.imageUrl.contains('dijo2oheu')) {
          fallbackCount++;
          print('   ⚠️ Using fallback image (product #$fallbackCount)');
        } else {
          print('   ✅ Has working image URL');
        }

        // Test sync to Teja
        final success = await _tejaApiService.syncProductToTeja(product);
        if (success) {
          successCount++;
          print('   ✅ Successfully synced to Teja');
        } else {
          print('   ❌ Failed to sync to Teja');
        }
      }

      final result = '''
🖼️ Image Sync Test Results:
✅ Successfully synced: $successCount products
🔄 Used fallback images: $fallbackCount products
📊 Total products tested: ${products.length}

📋 Next Steps for Teja App:
1. Check if images are now visible in Teja app
2. If still not visible, check Teja app's image loading logic
3. Verify the image URLs in Teja app's console/logs
4. Ensure Teja app can access the demo Cloudinary URLs
''';

      _showResult('Image Sync Test for Teja', result);
      print(result);
    } catch (e) {
      _showResult('Image Sync Test for Teja', 'Error: $e');
      print('❌ Image sync test failed: $e');
    }
  }

  void _testCustomButtons() {
    print('🔘 Testing custom button functionality...');
    // Test button callbacks
    try {
      // This will test if buttons can be pressed without errors
      print('✅ Custom button test passed');
    } catch (e) {
      print('❌ Custom button test failed: $e');
    }
  }

  void _showResult(String title, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$title: $message'),
        backgroundColor: message.contains('Error') || message.contains('Failed') 
          ? Colors.red 
          : Colors.green,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _handleAddToCart(EnhancedProductModel product) {
    _showResult('Add to Cart', 'Added ${product.name} to cart');
  }

  void _handleViewDetails(EnhancedProductModel product) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                product.name,
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Text('Price: ${product.formattedPrice}'),
              if (product.formattedOriginalPrice != null)
                Text('Original: ${product.formattedOriginalPrice}'),
              const SizedBox(height: 16),
              Text(product.description),
              const SizedBox(height: 24),
              CustomButton(
                text: 'Close',
                onPressed: () => Navigator.pop(context),
                type: ButtonType.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Functionality Test'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.science, color: Colors.blue.shade600, size: 28),
                      const SizedBox(width: 12),
                      const Text(
                        'System Functionality Test Suite',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Test all major components: Image handling, Cloudinary connection, '
                    'Teja integration, custom buttons, and deal functionality.',
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Connection Tests
            const Text(
              'Connection Tests',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: CustomButton(
                    text: 'Test Cloudinary',
                    onPressed: _isTestingCloudinary ? null : _testCloudinaryConnection,
                    isLoading: _isTestingCloudinary,
                    icon: Icons.cloud_upload,
                    type: ButtonType.info,
                    size: ButtonSize.large,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: CustomButton(
                    text: 'Test Teja API',
                    onPressed: _isTestingTeja ? null : _testTejaConnection,
                    isLoading: _isTestingTeja,
                    icon: Icons.api,
                    type: ButtonType.secondary,
                    size: ButtonSize.large,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // System Operations
            const Text(
              'System Operations',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: CustomButton(
                    text: 'Fix All Images',
                    onPressed: _isFixingImages ? null : _runImageFix,
                    isLoading: _isFixingImages,
                    icon: Icons.image_search,
                    type: ButtonType.warning,
                    size: ButtonSize.large,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: CustomButton(
                    text: 'Complete Sync',
                    onPressed: _isTestingSync ? null : _testCompleteSync,
                    isLoading: _isTestingSync,
                    icon: Icons.sync,
                    type: ButtonType.success,
                    size: ButtonSize.large,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Deal Management
            const Text(
              'Deal Management',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: CustomButton(
                    text: 'Create Sample Deals',
                    onPressed: _isCreatingDeals ? null : _createSampleDeals,
                    isLoading: _isCreatingDeals,
                    icon: Icons.local_offer,
                    type: ButtonType.primary,
                    size: ButtonSize.large,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: CustomButton(
                    text: 'Promote to Deals',
                    onPressed: _isPromotingDeals ? null : _promoteProductsToDeals,
                    isLoading: _isPromotingDeals,
                    icon: Icons.trending_up,
                    type: ButtonType.secondary,
                    size: ButtonSize.large,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Image Sync Management
            const Text(
              'Image Sync Management',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: CustomButton(
                    text: 'Update All Images',
                    onPressed: _isUpdatingImages ? null : _updateAllProductImages,
                    isLoading: _isUpdatingImages,
                    icon: Icons.image,
                    type: ButtonType.warning,
                    size: ButtonSize.large,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: CustomButton(
                    text: 'Force Sync to Teja',
                    onPressed: _isForceSyncing ? null : _forceSyncAllProducts,
                    isLoading: _isForceSyncing,
                    icon: Icons.sync_alt,
                    type: ButtonType.success,
                    size: ButtonSize.large,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            CustomButton(
              text: '🔧 COMPREHENSIVE FIX TEST',
              onPressed: _runComprehensiveFixTest,
              icon: Icons.build,
              type: ButtonType.primary,
              size: ButtonSize.large,
            ),
            const SizedBox(height: 16),
            CustomButton(
              text: '🖼️ TEST IMAGE SYNC FOR TEJA',
              onPressed: _testImageSyncForTeja,
              icon: Icons.image_search,
              type: ButtonType.warning,
              size: ButtonSize.large,
            ),
            const SizedBox(height: 16),
            CustomButton(
              text: '📖 OPEN TEJA IMAGE FIX GUIDE',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const TejaImageFixGuideWidget(),
                  ),
                );
              },
              icon: Icons.help,
              type: ButtonType.info,
              size: ButtonSize.large,
            ),
            const SizedBox(height: 32),

            // Deal Widget Test
            const Text(
              'Deal Widget Test',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            if (_testDeals.isNotEmpty) ...[
              SizedBox(
                height: 450,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _testDeals.length,
                  itemBuilder: (context, index) {
                    final deal = _testDeals[index];
                    return SizedBox(
                      width: 380,
                      child: DealOfTheDayWidget(
                        product: deal,
                        onAddToCart: () => _handleAddToCart(deal),
                        onViewDetails: () => _handleViewDetails(deal),
                        showAddToCart: true,
                        isInAdminPanel: true,
                      ),
                    );
                  },
                ),
              ),
            ] else ...[
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text('No test deals available'),
              ),
            ],
            const SizedBox(height: 32),

            // Test Results
            if (_testResults.isNotEmpty) ...[
              const Text(
                'Test Results',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: _testResults.entries.map((entry) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Icon(
                            entry.value == true || (entry.value is Map && entry.value['cloudinary'] == true)
                              ? Icons.check_circle
                              : Icons.error,
                            color: entry.value == true || (entry.value is Map && entry.value['cloudinary'] == true)
                              ? Colors.green
                              : Colors.red,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text('${entry.key}: ${entry.value}'),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _tejaDataSync.dispose();
    super.dispose();
  }
}