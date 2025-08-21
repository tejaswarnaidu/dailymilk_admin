import 'package:cloud_firestore/cloud_firestore.dart';

class DashboardService {
  static final DashboardService _instance = DashboardService._internal();
  factory DashboardService() => _instance;
  DashboardService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Get real-time dashboard statistics stream
  Stream<Map<String, dynamic>> getDashboardStatsStream() {
    return Stream.periodic(const Duration(seconds: 5), (_) => _fetchDashboardStats())
        .asyncMap((future) => future);
  }

  /// Get real-time orders stream for live updates
  Stream<Map<String, dynamic>> getOrdersStatsStream() {
    return _firestore.collection('orders').snapshots().map((snapshot) {
      print('📊 Orders stream update: ${snapshot.docs.length} documents');
      
      int pending = 0;
      int completed = 0;
      int cancelled = 0;
      double totalSales = 0.0;
      Set<String> uniqueStatuses = {};
      
      for (final doc in snapshot.docs) {
        final data = doc.data();
        final status = data['status']?.toString().toLowerCase() ?? 'unknown';
        final amount = data['total'] ?? data['totalAmount'] ?? data['amount'] ?? 0.0;
        
        uniqueStatuses.add(status);
        
        if (amount is num) {
          totalSales += amount.toDouble();
        }
        
        // More flexible status matching
        if (status.contains('pending') || status.contains('processing') || status.contains('placed')) {
          pending++;
        } else if (status.contains('completed') || status.contains('delivered') || status.contains('success')) {
          completed++;
        } else if (status.contains('cancelled') || status.contains('canceled') || status.contains('rejected')) {
          cancelled++;
        } else {
          // If status doesn't match any category, consider it pending
          pending++;
        }
      }
      
      print('📈 Orders breakdown: pending=$pending, completed=$completed, cancelled=$cancelled');
      print('💰 Total sales: $totalSales');
      print('📋 Unique statuses found: $uniqueStatuses');
      
      return {
        'pending': pending,
        'completed': completed,
        'cancelled': cancelled,
        'total': snapshot.docs.length,
        'totalSales': totalSales,
        'uniqueStatuses': uniqueStatuses.toList(),
        'timestamp': DateTime.now().toIso8601String(),
      };
    });
  }

  /// Get real-time subscription orders stream
  Stream<Map<String, dynamic>> getSubscriptionStatsStream() {
    return _firestore.collection('subscription_orders').snapshots().map((snapshot) {
      print('📊 Subscription orders stream update: ${snapshot.docs.length} documents');
      
      int pending = 0;
      int completed = 0;
      double totalSales = 0.0;
      Set<String> uniqueStatuses = {};
      
      for (final doc in snapshot.docs) {
        final data = doc.data();
        final status = data['status']?.toString().toLowerCase() ?? 'unknown';
        final amount = data['total'] ?? data['totalAmount'] ?? data['amount'] ?? 0.0;
        
        uniqueStatuses.add(status);
        
        if (amount is num) {
          totalSales += amount.toDouble();
        }
        
        // More flexible status matching for subscriptions
        if (status.contains('pending') || status.contains('active') || status.contains('processing')) {
          pending++;
        } else if (status.contains('completed') || status.contains('delivered') || status.contains('finished')) {
          completed++;
        } else {
          // Default to pending for unknown statuses
          pending++;
        }
      }
      
      print('📈 Subscription breakdown: pending=$pending, completed=$completed');
      print('💰 Subscription sales: $totalSales');
      print('📋 Subscription statuses found: $uniqueStatuses');
      
      return {
        'pending': pending,
        'completed': completed,
        'total': snapshot.docs.length,
        'totalSales': totalSales,
        'uniqueStatuses': uniqueStatuses.toList(),
        'timestamp': DateTime.now().toIso8601String(),
      };
    });
  }

  /// Get real-time inventory counts stream
  Stream<Map<String, dynamic>> getInventoryStatsStream() {
    // Combine multiple collection streams
    return _firestore.collection('products').snapshots().asyncMap((productsSnapshot) async {
      final categoriesSnapshot = await _firestore.collection('categories').get();
      final bannersSnapshot = await _firestore.collection('banners').get();
      final couponsSnapshot = await _firestore.collection('coupons').get();
      
      return {
        'totalProducts': productsSnapshot.docs.length,
        'totalCategories': categoriesSnapshot.docs.length,
        'totalBanners': bannersSnapshot.docs.length,
        'totalCoupons': couponsSnapshot.docs.length,
        'timestamp': DateTime.now().toIso8601String(),
      };
    });
  }

