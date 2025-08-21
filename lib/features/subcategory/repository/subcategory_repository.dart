import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/subcategory_model.dart';

class SubcategoryRepository {
  final _db = FirebaseFirestore.instance.collection('subcategory');

  // Stream to get all subcategories in real-time
  Stream<List<SubcategoryModel>> getSubcategoriesStream() {
    print('📡 Setting up subcategories stream...');
    return _db.orderBy('createdAt', descending: true).snapshots().map((snapshot) {
      print('📊 Received ${snapshot.docs.length} subcategories from Firestore');
      return snapshot.docs.map((doc) {
        try {
          return SubcategoryModel.fromMap(doc.data(), doc.id);
        } catch (e) {
          print('❌ Error parsing subcategory ${doc.id}: $e');
          rethrow;
        }
      }).toList();
    });
  }

  // Stream to get subcategories for a specific category
  Stream<List<SubcategoryModel>> getSubcategoriesByCategoryStream(String categoryId) {
    print('📡 Setting up subcategories stream for category: $categoryId');
    return _db
        .where('categoryId', isEqualTo: categoryId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      print('📊 Received ${snapshot.docs.length} subcategories for category $categoryId');
      return snapshot.docs.map((doc) {
        try {
          return SubcategoryModel.fromMap(doc.data(), doc.id);
        } catch (e) {
          print('❌ Error parsing subcategory ${doc.id}: $e');
          rethrow;
        }
      }).toList();
    });
  }

  // Add a new subcategory
  Future<void> addSubcategory(SubcategoryModel subcategory) async {
    try {
      print('🔥 SubcategoryRepository: Adding subcategory to Firestore...');
      print('📝 Data to save: ${subcategory.toMap()}');

      final docRef = await _db.add(subcategory.toMap());
      print('✅ SubcategoryRepository: Subcategory added with ID: ${docRef.id}');
    } catch (e) {
      print('❌ SubcategoryRepository: Error adding subcategory: $e');
      if (e is FirebaseException) {
        print('🔥 Firebase error details:');
        print('   - Code: ${e.code}');
        print('   - Message: ${e.message}');
        print('   - Plugin: ${e.plugin}');
      }
      rethrow;
    }
  }

  // Update an existing subcategory
  Future<void> updateSubcategory(SubcategoryModel subcategory) async {
    try {
      print('🔥 SubcategoryRepository: Updating subcategory ${subcategory.id}...');
      print('📝 Data to update: ${subcategory.toMap()}');

      await _db.doc(subcategory.id).update(subcategory.toMap());
      print('✅ SubcategoryRepository: Subcategory updated successfully');
    } catch (e) {
      print('❌ SubcategoryRepository: Error updating subcategory: $e');
      if (e is FirebaseException) {
        print('🔥 Firebase error details:');
        print('   - Code: ${e.code}');
        print('   - Message: ${e.message}');
      }
      rethrow;
    }
  }

  // Delete a subcategory
  Future<void> deleteSubcategory(String subcategoryId) async {
    try {
      print('🔥 SubcategoryRepository: Deleting subcategory $subcategoryId...');
      await _db.doc(subcategoryId).delete();
      print('✅ SubcategoryRepository: Subcategory deleted successfully');
    } catch (e) {
      print('❌ SubcategoryRepository: Error deleting subcategory: $e');
      rethrow;
    }
  }

  // Get a single subcategory by ID
  Future<SubcategoryModel?> getSubcategoryById(String subcategoryId) async {
    try {
      print('🔍 SubcategoryRepository: Fetching subcategory $subcategoryId...');
      final doc = await _db.doc(subcategoryId).get();
      if (doc.exists) {
        print('✅ SubcategoryRepository: Subcategory found');
        return SubcategoryModel.fromMap(doc.data()!, doc.id);
      } else {
        print('⚠️ SubcategoryRepository: Subcategory not found');
        return null;
      }
    } catch (e) {
      print('❌ SubcategoryRepository: Error fetching subcategory: $e');
      rethrow;
    }
  }

  // Toggle subcategory status
  Future<void> toggleSubcategoryStatus(String subcategoryId, String newStatus) async {
    try {
      print('🔄 SubcategoryRepository: Toggling status for $subcategoryId to $newStatus...');
      await _db.doc(subcategoryId).update({'status': newStatus});
      print('✅ SubcategoryRepository: Status updated successfully');
    } catch (e) {
      print('❌ SubcategoryRepository: Error toggling status: $e');
      rethrow;
    }
  }

  // Get subcategories count for a category
  Future<int> getSubcategoriesCountForCategory(String categoryId) async {
    try {
      final snapshot = await _db.where('categoryId', isEqualTo: categoryId).get();
      return snapshot.docs.length;
    } catch (e) {
      print('❌ SubcategoryRepository: Error getting count: $e');
      return 0;
    }
  }
} 