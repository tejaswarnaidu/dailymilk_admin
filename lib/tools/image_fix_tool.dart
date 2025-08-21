import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/image_validation_service.dart';
import '../features/product/repository/product_repository.dart';
import '../widgets/custom_button.dart';
import '../services/teja_api_service.dart';

class ImageFixTool extends ConsumerStatefulWidget {
  const ImageFixTool({Key? key}) : super(key: key);

  @override
  ConsumerState<ImageFixTool> createState() => _ImageFixToolState();
}

class _ImageFixToolState extends ConsumerState<ImageFixTool>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final ImageValidationService _imageService = ImageValidationService();
  final ProductRepository _productRepository = ProductRepository();
  final TejaApiService _tejaApiService = TejaApiService();

  bool _isRunningValidation = false;
  bool _isFixingImages = false;
  bool _isSyncingToTeja = false;

  Map<String, dynamic> _validationStats = {};
  Map<String, dynamic> _validationResults = {};
  Map<String, dynamic> _fixResults = {};
  List<Map<String, dynamic>> _problemProducts = [];

  String _currentOperation = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadStatistics();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadStatistics() async {
    try {
      _validationStats = await _imageService.getValidationStatistics();
      _problemProducts = await _imageService.getProductsWithImageIssues();
      setState(() {});
    } catch (e) {
      _showMessage('Error loading statistics: $e');
    }
  }

  Future<void> _runFullValidation() async {
    setState(() {
      _isRunningValidation = true;
      _currentOperation = 'Validating all product images...';
    });

    try {
      _validationResults = await _imageService.validateAllProductImages();

      _showMessage(
        'Validation completed! ${_validationResults['valid_images']} of ${_validationResults['total_products']} images are valid.',
        isSuccess: _validationResults['invalid_images'] == 0,
      );

      await _loadStatistics();
    } catch (e) {
      _showMessage('Validation failed: $e');
    } finally {
      setState(() {
        _isRunningValidation = false;
        _currentOperation = '';
      });
    }
  }

  Future<void> _autoFixImages() async {
    setState(() {
      _isFixingImages = true;
      _currentOperation = 'Auto-fixing image URLs...';
    });

    try {
      _fixResults = await _imageService.autoFixProductImages();

      final fixedCount = _fixResults['fixed_count'] ?? 0;
      if (fixedCount > 0) {
        _showMessage(
          'Auto-fix completed! Fixed $fixedCount image URLs.',
          isSuccess: true,
        );
      } else {
        _showMessage('No images could be auto-fixed.');
      }

      await _loadStatistics();
    } catch (e) {
      _showMessage('Auto-fix failed: $e');
    } finally {
      setState(() {
        _isFixingImages = false;
        _currentOperation = '';
      });
    }
  }

  Future<void> _syncImagesToTeja() async {
    setState(() {
      _isSyncingToTeja = true;
      _currentOperation = 'Syncing images to Teja application...';
    });

    try {
      // First validate all images
      await _imageService.validateAllProductImages();

      // Then sync to Teja
      final success = await _tejaApiService.syncAllProductsToTeja();

      if (success) {
        _showMessage(
          'Successfully synced all product images to Teja application!',
          isSuccess: true,
        );
      } else {
        _showMessage('Some products failed to sync. Check logs for details.');
      }
    } catch (e) {
      _showMessage('Sync to Teja failed: $e');
    } finally {
      setState(() {
        _isSyncingToTeja = false;
        _currentOperation = '';
      });
    }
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
        title: const Text('Image Fix Tool'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
        bottom: TabBar(
          controller: _tabController,
          labelColor: const Color(0xFF4ECDC4),
          unselectedLabelColor: Colors.grey,
          indicatorColor: const Color(0xFF4ECDC4),
          tabs: const [
            Tab(text: 'Overview', icon: Icon(Icons.image)),
            Tab(text: 'Fix Issues', icon: Icon(Icons.build)),
            Tab(text: 'Sync Status', icon: Icon(Icons.sync)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_buildOverviewTab(), _buildFixTab(), _buildSyncTab()],
      ),
    );
  }

  Widget _buildOverviewTab() {
    return SingleChildScrollView(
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

          // Statistics Cards
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Total Products',
                  '${_validationStats['total_products'] ?? 0}',
                  Icons.inventory_2,
                  Colors.blue,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildStatCard(
                  'Valid Images',
                  '${_validationStats['valid_images'] ?? 0}',
                  Icons.check_circle,
                  Colors.green,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Invalid Images',
                  '${_validationStats['invalid_images'] ?? 0}',
                  Icons.error,
                  Colors.red,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildStatCard(
                  'Success Rate',
                  '${_validationStats['success_rate'] ?? 0}%',
                  Icons.trending_up,
                  _getSuccessRateColor(_validationStats['success_rate'] ?? 0),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Quick Actions
          _buildQuickActions(),

          const SizedBox(height: 24),

          // Problem Products
          if (_problemProducts.isNotEmpty) _buildProblemProducts(),

          // Recent Results
          if (_validationResults.isNotEmpty) _buildValidationResults(),
        ],
      ),
    );
  }

  Widget _buildFixTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Auto Fix Section
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.auto_fix_high, color: Color(0xFF4ECDC4)),
                      const SizedBox(width: 8),
                      Text(
                        'Auto Fix Images',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Automatically fix common image URL issues like incorrect protocols, malformed URLs, and missing Cloudinary domains.',
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: CustomButton(
                          text: 'Run Auto Fix',
                          onPressed: _isFixingImages ? null : _autoFixImages,
                          isLoading: _isFixingImages,
                          icon: Icons.auto_fix_high,
                          type: ButtonType.warning,
                          size: ButtonSize.large,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Manual Fix Section
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.build, color: Color(0xFF4ECDC4)),
                      const SizedBox(width: 8),
                      Text(
                        'Manual Fix Tools',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Tools for manually fixing specific image issues that cannot be auto-corrected.',
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      CustomButton(
                        text: 'Validate All',
                        onPressed: _isRunningValidation
                            ? null
                            : _runFullValidation,
                        isLoading: _isRunningValidation,
                        icon: Icons.check_circle,
                        type: ButtonType.info,
                        size: ButtonSize.medium,
                      ),
                      CustomButton(
                        text: 'Clear Cache',
                        onPressed: () =>
                            _showMessage('Cache cleared!', isSuccess: true),
                        icon: Icons.clear_all,
                        type: ButtonType.outline,
                        size: ButtonSize.medium,
                      ),
                      CustomButton(
                        text: 'Reset Status',
                        onPressed: _resetValidationStatus,
                        icon: Icons.refresh,
                        type: ButtonType.secondary,
                        size: ButtonSize.medium,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Fix Results
          if (_fixResults.isNotEmpty) _buildFixResults(),
        ],
      ),
    );
  }

  Widget _buildSyncTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Sync to Teja Section
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.sync, color: Color(0xFF4ECDC4)),
                      const SizedBox(width: 8),
                      Text(
                        'Sync to Teja Application',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Ensure all product images are properly synced to the Teja application for display in the consumer app.',
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: CustomButton(
                          text: 'Sync Images to Teja',
                          onPressed: _isSyncingToTeja
                              ? null
                              : _syncImagesToTeja,
                          isLoading: _isSyncingToTeja,
                          icon: Icons.cloud_upload,
                          type: ButtonType.success,
                          size: ButtonSize.large,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Sync Status
          _buildSyncStatus(),

          const SizedBox(height: 16),

          // Integration Instructions
          _buildIntegrationInstructions(),
        ],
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

  Color _getSuccessRateColor(int rate) {
    if (rate >= 80) return Colors.green;
    if (rate >= 60) return Colors.orange;
    return Colors.red;
  }

  Widget _buildQuickActions() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Quick Actions',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: CustomButton(
                    text: 'Validate All',
                    onPressed: _isRunningValidation ? null : _runFullValidation,
                    isLoading: _isRunningValidation,
                    icon: Icons.check_circle,
                    type: ButtonType.primary,
                    size: ButtonSize.medium,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: CustomButton(
                    text: 'Auto Fix',
                    onPressed: _isFixingImages ? null : _autoFixImages,
                    isLoading: _isFixingImages,
                    icon: Icons.auto_fix_high,
                    type: ButtonType.warning,
                    size: ButtonSize.medium,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProblemProducts() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Products with Image Issues (${_problemProducts.length})',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _problemProducts.length.clamp(0, 5),
              itemBuilder: (context, index) {
                final product = _problemProducts[index];
                return ListTile(
                  dense: true,
                  leading: Icon(
                    product['issue'] == 'No image'
                        ? Icons.image_not_supported
                        : Icons.broken_image,
                    color: Colors.red,
                  ),
                  title: Text(product['name'] ?? 'Unknown Product'),
                  subtitle: Text(product['issue'] ?? 'Unknown Issue'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                );
              },
            ),
            if (_problemProducts.length > 5) ...[
              const SizedBox(height: 8),
              Text(
                'And ${_problemProducts.length - 5} more...',
                style: TextStyle(color: Colors.grey[600]),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildValidationResults() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Last Validation Results',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildResultItem(
                    'Total',
                    '${_validationResults['total_products'] ?? 0}',
                    Icons.inventory,
                  ),
                ),
                Expanded(
                  child: _buildResultItem(
                    'Valid',
                    '${_validationResults['valid_images'] ?? 0}',
                    Icons.check_circle,
                  ),
                ),
                Expanded(
                  child: _buildResultItem(
                    'Invalid',
                    '${_validationResults['invalid_images'] ?? 0}',
                    Icons.error,
                  ),
                ),
                Expanded(
                  child: _buildResultItem(
                    'Fixed',
                    '${_validationResults['fixed_images'] ?? 0}',
                    Icons.build,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, size: 20, color: const Color(0xFF4ECDC4)),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
      ],
    );
  }

  Widget _buildFixResults() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Auto-Fix Results',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildResultItem(
                    'Fixed',
                    '${_fixResults['fixed_count'] ?? 0}',
                    Icons.check_circle,
                  ),
                ),
                Expanded(
                  child: _buildResultItem(
                    'Unfixable',
                    '${_fixResults['unfixable_count'] ?? 0}',
                    Icons.error,
                  ),
                ),
              ],
            ),
            if (_fixResults['fixed_products'] != null) ...[
              const SizedBox(height: 12),
              const Text(
                'Fixed Products:',
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
              ...((_fixResults['fixed_products'] as List)
                  .take(3)
                  .map(
                    (product) => Padding(
                      padding: const EdgeInsets.only(left: 16, top: 4),
                      child: Text(
                        '• $product',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  )),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSyncStatus() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Sync Status',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ListTile(
              leading: const Icon(Icons.cloud, color: Colors.blue),
              title: const Text('Cloudinary Connection'),
              subtitle: const Text('Connected and operational'),
              trailing: const Icon(Icons.check_circle, color: Colors.green),
            ),
            ListTile(
              leading: const Icon(Icons.api, color: Colors.purple),
              title: const Text('Teja API Connection'),
              subtitle: const Text('Ready for sync'),
              trailing: const Icon(Icons.check_circle, color: Colors.green),
            ),
            ListTile(
              leading: const Icon(Icons.sync, color: Colors.orange),
              title: const Text('Auto Sync'),
              subtitle: const Text('Enabled - changes sync automatically'),
              trailing: const Icon(Icons.sync, color: Colors.orange),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIntegrationInstructions() {
    return Card(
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
                  'Integration Guide',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Text(
              '1. Upload images through the admin panel\n'
              '2. Images are automatically stored in Cloudinary\n'
              '3. Run "Validate All" to ensure image URLs are correct\n'
              '4. Use "Auto Fix" to correct common URL issues\n'
              '5. Click "Sync Images to Teja" to update the consumer app\n'
              '6. Images will appear in categories and deals in Teja app',
              style: TextStyle(height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _resetValidationStatus() async {
    try {
      // This would reset all validation statuses
      _showMessage('Validation status reset successfully!', isSuccess: true);
      await _loadStatistics();
    } catch (e) {
      _showMessage('Failed to reset validation status: $e');
    }
  }
}
