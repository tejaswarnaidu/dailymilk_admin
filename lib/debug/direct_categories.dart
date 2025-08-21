import 'package:cloud_firestore/cloud_firestore.dart';

class DirectCategories {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Get categories directly from products - this is most likely to work
  static Future<List<String>> getFromProducts() async {
    try {
      print('🔍 Getting categories from products...');
      final snapshot = await _firestore.collection('products').limit(100).get();
      
      if (snapshot.docs.isEmpty) {
        print('❌ No products found');
        return [];
      }

      final Set<String> categories = {};
      for (final doc in snapshot.docs) {
        final data = doc.data();
        final category = data['category']?.toString();
        if (category != null && category.isNotEmpty) {
          categories.add(category);
        }
      }

      final categoryList = categories.toList()..sort();
      print('✅ Found ${categoryList.length} categories from ${snapshot.docs.length} products:');
      categoryList.forEach((cat) => print('  - $cat'));
      
      return categoryList;
    } catch (e) {
      print('❌ Error getting categories from products: $e');
      return [];
    }
  }

  /// Try to get from category collection (singular)
  static Future<List<String>> getFromCategoryCollection() async {
    try {
      print('🔍 Getting categories from "category" collection...');
      final snapshot = await _firestore.collection('category').get();
      
      if (snapshot.docs.isEmpty) {
        print('❌ No categories in "category" collection');
        return [];
      }

      final categories = snapshot.docs.map((doc) {
        final data = doc.data();
        return data['name']?.toString() ?? '';
      }).where((name) => name.isNotEmpty).toList();

      categories.sort();
      print('✅ Found ${categories.length} categories from "category" collection:');
      categories.forEach((cat) => print('  - $cat'));
      
      return categories;
    } catch (e) {
      print('❌ Error getting from category collection: $e');
      return [];
    }
  }

  /// Try to get from categories collection (plural)
  static Future<List<String>> getFromCategoriesCollection() async {
    try {
      print('🔍 Getting categories from "categories" collection...');
      final snapshot = await _firestore.collection('categories').get();
      
      if (snapshot.docs.isEmpty) {
        print('❌ No categories in "categories" collection');
        return [];
      }

      final categories = snapshot.docs.map((doc) {
        final data = doc.data();
        return data['name']?.toString() ?? data['displayName']?.toString() ?? '';
      }).where((name) => name.isNotEmpty).toList();

      categories.sort();
      print('✅ Found ${categories.length} categories from "categories" collection:');
      categories.forEach((cat) => print('  - $cat'));
      
      return categories;
    } catch (e) {
      print('❌ Error getting from categories collection: $e');
      return [];
    }
  }

  /// Get categories from any available source
  static Future<List<String>> getAnyCategories() async {
    print('\n🎯 DIRECT CATEGORIES - Finding real Firebase categories...\n');
    
    // Try categories (plural) first
    List<String> categories = await getFromCategoriesCollection();
    if (categories.isNotEmpty) return categories;

    // Try category (singular)
    categories = await getFromCategoryCollection();
    if (categories.isNotEmpty) return categories;

    // Try from products
    categories = await getFromProducts();
    if (categories.isNotEmpty) return categories;

    print('❌ No categories found anywhere!');
    return [];
  }
} 