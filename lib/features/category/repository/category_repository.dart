import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/category_model.dart';

class CategoryRepository {
  final _db = FirebaseFirestore.instance.collection('category');

  // Stream to get all categories in real-time
  Stream<List<CategoryModel>> getCategoriesStream() {
    print('📡 Setting up categories stream...');
    return _db.orderBy('createdAt', descending: true).snapshots().map((snapshot) {
      print('📊 Received ${snapshot.docs.length} categories from Firestore');
      return snapshot.docs.map((doc) {
        try {
          return CategoryModel.fromMap(doc.data(), doc.id);
        } catch (e) {
          print('❌ Error parsing category ${doc.id}: $e');
          rethrow;
        }
      }).toList();
    });
  }

  // Add a new category
  Future<void> addCategory(CategoryModel category) async {
    try {
      print('🔥 CategoryRepository: Adding category to Firestore...');
      print('📝 Data to save: ${category.toMap()}');
      
      final docRef = await _db.add(category.toMap());
      print('✅ CategoryRepository: Category added with ID: ${docRef.id}');
    } catch (e) {
      print('❌ CategoryRepository: Error adding category: $e');
      if (e is FirebaseException) {
        print('🔥 Firebase error details:');
        print('   - Code: ${e.code}');
        print('   - Message: ${e.message}');
        print('   - Plugin: ${e.plugin}');
      }
      rethrow;
    }
  }

  // Update an existing category
  Future<void> updateCategory(CategoryModel category) async {
    try {
      print('🔄 CategoryRepository: Updating category ${category.id}...');
      await _db.doc(category.id).update(category.toMap());
      print('✅ CategoryRepository: Category updated successfully');
    } catch (e) {
      print('❌ CategoryRepository: Error updating category: $e');
      rethrow;
    }
  }

  // Delete a category
  Future<void> deleteCategory(String categoryId) async {
    try {
      print('🗑️ CategoryRepository: Deleting category $categoryId...');
      await _db.doc(categoryId).delete();
      print('✅ CategoryRepository: Category deleted successfully');
    } catch (e) {
      print('❌ CategoryRepository: Error deleting category: $e');
      rethrow;
    }
  }

  // Get a single category by ID
  Future<CategoryModel?> getCategoryById(String categoryId) async {
    try {
      print('🔍 CategoryRepository: Fetching category $categoryId...');
      final doc = await _db.doc(categoryId).get();
      if (doc.exists && doc.data() != null) {
        print('✅ CategoryRepository: Category found');
        return CategoryModel.fromMap(doc.data()!, doc.id);
      }
      print('⚠️ CategoryRepository: Category not found');
      return null;
    } catch (e) {
      print('❌ CategoryRepository: Error fetching category: $e');
      rethrow;
    }
  }

  // Toggle category status
  Future<void> toggleStatus(String categoryId, String status) async {
    try {
      print('🔄 CategoryRepository: Toggling status for $categoryId to $status...');
      await _db.doc(categoryId).update({'status': status});
      print('✅ CategoryRepository: Status toggled successfully');
    } catch (e) {
      print('❌ CategoryRepository: Error toggling status: $e');
      rethrow;
    }
  }
}