import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseDataChecker {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Check all collections and print their data structure
  static Future<void> checkAllCollections() async {
    print('\n🔍 FIREBASE DATA CHECKER - Starting comprehensive check...\n');
    
    final collections = [
      'cities',
      'banners', 
      'categories',
      'subcategories',
      'agent_users', // delivery boys
      'collections',
      'coupons',
      'products',
      'deliveries',
      'users',
      'orders',
      'subscription_orders',
    ];

    for (final collectionName in collections) {
      await _checkCollection(collectionName);
    }
    
    print('\n✅ FIREBASE DATA CHECKER - Check completed!\n');
  }

  /// Check a specific collection
  static Future<void> _checkCollection(String collectionName) async {
    try {
      print('📁 Checking collection: $collectionName');
      
      final snapshot = await _firestore.collection(collectionName).limit(5).get();
      
      if (snapshot.docs.isEmpty) {
        print('   ❌ Collection is empty');
      } else {
        print('   ✅ Found ${snapshot.docs.length} documents (showing first 5):');
        
        for (int i = 0; i < snapshot.docs.length; i++) {
          final doc = snapshot.docs[i];
          print('   📄 Document ${i + 1} (ID: ${doc.id}):');
          
          final data = doc.data();
          data.forEach((key, value) {
            print('      $key: ${_formatValue(value)}');
          });
          print('');
        }
      }
      
      // Get total count
      final totalSnapshot = await _firestore.collection(collectionName).get();
      print('   📊 Total documents in $collectionName: ${totalSnapshot.docs.length}');
      
    } catch (e) {
      print('   ❌ Error checking $collectionName: $e');
    }
    
    print('   ─────────────────────────────────────────\n');
  }

  /// Format values for better readability
  static String _formatValue(dynamic value) {
    if (value == null) return 'null';
    if (value is String) return '"$value"';
    if (value is bool) return value.toString();
    if (value is num) return value.toString();
    if (value is Timestamp) return value.toDate().toString();
    if (value is List) return 'Array[${value.length}]';
    if (value is Map) return 'Object{${value.length} keys}';
    return value.toString();
  }

  /// Check specific delivery boy data
  static Future<void> checkDeliveryBoys() async {
    print('\n🚚 DELIVERY BOYS DATA CHECK\n');
    
    try {
      final snapshot = await _firestore.collection('agent_users').get();
      
      if (snapshot.docs.isEmpty) {
        print('❌ No delivery boys found in agent_users collection');
        return;
      }
      
      print('✅ Found ${snapshot.docs.length} delivery boys:');
      
      for (final doc in snapshot.docs) {
        final data = doc.data();
        print('\n📄 Delivery Boy: ${doc.id}');
        print('   Name: ${data['name'] ?? 'N/A'}');
        print('   Mobile: ${data['mobile'] ?? 'N/A'}');
        print('   Email: ${data['email'] ?? 'N/A'}');
        print('   City: ${data['city'] ?? 'N/A'}');
        print('   Status: ${data['status'] ?? 'N/A'}');
        print('   Available: ${data['isAvailable'] ?? 'N/A'}');
        print('   Commission: ${data['commission'] ?? 'N/A'}');
        print('   Address: ${data['address'] ?? 'N/A'}');
        
        if (data['stats'] != null) {
          final stats = data['stats'] as Map<String, dynamic>;
          print('   Stats:');
          print('     Total Deliveries: ${stats['totalDeliveries'] ?? 0}');
          print('     Completed: ${stats['completedDeliveries'] ?? 0}');
          print('     Cancelled: ${stats['cancelledDeliveries'] ?? 0}');
          print('     Rating: ${stats['rating'] ?? 0.0}');
        } else {
          print('   Stats: Not available');
        }
      }
      
    } catch (e) {
      print('❌ Error checking delivery boys: $e');
    }
  }

  /// Quick dashboard stats check
  static Future<Map<String, int>> getQuickStats() async {
    print('\n📊 QUICK DASHBOARD STATS CHECK\n');
    
    final stats = <String, int>{};
    
    final collections = [
      'cities',
      'banners', 
      'categories',
      'subcategories',
      'agent_users',
      'collections',
      'coupons',
      'products',
      'deliveries',
      'users',
      'orders',
      'subscription_orders',
    ];

    for (final collectionName in collections) {
      try {
        final snapshot = await _firestore.collection(collectionName).get();
        final count = snapshot.docs.length;
        stats[collectionName] = count;
        print('$collectionName: $count documents');
      } catch (e) {
        print('$collectionName: Error - $e');
        stats[collectionName] = 0;
      }
    }
    
    return stats;
  }
} 