  /// Fetch all dashboard statistics
  Future<Map<String, dynamic>> _fetchDashboardStats() async {
    try {
      // Fetch all data in parallel for better performance
      final results = await Future.wait([
        _getCitiesCount(),
        _getBannersCount(),
        _getCategoriesCount(),
        _getSubcategoriesCount(),
        _getDeliveryBoysCount(),
        _getCollectionsCount(),
        _getCouponsCount(),
        _getProductsCount(),
        _getDeliveriesCount(),
        _getUsersCount(),
        _getOrdersStats(),
        _getSubscriptionStats(),
        _getSalesStats(),
      ]);

      return {
        'totalCities': results[0],
        'totalBanners': results[1],
        'totalCategories': results[2],
        'totalSubcategories': results[3],
        'totalDeliveryBoys': results[4],
        'totalCollections': results[5],
        'totalCoupons': results[6],
        'totalProducts': results[7],
        'totalDeliveries': results[8],
        'totalUsers': results[9],
        'normalOrders': results[10],
        'subscriptionOrders': results[11],
        'salesStats': results[12],
        'lastUpdated': DateTime.now().toIso8601String(),
      };
    } catch (e) {
      print('❌ Error fetching dashboard stats: $e');
      return _getDefaultStats();
    }
  }

  /// Get cities count
  Future<int> _getCitiesCount() async {
    try {
      final snapshot = await _firestore.collection('cities').get();
      return snapshot.docs.length;
    } catch (e) {
      print('❌ Error fetching cities: $e');
      return 0;
    }
  }

  /// Get banners count
  Future<int> _getBannersCount() async {
    try {
      final snapshot = await _firestore.collection('banners').get();
      return snapshot.docs.length;
    } catch (e) {
      print('❌ Error fetching banners: $e');
      return 0;
    }
  }

  /// Get categories count
  Future<int> _getCategoriesCount() async {
    try {
      final snapshot = await _firestore.collection('categories').get();
      return snapshot.docs.length;
    } catch (e) {
      print('❌ Error fetching categories: $e');
      return 0;
    }
  }

  /// Get subcategories count
  Future<int> _getSubcategoriesCount() async {
    try {
      final snapshot = await _firestore.collection('subcategories').get();
      return snapshot.docs.length;
    } catch (e) {
      print('❌ Error fetching subcategories: $e');
      return 0;
    }
  }

  /// Get delivery boys count
  Future<int> _getDeliveryBoysCount() async {
    try {
      final snapshot = await _firestore.collection('agent_users').get();
      return snapshot.docs.length;
    } catch (e) {
      print('❌ Error fetching delivery boys: $e');
      return 0;
    }
  }

  /// Get collections count
  Future<int> _getCollectionsCount() async {
    try {
      final snapshot = await _firestore.collection('collections').get();
      return snapshot.docs.length;
    } catch (e) {
      print('❌ Error fetching collections: $e');
      return 0;
    }
  }

  /// Get coupons count
  Future<int> _getCouponsCount() async {
    try {
      final snapshot = await _firestore.collection('coupons').get();
      return snapshot.docs.length;
    } catch (e) {
      print('❌ Error fetching coupons: $e');
      return 0;
    }
  }

  /// Get products count
  Future<int> _getProductsCount() async {
    try {
      final snapshot = await _firestore.collection('products').get();
      return snapshot.docs.length;
    } catch (e) {
      print('❌ Error fetching products: $e');
      return 0;
    }
  }

  /// Get deliveries count
  Future<int> _getDeliveriesCount() async {
    try {
      final snapshot = await _firestore.collection('deliveries').get();
      return snapshot.docs.length;
    } catch (e) {
      print('❌ Error fetching deliveries: $e');
      return 0;
    }
  }

  /// Get users count
  Future<int> _getUsersCount() async {
    try {
      final snapshot = await _firestore.collection('users').get();
      return snapshot.docs.length;
    } catch (e) {
      print('❌ Error fetching users: $e');
      return 0;
    }
  }

