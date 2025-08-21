import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../model/coupon_model.dart';
import '../provider/coupon_provider.dart';
import 'add_coupon_screen.dart';

class ListCouponScreen extends ConsumerStatefulWidget {
  const ListCouponScreen({super.key});

  @override
  ConsumerState<ListCouponScreen> createState() => _ListCouponScreenState();
}

class _ListCouponScreenState extends ConsumerState<ListCouponScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _filterType = 'all';
  String _filterStatus = 'all';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final couponsAsync = ref.watch(couponsListProvider);
    final couponStatsAsync = ref.watch(couponStatsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Coupon Management'),
        backgroundColor: Colors.blue,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.invalidate(couponsListProvider);
              ref.invalidate(couponStatsProvider);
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
              builder: (context) => const AddCouponScreen(),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Coupon'),
        tooltip: 'Add New Coupon',
      ),
      body: Column(
        children: [
          // Statistics Cards
          Container(
            padding: const EdgeInsets.all(16),
            child: couponStatsAsync.when(
              loading: () => const LinearProgressIndicator(),
              error: (error, stack) => Text('Error loading stats: $error'),
              data: (stats) => _buildStatsCards(stats),
            ),
          ),

          // Search and Filter Controls
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                // Search Bar
                TextField(
                  controller: _searchController,
                  decoration: const InputDecoration(
                    labelText: 'Search Coupons',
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

                // Filter Row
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
                          DropdownMenuItem(value: 'percentage', child: Text('Percentage')),
                          DropdownMenuItem(value: 'fixed', child: Text('Fixed Amount')),
                          DropdownMenuItem(value: 'free_shipping', child: Text('Free Shipping')),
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
                          labelText: 'Filter by Status',
                          border: OutlineInputBorder(),
                        ),
                        value: _filterStatus,
                        items: const [
                          DropdownMenuItem(value: 'all', child: Text('All Status')),
                          DropdownMenuItem(value: 'active', child: Text('Active')),
                          DropdownMenuItem(value: 'inactive', child: Text('Inactive')),
                          DropdownMenuItem(value: 'expired', child: Text('Expired')),
                          DropdownMenuItem(value: 'scheduled', child: Text('Scheduled')),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _filterStatus = value!;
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

          // Coupons List
          Expanded(
            child: couponsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error, color: Colors.red, size: 48),
                    const SizedBox(height: 16),
                    Text('Error loading coupons: $error'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => ref.invalidate(couponsListProvider),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
              data: (coupons) {
                if (coupons.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.local_offer, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text(
                          'No coupons found',
                          style: TextStyle(fontSize: 18, color: Colors.grey),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Create your first coupon to get started',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  );
                }

                final filteredCoupons = _applyFilters(coupons);

                if (filteredCoupons.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text(
                          'No coupons match your filters',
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
                        DataColumn(label: Text('Code')),
                        DataColumn(label: Text('Title')),
                        DataColumn(label: Text('Type')),
                        DataColumn(label: Text('Value')),
                        DataColumn(label: Text('Min Order')),
                        DataColumn(label: Text('Usage')),
                        DataColumn(label: Text('Status')),
                        DataColumn(label: Text('Valid Until')),
                        DataColumn(label: Text('Active')),
                        DataColumn(label: Text('Actions')),
                      ],
                      rows: List.generate(filteredCoupons.length, (index) {
                        final coupon = filteredCoupons[index];
                        return DataRow(
                          cells: [
                            DataCell(Text('${index + 1}')),
                            DataCell(
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.blue.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  coupon.code,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'monospace',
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
                                      coupon.title,
                                      style: const TextStyle(fontWeight: FontWeight.bold),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    if (coupon.description.isNotEmpty)
                                      Text(
                                        coupon.description,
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
                            DataCell(
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: _getTypeColor(coupon.type),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  _getTypeDisplayName(coupon.type),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            DataCell(
                              Text(
                                coupon.discountText,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
                                ),
                              ),
                            ),
                            DataCell(
                              Text(
                                coupon.minimumOrderAmount != null
                                    ? '₹${coupon.minimumOrderAmount!.toInt()}'
                                    : 'No minimum',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ),
                            DataCell(
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${coupon.usageCount}',
                                    style: const TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                  if (coupon.usageLimit != null)
                                    Text(
                                      'of ${coupon.usageLimit}',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: Colors.grey[600],
                                      ),
                                    )
                                  else
                                    Text(
                                      'unlimited',
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            DataCell(
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: _getStatusColor(coupon.statusText),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  coupon.statusText,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                            DataCell(
                              Text(
                                coupon.endDate.toString().substring(0, 10),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: coupon.endDate.isBefore(DateTime.now())
                                      ? Colors.red
                                      : Colors.grey[600],
                                ),
                              ),
                            ),
                            DataCell(
                              Switch(
                                value: coupon.isActive,
                                onChanged: (value) => _toggleCouponStatus(coupon.id, value),
                                activeColor: Colors.green,
                              ),
                            ),
                            DataCell(
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit, color: Colors.blue),
                                    onPressed: () => _editCoupon(coupon),
                                    tooltip: 'Edit',
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.red),
                                    onPressed: () => _deleteCoupon(coupon),
                                    tooltip: 'Delete',
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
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
        Expanded(child: _buildStatCard('Total', '${stats['total']}', Colors.blue, Icons.local_offer)),
        const SizedBox(width: 16),
        Expanded(child: _buildStatCard('Active', '${stats['active']}', Colors.green, Icons.check_circle)),
        const SizedBox(width: 16),
        Expanded(child: _buildStatCard('Expired', '${stats['expired']}', Colors.red, Icons.cancel)),
        const SizedBox(width: 16),
        Expanded(child: _buildStatCard('Scheduled', '${stats['scheduled']}', Colors.orange, Icons.schedule)),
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
              style: const TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<CouponModel> _applyFilters(List<CouponModel> coupons) {
    return coupons.where((coupon) {
      // Search filter
      if (_searchQuery.isNotEmpty) {
        final searchMatch = coupon.code.toLowerCase().contains(_searchQuery) ||
                           coupon.title.toLowerCase().contains(_searchQuery) ||
                           coupon.description.toLowerCase().contains(_searchQuery);
        if (!searchMatch) return false;
      }

      // Type filter
      if (_filterType != 'all' && coupon.type != _filterType) {
        return false;
      }

      // Status filter
      if (_filterStatus != 'all') {
        final now = DateTime.now();
        switch (_filterStatus) {
          case 'active':
            if (!coupon.isActive || coupon.endDate.isBefore(now) || coupon.startDate.isAfter(now)) {
              return false;
            }
            break;
          case 'inactive':
            if (coupon.isActive) return false;
            break;
          case 'expired':
            if (!coupon.endDate.isBefore(now)) return false;
            break;
          case 'scheduled':
            if (!coupon.startDate.isAfter(now)) return false;
            break;
        }
      }

      return true;
    }).toList();
  }

  Color _getTypeColor(String type) {
    switch (type) {
      case 'percentage':
        return Colors.blue;
      case 'fixed':
        return Colors.green;
      case 'free_shipping':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  String _getTypeDisplayName(String type) {
    switch (type) {
      case 'percentage':
        return 'PERCENT';
      case 'fixed':
        return 'FIXED';
      case 'free_shipping':
        return 'FREE SHIP';
      default:
        return type.toUpperCase();
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'ACTIVE':
        return Colors.green;
      case 'INACTIVE':
        return Colors.grey;
      case 'EXPIRED':
        return Colors.red;
      case 'SCHEDULED':
        return Colors.orange;
      case 'LIMIT REACHED':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  void _editCoupon(CouponModel coupon) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddCouponScreen(couponToEdit: coupon),
      ),
    );
  }

  Future<void> _deleteCoupon(CouponModel coupon) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Coupon'),
        content: Text('Are you sure you want to delete coupon "${coupon.code}"?'),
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
        final deleteCoupon = ref.read(deleteCouponProvider);
        await deleteCoupon(coupon.id);
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Coupon deleted successfully'),
            backgroundColor: Colors.green,
          ),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error deleting coupon: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _toggleCouponStatus(String couponId, bool isActive) async {
    try {
      final toggleStatus = ref.read(toggleCouponStatusProvider);
      await toggleStatus(couponId, isActive);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isActive ? 'Coupon activated' : 'Coupon deactivated'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error updating coupon status: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
