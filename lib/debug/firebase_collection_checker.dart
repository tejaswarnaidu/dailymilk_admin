import 'package:cloud_firestore/cloud_firestore.dart';

class FirebaseCollectionChecker {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Check what collections exist and their data
  static Future<void> checkCollections() async {
    print('\n🔍 CHECKING FIREBASE COLLECTIONS...\n');
    
    final collectionsToCheck = [
      'category',      // singular
      'categories',    // plural
      'products',
      'banners',
      'coupons',
    ];

    for (final collectionName in collectionsToCheck) {
      await _checkCollection(collectionName);
    }
  }

  static Future<void> _checkCollection(String collectionName) async {
    try {
      print('📁 Checking: $collectionName');
      final snapshot = await _firestore.collection(collectionName).limit(3).get();
      
      if (snapshot.docs.isEmpty) {
        print('   ❌ Empty or doesn\'t exist');
      } else {
        print('   ✅ Found ${snapshot.docs.length} documents');
        for (int i = 0; i < snapshot.docs.length; i++) {
          final doc = snapshot.docs[i];
          final data = doc.data();
          print('   📄 Doc ${i + 1}: ${data['name'] ?? data['title'] ?? data['id'] ?? 'Unknown'}');
        }
      }
    } catch (e) {
      print('   ❌ Error: $e');
    }
    print('');
  }

  /// Get categories from the correct collection
  static Future<List<String>> getRealCategories() async {
    print('🔍 Finding real categories...\n');
    
    // Try 'categories' first (plural)
    try {
      final categoriesSnapshot = await _firestore.collection('categories').get();
      if (categoriesSnapshot.docs.isNotEmpty) {
        print('✅ Found categories in "categories" collection');
        final names = categoriesSnapshot.docs.map((doc) {
          final data = doc.data();
          return data['name']?.toString() ?? data['displayName']?.toString() ?? 'Unknown';
        }).toList();
        names.removeWhere((name) => name == 'Unknown');
        return names;
      }
    } catch (e) {
      print('❌ Error with "categories": $e');
    }

    // Try 'category' (singular)
    try {
      final categorySnapshot = await _firestore.collection('category').get();
      if (categorySnapshot.docs.isNotEmpty) {
        print('✅ Found categories in "category" collection');
        final names = categorySnapshot.docs.map((doc) {
          final data = doc.data();
          return data['name']?.toString() ?? 'Unknown';
        }).toList();
        names.removeWhere((name) => name == 'Unknown');
        return names;
      }
    } catch (e) {
      print('❌ Error with "category": $e');
    }

    // Try getting from products
    try {
      print('🔍 Trying to extract categories from products...');
      final productsSnapshot = await _firestore.collection('products').limit(50).get();
      if (productsSnapshot.docs.isNotEmpty) {
        final Set<String> uniqueCategories = {};
        for (final doc in productsSnapshot.docs) {
          final data = doc.data();
          final category = data['category']?.toString();
          if (category != null && category.isNotEmpty) {
            uniqueCategories.add(category);
          }
        }
        print('✅ Found ${uniqueCategories.length} categories from products');
        return uniqueCategories.toList()..sort();
      }
    } catch (e) {
      print('❌ Error with products: $e');
    }

    print('❌ No categories found anywhere!');
    return [];
  }
} 