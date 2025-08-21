import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../model/category_model.dart';
import '../repository/category_repository.dart';
import '../../../services/cloudinary_service.dart';

class CategoryProvider extends ChangeNotifier {
  final CategoryRepository _repository = CategoryRepository();
  final CloudinaryService _cloudinaryService = CloudinaryService();
  
  List<CategoryModel> _categories = [];
  bool _isLoading = false;
  String? _error;

  List<CategoryModel> get categories => _categories;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Stream to listen to categories from Firestore
  Stream<List<CategoryModel>> get categoriesStream => _repository.getCategoriesStream();

  // Add a new category with image upload
  Future<bool> addCategory({
    required String name,
    required String status,
    Uint8List? imageBytes,
  }) async {
    try {
      print('🚀 Starting category addition...');
      _setLoading(true);
      _setError(null);

      // Check if user is authenticated
      final currentUser = FirebaseAuth.instance.currentUser;
      print('👤 Current user: ${currentUser?.uid ?? 'No user'}');
      
      if (currentUser == null) {
        throw Exception('User not authenticated. Please login first.');
      }

      String? imageUrl;
      
      // Upload image to Cloudinary if provided
      if (imageBytes != null) {
        print('📸 Attempting Cloudinary upload...');
        try {
          final fileName = '${DateTime.now().millisecondsSinceEpoch}_${name.replaceAll(' ', '_')}.jpg';
          imageUrl = await _cloudinaryService.uploadImage(imageBytes, fileName);
          print('✅ Cloudinary upload successful: $imageUrl');
        } catch (uploadError) {
          print('⚠️ Cloudinary upload failed, continuing without image: $uploadError');
          // Continue without image instead of failing completely
          imageUrl = null;
        }
      } else {
        print('⚠️ No image provided - creating category without image');
      }

      final category = CategoryModel(
        id: '', // Firestore will generate the ID
        name: name,
        status: status,
        imageUrl: imageUrl,
      );

      print('💾 Saving category to Firestore...');
      print('📝 Category data: ${category.toMap()}');
      
      await _repository.addCategory(category);
      
      print('✅ Category added successfully to Firestore!');
      _setLoading(false);
      return true;
    } catch (e) {
      print('❌ Error adding category: $e');
      print('📋 Error details: ${e.toString()}');
      if (e is FirebaseException) {
        print('🔥 Firebase error code: ${e.code}');
        print('🔥 Firebase error message: ${e.message}');
      }
      
      _setError('Failed to add category: $e');
      _setLoading(false);
      return false;
    }
  }

  // Update an existing category
  Future<bool> updateCategory({
    required String id,
    required String name,
    required String status,
    String? existingImageUrl,
    Uint8List? newImageBytes,
  }) async {
    try {
      print('🔄 Starting category update...');
      _setLoading(true);
      _setError(null);

      // Check if user is authenticated
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated. Please login first.');
      }

      String? imageUrl = existingImageUrl;
      
      // Upload new image if provided
      if (newImageBytes != null) {
        print('📸 Uploading new image to Cloudinary...');
        try {
          final fileName = '${DateTime.now().millisecondsSinceEpoch}_${name.replaceAll(' ', '_')}.jpg';
          imageUrl = await _cloudinaryService.uploadImage(newImageBytes, fileName);
          print('✅ New image uploaded successfully: $imageUrl');
        } catch (uploadError) {
          print('⚠️ New image upload failed, keeping existing image: $uploadError');
          // Keep existing image URL if new upload fails
        }
      }

      final category = CategoryModel(
        id: id,
        name: name,
        status: status,
        imageUrl: imageUrl,
      );

      print('💾 Updating category in Firestore...');
      await _repository.updateCategory(category);
      
      print('✅ Category updated successfully!');
      _setLoading(false);
      return true;
    } catch (e) {
      print('❌ Error updating category: $e');
      _setError('Failed to update category: $e');
      _setLoading(false);
      return false;
    }
  }

  // Delete a category
  Future<bool> deleteCategory(String categoryId) async {
    try {
      print('🗑️ Starting category deletion...');
      _setLoading(true);
      _setError(null);
      
      await _repository.deleteCategory(categoryId);
      
      print('✅ Category deleted successfully!');
      _setLoading(false);
      return true;
    } catch (e) {
      print('❌ Error deleting category: $e');
      _setError('Failed to delete category: $e');
      _setLoading(false);
      return false;
    }
  }

  // Toggle category status
  Future<bool> toggleStatus(String categoryId, String newStatus) async {
    try {
      await _repository.toggleStatus(categoryId, newStatus);
      return true;
    } catch (e) {
      print('❌ Error toggling status: $e');
      _setError('Failed to toggle status: $e');
      return false;
    }
  }

  // Upload image to Firebase Storage


  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? error) {
    _error = error;
    notifyListeners();
  }
}