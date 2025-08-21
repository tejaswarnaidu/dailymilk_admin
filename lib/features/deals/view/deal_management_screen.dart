import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../product/model/enhanced_product_model.dart';
import '../../../widgets/custom_button.dart';
import '../../../widgets/deal_of_the_day_widget.dart';
import '../../../services/teja_api_service.dart';

class DealManagementScreen extends ConsumerStatefulWidget {
  const DealManagementScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<DealManagementScreen> createState() =>
      _DealManagementScreenState();
}

class _DealManagementScreenState extends ConsumerState<DealManagementScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final TejaApiService _tejaApiService = TejaApiService();

  bool _isLoading = false;
  bool _isSyncing = false;
  List<EnhancedProductModel> _allProducts = [];
  List<EnhancedProductModel> _dealProducts = [];
  List<EnhancedProductModel> _availableProducts = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    try {
      // Load all products
      final snapshot = await _firestore.collection('products').get();
      _allProducts = snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return EnhancedProductModel.fromMap(data);
      }).toList();

      // Separate deal products and available products
      _dealProducts = _allProducts.where((p) => p.isDealOfTheDay).toList();
      _availableProducts = _allProducts
          .where((p) => !p.isDealOfTheDay && p.isAvailable)
          .toList();

      print(
        '📊 Loaded ${_allProducts.length} products (${_dealProducts.length} deals, ${_availableProducts.length} available)',
      );
    } catch (e) {
      print('❌ Error loading products: $e');
      _showMessage('Failed to load products: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _addToDeal(EnhancedProductModel product) async {
    try {
      final updatedProduct = product.copyWith(
        isDealOfTheDay: true,
        dealStartDate: DateTime.now(),
        dealEndDate: DateTime.now().add(const Duration(days: 1)),
        updatedAt: DateTime.now(),
      );

      await _firestore
          .collection('products')
          .doc(product.id)
          .update(updatedProduct.toMap());

      _showMessage('${product.name} added to deals!', isSuccess: true);
      _loadData();
    } catch (e) {
      _showMessage('Failed to add to deals: $e');
    }
  }

  Future<void> _removeFromDeal(EnhancedProductModel product) async {
    try {
      final updatedProduct = product.copyWith(
        isDealOfTheDay: false,
        dealStartDate: null,
        dealEndDate: null,
        updatedAt: DateTime.now(),
      );

      await _firestore
          .collection('products')
          .doc(product.id)
          .update(updatedProduct.toMap());

      _showMessage('${product.name} removed from deals!', isSuccess: true);
      _loadData();
    } catch (e) {
      _showMessage('Failed to remove from deals: $e');
    }
  }

  Future<void> _updateDealTiming(
    EnhancedProductModel product,
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      final updatedProduct = product.copyWith(
        dealStartDate: startDate,
        dealEndDate: endDate,
        updatedAt: DateTime.now(),
      );

      await _firestore
          .collection('products')
          .doc(product.id)
          .update(updatedProduct.toMap());

      _showMessage('Deal timing updated!', isSuccess: true);
      _loadData();
    } catch (e) {
      _showMessage('Failed to update timing: $e');
    }
  }

  Future<void> _syncDealsToTeja() async {
    setState(() => _isSyncing = true);

    try {
      final success = await _tejaApiService.syncDealsToTeja();

      if (success) {
        _showMessage('Deals synced to Teja app successfully!', isSuccess: true);
      } else {
        _showMessage('Failed to sync deals to Teja app');
      }
    } catch (e) {
      _showMessage('Sync error: $e');
    } finally {
      setState(() => _isSyncing = false);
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
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Deal Management'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
        actions: [
          CustomButton(
            text: 'Sync to Teja',
            onPressed: _isSyncing ? null : _syncDealsToTeja,
            isLoading: _isSyncing,
            icon: Icons.sync,
            type: ButtonType.info,
            size: ButtonSize.medium,
          ),
          const SizedBox(width: 16),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: const Color(0xFF4ECDC4),
          unselectedLabelColor: Colors.grey,
          indicatorColor: const Color(0xFF4ECDC4),
          tabs: const [
            Tab(text: 'Active Deals'),
            Tab(text: 'Available Products'),
            Tab(text: 'Deal Analytics'),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildActiveDealsTab(),
                _buildAvailableProductsTab(),
                _buildAnalyticsTab(),
              ],
            ),
    );
  }

  Widget _buildActiveDealsTab() {
    if (_dealProducts.isEmpty) {
      return _buildEmptyState(
        icon: Icons.local_fire_department_outlined,
        title: 'No Active Deals',
        subtitle: 'Add products to deals from the Available Products tab',
      );
    }

    return Column(
      children: [
        // Header with count
        Container(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(Icons.local_fire_department, color: Colors.orange[700]),
              const SizedBox(width: 8),
              Text(
                'Active Deals (${_dealProducts.length})',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              CustomButton(
                text: 'Refresh',
                onPressed: _loadData,
                icon: Icons.refresh,
                type: ButtonType.outline,
                size: ButtonSize.small,
              ),
            ],
          ),
        ),

        // Deals List
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _dealProducts.length,
            itemBuilder: (context, index) {
              final product = _dealProducts[index];
              return _buildDealCard(product);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAvailableProductsTab() {
    if (_availableProducts.isEmpty) {
      return _buildEmptyState(
        icon: Icons.inventory_2_outlined,
        title: 'No Available Products',
        subtitle: 'All products are either in deals or out of stock',
      );
    }

    return Column(
      children: [
        // Header
        Container(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(Icons.inventory_2, color: Colors.blue[700]),
              const SizedBox(width: 8),
              Text(
                'Available Products (${_availableProducts.length})',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              CustomButton(
                text: 'Refresh',
                onPressed: _loadData,
                icon: Icons.refresh,
                type: ButtonType.outline,
                size: ButtonSize.small,
              ),
            ],
          ),
        ),

        // Products Grid
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 0.8,
            ),
            itemCount: _availableProducts.length,
            itemBuilder: (context, index) {
              final product = _availableProducts[index];
              return _buildProductCard(product);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAnalyticsTab() {
    final totalProducts = _allProducts.length;
    final activeDeals = _dealProducts.length;
    final availableProducts = _availableProducts.length;
    final outOfStock = _allProducts.where((p) => !p.isAvailable).length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Stats Cards
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Total Products',
                  totalProducts.toString(),
                  Icons.inventory_2,
                  Colors.blue,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildStatCard(
                  'Active Deals',
                  activeDeals.toString(),
                  Icons.local_fire_department,
                  Colors.orange,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  'Available',
                  availableProducts.toString(),
                  Icons.check_circle,
                  Colors.green,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildStatCard(
                  'Out of Stock',
                  outOfStock.toString(),
                  Icons.remove_circle,
                  Colors.red,
                ),
              ),
            ],
          ),

          const SizedBox(height: 32),

          // Deal Performance
          Text(
            'Deal Performance',
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),

          // Active deals with performance metrics
          ..._dealProducts.map((deal) => _buildDealPerformanceCard(deal)),
        ],
      ),
    );
  }

  Widget _buildDealCard(EnhancedProductModel product) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Product Image
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: Colors.grey[100],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: product.imageUrl.isNotEmpty
                    ? Image.network(product.imageUrl, fit: BoxFit.cover)
                    : const Icon(Icons.image_not_supported),
              ),
            ),
            const SizedBox(width: 16),

            // Product Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    product.formattedPrice,
                    style: const TextStyle(
                      fontSize: 18,
                      color: Color(0xFF4ECDC4),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (product.discountText != null) ...[
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        product.discountText!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Text(
                    'Deal ends: ${product.dealEndDate?.toString().substring(0, 16) ?? 'No end date'}',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),

            // Actions
            Column(
              children: [
                EditButton(
                  onPressed: () => _showEditDealDialog(product),
                  size: 32,
                ),
                const SizedBox(height: 8),
                DeleteButton(
                  onPressed: () => _removeFromDeal(product),
                  size: 32,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductCard(EnhancedProductModel product) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product Image
          Expanded(
            flex: 3,
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(12),
                ),
                color: Colors.grey[100],
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(12),
                ),
                child: product.imageUrl.isNotEmpty
                    ? Image.network(product.imageUrl, fit: BoxFit.cover)
                    : const Icon(Icons.image_not_supported, size: 48),
              ),
            ),
          ),

          // Product Info
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    product.formattedPrice,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Color(0xFF4ECDC4),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  SizedBox(
                    width: double.infinity,
                    child: CustomButton(
                      text: 'Add to Deal',
                      onPressed: () => _addToDeal(product),
                      icon: Icons.local_fire_department,
                      type: ButtonType.warning,
                      size: ButtonSize.small,
                    ),
                  ),
                ],
              ),
            ),
          ),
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
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDealPerformanceCard(EnhancedProductModel deal) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: Colors.grey[100],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: deal.imageUrl.isNotEmpty
                    ? Image.network(deal.imageUrl, fit: BoxFit.cover)
                    : const Icon(Icons.image_not_supported),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    deal.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'Savings: \$${deal.savingsAmount.toStringAsFixed(2)}',
                    style: TextStyle(color: Colors.green[700]),
                  ),
                ],
              ),
            ),
            Text(
              deal.isDealActive ? 'Active' : 'Inactive',
              style: TextStyle(
                color: deal.isDealActive ? Colors.green : Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  void _showEditDealDialog(EnhancedProductModel product) {
    DateTime startDate = product.dealStartDate ?? DateTime.now();
    DateTime endDate =
        product.dealEndDate ?? DateTime.now().add(const Duration(days: 1));

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Edit Deal: ${product.name}'),
        content: StatefulBuilder(
          builder: (context, setState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  title: const Text('Start Date'),
                  subtitle: Text(startDate.toString().substring(0, 16)),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: startDate,
                      firstDate: DateTime.now().subtract(
                        const Duration(days: 1),
                      ),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (date != null) {
                      setState(() => startDate = date);
                    }
                  },
                ),
                ListTile(
                  title: const Text('End Date'),
                  subtitle: Text(endDate.toString().substring(0, 16)),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: endDate,
                      firstDate: startDate,
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (date != null) {
                      setState(() => endDate = date);
                    }
                  },
                ),
              ],
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _updateDealTiming(product, startDate, endDate);
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }
}
