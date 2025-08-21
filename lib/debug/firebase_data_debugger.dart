import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseDataDebugger {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Check all collections and their data
  static Future<void> debugAllCollections() async {
    print('\n🔍 FIREBASE DATA DEBUGGER - CHECKING ALL COLLECTIONS\n');
    
    final collections = [
      'orders',
      'subscription_orders', 
      'products',
      'categories',
      'category', // singular
      'banners',
      'coupons',
      'users',
      'agent_users', // delivery boys
      'cities',
      'deliveries',
      'collections',
      'subcategories',
    ];

    for (final collectionName in collections) {
      await _debugCollection(collectionName);
    }
  }

  /// Debug a specific collection
  static Future<void> _debugCollection(String collectionName) async {
    try {
      print('📁 Checking collection: $collectionName');
      final snapshot = await _firestore.collection(collectionName).limit(5).get();
      
      if (snapshot.docs.isEmpty) {
        print('   ❌ EMPTY or DOES NOT EXIST\n');
        return;
      }

      print('   ✅ Found ${snapshot.docs.length} documents (showing first 5)');
      
      for (int i = 0; i < snapshot.docs.length; i++) {
        final doc = snapshot.docs[i];
        final data = doc.data();
        
        print('   📄 Document ${i + 1} (${doc.id}):');
        
        // Show key fields based on collection type
        if (collectionName.contains('order')) {
          _debugOrderDocument(data);
        } else if (collectionName == 'products') {
          _debugProductDocument(data);
        } else if (collectionName.contains('categor')) {
          _debugCategoryDocument(data);
        } else {
          _debugGenericDocument(data);
        }
      }
      print('');
    } catch (e) {
      print('   ❌ ERROR: $e\n');
    }
  }

  /// Debug order document
  static void _debugOrderDocument(Map<String, dynamic> data) {
    final status = data['status'] ?? 'NO_STATUS';
    final total = data['total'] ?? data['totalAmount'] ?? data['amount'] ?? 0;
    final createdAt = data['createdAt'];
    final userId = data['userId'] ?? data['customerId'] ?? 'NO_USER';
    
    print('      - Status: $status');
    print('      - Total: $total');
    print('      - User: $userId');
    print('      - Created: $createdAt');
    print('      - All fields: ${data.keys.join(', ')}');
  }

  /// Debug product document
  static void _debugProductDocument(Map<String, dynamic> data) {
    final name = data['name'] ?? data['title'] ?? 'NO_NAME';
    final category = data['category'] ?? 'NO_CATEGORY';
    final price = data['price'] ?? 0;
    final status = data['status'] ?? 'NO_STATUS';
    
    print('      - Name: $name');
    print('      - Category: $category');
    print('      - Price: $price');
    print('      - Status: $status');
    print('      - All fields: ${data.keys.join(', ')}');
  }

  /// Debug category document
  static void _debugCategoryDocument(Map<String, dynamic> data) {
    final name = data['name'] ?? data['displayName'] ?? 'NO_NAME';
    final status = data['status'] ?? 'NO_STATUS';
    final imageUrl = data['imageUrl'] ?? 'NO_IMAGE';
    
    print('      - Name: $name');
    print('      - Status: $status');
    print('      - Image: ${imageUrl.length > 50 ? 'HAS_IMAGE' : imageUrl}');
    print('      - All fields: ${data.keys.join(', ')}');
  }

  /// Debug generic document
  static void _debugGenericDocument(Map<String, dynamic> data) {
    final keys = data.keys.toList();
    print('      - Fields (${keys.length}): ${keys.join(', ')}');
    
    // Show first few field values
    int count = 0;
    for (final key in keys.take(3)) {
      final value = data[key];
      print('      - $key: ${value.toString().length > 50 ? '${value.toString().substring(0, 50)}...' : value}');
      count++;
    }
  }

  /// Get detailed orders statistics
  static Future<Map<String, dynamic>> getOrdersDebugInfo() async {
    print('\n📊 DETAILED ORDERS DEBUG INFO\n');
    
    try {
      final ordersSnapshot = await _firestore.collection('orders').get();
      
      if (ordersSnapshot.docs.isEmpty) {
        print('❌ NO ORDERS FOUND in "orders" collection');
        return {'error': 'No orders found'};
      }

      print('✅ Found ${ordersSnapshot.docs.length} orders');
      
      // Count by status
      Map<String, int> statusCounts = {};
      double totalSales = 0.0;
      List<String> allStatuses = [];
      
      for (final doc in ordersSnapshot.docs) {
        final data = doc.data();
        final status = data['status']?.toString().toLowerCase() ?? 'unknown';
        final amount = data['total'] ?? data['totalAmount'] ?? data['amount'] ?? 0.0;
        
        allStatuses.add(status);
        statusCounts[status] = (statusCounts[status] ?? 0) + 1;
        
        if (amount is num) {
          totalSales += amount.toDouble();
        }
      }
      
      print('📈 Status breakdown:');
      statusCounts.forEach((status, count) {
        print('   - $status: $count orders');
      });
      
      print('💰 Total sales: $totalSales');
      print('📋 All unique statuses found: ${allStatuses.toSet().toList()}');
      
      return {
        'total': ordersSnapshot.docs.length,
        'statusCounts': statusCounts,
        'totalSales': totalSales,
        'uniqueStatuses': allStatuses.toSet().toList(),
      };
      
    } catch (e) {
      print('❌ ERROR getting orders: $e');
      return {'error': e.toString()};
    }
  }

  /// Get subscription orders debug info
  static Future<Map<String, dynamic>> getSubscriptionDebugInfo() async {
    print('\n📊 DETAILED SUBSCRIPTION ORDERS DEBUG INFO\n');
    
    try {
      final snapshot = await _firestore.collection('subscription_orders').get();
      
      if (snapshot.docs.isEmpty) {
        print('❌ NO SUBSCRIPTION ORDERS FOUND');
        return {'error': 'No subscription orders found'};
      }

      print('✅ Found ${snapshot.docs.length} subscription orders');
      
      // Count by status
      Map<String, int> statusCounts = {};
      double totalSales = 0.0;
      
      for (final doc in snapshot.docs) {
        final data = doc.data();
        final status = data['status']?.toString().toLowerCase() ?? 'unknown';
        final amount = data['total'] ?? data['totalAmount'] ?? data['amount'] ?? 0.0;
        
        statusCounts[status] = (statusCounts[status] ?? 0) + 1;
        
        if (amount is num) {
          totalSales += amount.toDouble();
        }
      }
      
      print('📈 Status breakdown:');
      statusCounts.forEach((status, count) {
        print('   - $status: $count orders');
      });
      
      print('💰 Total sales: $totalSales');
      
      return {
        'total': snapshot.docs.length,
        'statusCounts': statusCounts,
        'totalSales': totalSales,
      };
      
    } catch (e) {
      print('❌ ERROR getting subscription orders: $e');
      return {'error': e.toString()};
    }
  }
} 