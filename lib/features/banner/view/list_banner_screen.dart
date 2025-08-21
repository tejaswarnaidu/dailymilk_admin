import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../model/banner_model.dart';
import '../provider/banner_provider.dart';
import 'add_banner_screen.dart';

class ListBannerScreen extends ConsumerStatefulWidget {
  const ListBannerScreen({super.key});

  @override
  ConsumerState<ListBannerScreen> createState() => _ListBannerScreenState();
}

class _ListBannerScreenState extends ConsumerState<ListBannerScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _filterType = 'all';
  String _filterCategory = 'all';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bannersAsync = ref.watch(bannersListProvider);
    final bannerStatsAsync = ref.watch(bannerStatsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Banner Management'),
        backgroundColor: Colors.blue,
        actions: [
          IconButton(
            icon: const Icon(Icons.sync),
            onPressed: _syncToTejaApp,
            tooltip: 'Sync to Teja App',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.invalidate(bannersListProvider);
              ref.invalidate(bannerStatsProvider);
            },
            tooltip: 'Refresh',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddBannerScreen(),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Banner'),
        tooltip: 'Add New Banner',
      ),
      body: Column(
        children: [
          // Statistics cards
          Container(
            padding: const EdgeInsets.all(16),
            child: bannerStatsAsync.when(
              loading: () => const LinearProgressIndicator(),
              error: (error, stack) => Text('Error loading stats: $error'),
              data: (stats) => _buildStatsCards(stats),
            ),
          ),
          
          // Search and filters
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                // Search bar
                TextField(
                  controller: _searchController,
                  decoration: const InputDecoration(
                    labelText: 'Search Banners',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value.toLowerCase();
                    });
                  },
                ),
                const SizedBox(height: 16),
                
                // Filter row
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        decoration: const InputDecoration(
                          labelText: 'Filter by Type',
                          border: OutlineInputBorder(),
                        ),
                        value: _filterType,
                        items: const [
                          DropdownMenuItem(value: 'all', child: Text('All Types')),
                          DropdownMenuItem(value: 'promotional', child: Text('Promotional')),
                          DropdownMenuItem(value: 'category', child: Text('Category')),
                          DropdownMenuItem(value: 'product', child: Text('Product')),
                          DropdownMenuItem(value: 'seasonal', child: Text('Seasonal')),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _filterType = value!;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        decoration: const InputDecoration(
                          labelText: 'Filter by Category',
                          border: OutlineInputBorder(),
                        ),
                        value: _filterCategory,
                        items: const [
                          DropdownMenuItem(value: 'all', child: Text('All Categories')),
                          DropdownMenuItem(value: 'Milk', child: Text('Milk')),
                          DropdownMenuItem(value: 'Dairy Products', child: Text('Dairy Products')),
                          DropdownMenuItem(value: 'Fruits', child: Text('Fruits')),
                          DropdownMenuItem(value: 'Vegetables', child: Text('Vegetables')),
                          DropdownMenuItem(value: 'Beverages', child: Text('Beverages')),
                          DropdownMenuItem(value: 'Snacks', child: Text('Snacks')),
                          DropdownMenuItem(value: 'Organic', child: Text('Organic')),
                          DropdownMenuItem(value: 'Seasonal', child: Text('Seasonal')),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _filterCategory = value!;
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Banners list
          Expanded(
            child: bannersAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error, color: Colors.red, size: 48),
                    const SizedBox(height: 16),
                    Text('Error loading banners: $error'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => ref.invalidate(bannersListProvider),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
              data: (banners) {
                if (banners.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.image_not_supported, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text(
                          'No banners found',
                          style: TextStyle(fontSize: 18, color: Colors.grey),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Create your first banner to get started',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  );
                }

                // Apply filters
                final filteredBanners = _applyFilters(banners);

                if (filteredBanners.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text(
                          'No banners match your filters',
                          style: TextStyle(fontSize: 18, color: Colors.grey),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Try adjusting your search or filters',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  );
                }

                return Padding(
                  padding: const EdgeInsets.all(16),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      columnSpacing: 20,
                      columns: const [
                        DataColumn(label: Text('Sr No')),
                        DataColumn(label: Text('Image')),
                        DataColumn(label: Text('Title')),
                        DataColumn(label: Text('Category')),
                        DataColumn(label: Text('Type')),
                        DataColumn(label: Text('Priority')),
                        DataColumn(label: Text('Status')),
                        DataColumn(label: Text('Active')),
                        DataColumn(label: Text('Schedule')),
                        DataColumn(label: Text('Actions')),
                      ],
                      rows: List.generate(filteredBanners.length, (index) {
                        final banner = filteredBanners[index];
                        return DataRow(cells: [
                          DataCell(Text('${index + 1}')),
                          DataCell(
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                banner.imageUrl,
                                width: 80,
                                height: 50,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(
                                  width: 80,
                                  height: 50,
                                  color: Colors.grey[300],
                                  child: const Icon(Icons.broken_image),
                                ),
                              ),
                            ),
                          ),
                          DataCell(
                            SizedBox(
                              width: 150,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    banner.title,
                                    style: const TextStyle(fontWeight: FontWeight.bold),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  if (banner.description.isNotEmpty)
                                    Text(
                                      banner.description,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey[600],
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                ],
                              ),
                            ),
                          ),
                          DataCell(Text(banner.category)),
                          DataCell(
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: _getTypeColor(banner.type),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                banner.type.toUpperCase(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          DataCell(Text(banner.priority.toString())),
                          DataCell(Text(banner.status.toUpperCase())),
                          DataCell(
                            Switch(
                              value: banner.isActive,
                              onChanged: (value) => _toggleBannerStatus(banner.id, value),
                              activeColor: Colors.green,
                            ),
                          ),
                          DataCell(
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (banner.startDate != null)
                                  Text(
                                    'Start: ${banner.startDate!.toString().substring(0, 10)}',
                                    style: const TextStyle(fontSize: 10),
                                  ),
                                if (banner.endDate != null)
                                  Text(
                                    'End: ${banner.endDate!.toString().substring(0, 10)}',
                                    style: const TextStyle(fontSize: 10),
                                  ),
                                if (banner.startDate == null && banner.endDate == null)
                                  const Text(
                                    'No schedule',
                                    style: TextStyle(fontSize: 10, color: Colors.grey),
                                  ),
                              ],
                            ),
                          ),
                          DataCell(
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit, color: Colors.blue),
                                  onPressed: () => _editBanner(banner),
                                  tooltip: 'Edit',
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  onPressed: () => _deleteBanner(banner),
                                  tooltip: 'Delete',
                                ),
                              ],
                            ),
                          ),
                        ]);
                      }),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCards(Map<String, int> stats) {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Total',
            '${stats['total']}',
            Colors.blue,
            Icons.image,
          ),
        ),
        Expanded(
          child: _buildStatCard(
            'Active',
            '${stats['active']}',
            Colors.green,
            Icons.check_circle,
          ),
        ),
        Expanded(
          child: _buildStatCard(
            'Inactive',
            '${stats['inactive']}',
            Colors.orange,
            Icons.pause_circle,
          ),
        ),
        Expanded(
          child: _buildStatCard(
            'Expired',
            '${stats['expired']}',
            Colors.red,
            Icons.schedule,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, Color color, IconData icon) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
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
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<BannerModel> _applyFilters(List<BannerModel> banners) {
    return banners.where((banner) {
      // Search filter
      if (_searchQuery.isNotEmpty) {
        final matchesSearch = banner.title.toLowerCase().contains(_searchQuery) ||
            banner.description.toLowerCase().contains(_searchQuery) ||
            banner.category.toLowerCase().contains(_searchQuery);
        if (!matchesSearch) return false;
      }

      // Type filter
      if (_filterType != 'all' && banner.type != _filterType) {
        return false;
      }

      // Category filter
      if (_filterCategory != 'all' && banner.category != _filterCategory) {
        return false;
      }

      return true;
    }).toList();
  }

  Color _getTypeColor(String type) {
    switch (type) {
      case 'promotional':
        return Colors.purple;
      case 'category':
        return Colors.blue;
      case 'product':
        return Colors.green;
      case 'seasonal':
        return Colors.orange;
      case 'announcement':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  void _editBanner(BannerModel banner) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddBannerScreen(bannerToEdit: banner),
      ),
    );
  }

  Future<void> _deleteBanner(BannerModel banner) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Delete'),
        content: Text('Are you sure you want to delete "${banner.title}"?\n\nThis will also remove it from the Teja app.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        final deleteBanner = ref.read(deleteBannerProvider);
        await deleteBanner(banner.id);
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Banner deleted successfully'),
            backgroundColor: Colors.green,
          ),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error deleting banner: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _toggleBannerStatus(String bannerId, bool isActive) async {
    try {
      final toggleStatus = ref.read(toggleBannerStatusProvider);
      await toggleStatus(bannerId, isActive);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Banner ${isActive ? 'activated' : 'deactivated'} successfully'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error updating banner status: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _syncToTejaApp() async {
    try {
      final syncAllBanners = ref.read(syncAllBannersToTejaProvider);
      final success = await syncAllBanners();
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success 
              ? 'All banners synced to Teja app successfully!' 
              : 'Failed to sync banners to Teja app'),
          backgroundColor: success ? Colors.green : Colors.red,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error syncing to Teja app: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