  /// Get normal orders statistics
  Future<Map<String, int>> _getOrdersStats() async {
    try {
      final snapshot = await _firestore.collection('orders').get();
      
      int pending = 0;
      int completed = 0;
      int cancelled = 0;
      
      for (final doc in snapshot.docs) {
        final data = doc.data();
        final status = data['status']?.toString().toLowerCase() ?? '';
        
        switch (status) {
          case 'pending':
            pending++;
            break;
          case 'completed':
          case 'delivered':
            completed++;
            break;
          case 'cancelled':
          case 'canceled':
            cancelled++;
            break;
        }
      }
      
      return {
        'pending': pending,
        'completed': completed,
        'cancelled': cancelled,
        'total': snapshot.docs.length,
      };
    } catch (e) {
      print('❌ Error fetching orders stats: $e');
      return {'pending': 0, 'completed': 0, 'cancelled': 0, 'total': 0};
    }
  }

  /// Get subscription orders statistics
  Future<Map<String, int>> _getSubscriptionStats() async {
    try {
      final snapshot = await _firestore.collection('subscription_orders').get();
      
      int pending = 0;
      int completed = 0;
      
      for (final doc in snapshot.docs) {
        final data = doc.data();
        final status = data['status']?.toString().toLowerCase() ?? '';
        
        switch (status) {
          case 'pending':
          case 'active':
            pending++;
            break;
          case 'completed':
          case 'delivered':
            completed++;
            break;
        }
      }
      
      return {
        'pending': pending,
        'completed': completed,
        'total': snapshot.docs.length,
      };
    } catch (e) {
      print('❌ Error fetching subscription stats: $e');
      return {'pending': 0, 'completed': 0, 'total': 0};
    }
  }

  /// Get sales statistics
  Future<Map<String, double>> _getSalesStats() async {
    try {
      // Normal orders sales
      final ordersSnapshot = await _firestore.collection('orders').get();
      double normalSales = 0.0;
      
      for (final doc in ordersSnapshot.docs) {
        final data = doc.data();
        final total = data['total'] ?? data['totalAmount'] ?? data['amount'] ?? 0.0;
        normalSales += (total is num) ? total.toDouble() : 0.0;
      }
      
      // Subscription orders sales
      final subscriptionsSnapshot = await _firestore.collection('subscription_orders').get();
      double subscriptionSales = 0.0;
      
      for (final doc in subscriptionsSnapshot.docs) {
        final data = doc.data();
        final total = data['total'] ?? data['totalAmount'] ?? data['amount'] ?? 0.0;
        subscriptionSales += (total is num) ? total.toDouble() : 0.0;
      }
      
      return {
        'normalSales': normalSales,
        'subscriptionSales': subscriptionSales,
        'totalSales': normalSales + subscriptionSales,
      };
    } catch (e) {
      print('❌ Error fetching sales stats: $e');
      return {'normalSales': 0.0, 'subscriptionSales': 0.0, 'totalSales': 0.0};
    }
  }

  /// Get default stats when Firebase is not available
  Map<String, dynamic> _getDefaultStats() {
    return {
      'totalCities': 0,
      'totalBanners': 0,
      'totalCategories': 0,
      'totalSubcategories': 0,
      'totalDeliveryBoys': 0,
      'totalCollections': 0,
      'totalCoupons': 0,
      'totalProducts': 0,
      'totalDeliveries': 0,
      'totalUsers': 0,
      'normalOrders': {'pending': 0, 'completed': 0, 'cancelled': 0, 'total': 0},
      'subscriptionOrders': {'pending': 0, 'completed': 0, 'total': 0},
      'salesStats': {'normalSales': 0.0, 'subscriptionSales': 0.0, 'totalSales': 0.0},
      'lastUpdated': DateTime.now().toIso8601String(),
      'error': 'Failed to fetch data from Firebase',
    };
  }

  /// Test Firebase connection
  Future<bool> testConnection() async {
    try {
      await _firestore.collection('products').limit(1).get();
      return true;
    } catch (e) {
      print('❌ Firebase connection test failed: $e');
      return false;
    }
  }
} 