import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../model/subcategory_model.dart';
import '../repository/subcategory_repository.dart';
import '../../../services/cloudinary_service.dart';

class SubcategoryProvider extends ChangeNotifier {
  final SubcategoryRepository _repository = SubcategoryRepository();
  final CloudinaryService _cloudinaryService = CloudinaryService();

  // State variables
  bool _isLoading = false;
  String? _error;
  List<SubcategoryModel> _subcategories = [];
  String? _selectedCategoryId;

  // Getters
  bool get isLoading => _isLoading;
  String? get error => _error;
  List<SubcategoryModel> get subcategories => _subcategories;
  String? get selectedCategoryId => _selectedCategoryId;

  // Stream getter for real-time updates
  Stream<List<SubcategoryModel>> get subcategoriesStream => _repository.getSubcategoriesStream();

  // Stream getter for specific category
  Stream<List<SubcategoryModel>> getSubcategoriesByCategoryStream(String categoryId) =>
      _repository.getSubcategoriesByCategoryStream(categoryId);

  // Set selected category for filtering
  void setSelectedCategory(String? categoryId) {
    _selectedCategoryId = categoryId;
    notifyListeners();
  }

  // Private helper methods
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String? error) {
    _error = error;
    notifyListeners();
  }

  // Add subcategory
  Future<bool> addSubcategory({
    required String name,
    required String categoryId,
    required String categoryName,
    required String status,
    Uint8List? imageBytes,
  }) async {
    try {
      print('🚀 Starting subcategory addition...');
      _setLoading(true);
      _setError(null);

      final currentUser = FirebaseAuth.instance.currentUser;
      print('👤 Current user: ${currentUser?.uid ?? 'No user'}');
      if (currentUser == null) {
        throw Exception('User not authenticated. Please login first.');
      }

      String? imageUrl;
      if (imageBytes != null) {
        print('📸 Attempting Cloudinary upload...');
        try {
          final fileName = '${DateTime.now().millisecondsSinceEpoch}_${name.replaceAll(' ', '_')}.jpg';
          imageUrl = await _cloudinaryService.uploadImage(imageBytes, fileName);
          print('✅ Cloudinary upload successful: $imageUrl');
        } catch (uploadError) {
          print('⚠️ Cloudinary upload failed, continuing without image: $uploadError');
          imageUrl = null; // Continue without image instead of failing completely
        }
      } else {
        print('⚠️ No image provided - creating subcategory without image');
      }

      final subcategory = SubcategoryModel(
        id: '',
        name: name,
        categoryId: categoryId,
        categoryName: categoryName,
        status: status,
        imageUrl: imageUrl,
      );

      print('💾 Saving subcategory to Firestore...');
      print('📝 Subcategory data: ${subcategory.toMap()}');
      await _repository.addSubcategory(subcategory);
      print('✅ Subcategory added successfully to Firestore!');
      _setLoading(false);
      return true;
    } catch (e) {
      print('❌ Error adding subcategory: $e');
      print('📋 Error details: ${e.toString()}');
      if (e is FirebaseException) {
        print('🔥 Firebase error code: ${e.code}');
        print('🔥 Firebase error message: ${e.message}');
      }
      _setError('Failed to add subcategory: $e');
      _setLoading(false);
      return false;
    }
  }

  // Update subcategory
  Future<bool> updateSubcategory({
    required String id,
    required String name,
    required String categoryId,
    required String categoryName,
    required String status,
    String? existingImageUrl,
    Uint8List? newImageBytes,
  }) async {
    try {
      print('🚀 Starting subcategory update...');
      _setLoading(true);
      _setError(null);

      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser == null) {
        throw Exception('User not authenticated. Please login first.');
      }

      String? imageUrl = existingImageUrl;

      // If new image is provided, upload it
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

      final subcategory = SubcategoryModel(
        id: id,
        name: name,
        categoryId: categoryId,
        categoryName: categoryName,
        status: status,
        imageUrl: imageUrl,
      );

      print('💾 Updating subcategory in Firestore...');
      await _repository.updateSubcategory(subcategory);
      print('✅ Subcategory updated successfully!');
      _setLoading(false);
      return true;
    } catch (e) {
      print('❌ Error updating subcategory: $e');
      _setError('Failed to update subcategory: $e');
      _setLoading(false);
      return false;
    }
  }

  // Delete subcategory
  Future<bool> deleteSubcategory(String subcategoryId) async {
    try {
      print('🗑️ Deleting subcategory...');
      _setLoading(true);
      _setError(null);

      await _repository.deleteSubcategory(subcategoryId);
      print('✅ Subcategory deleted successfully!');
      _setLoading(false);
      return true;
    } catch (e) {
      print('❌ Error deleting subcategory: $e');
      _setError('Failed to delete subcategory: $e');
      _setLoading(false);
      return false;
    }
  }

  // Toggle subcategory status
  Future<bool> toggleSubcategoryStatus(String subcategoryId, String newStatus) async {
    try {
      print('🔄 Toggling subcategory status...');
      _setLoading(true);
      _setError(null);

      await _repository.toggleSubcategoryStatus(subcategoryId, newStatus);
      print('✅ Subcategory status toggled successfully!');
      _setLoading(false);
      return true;
    } catch (e) {
      print('❌ Error toggling subcategory status: $e');
      _setError('Failed to toggle status: $e');
      _setLoading(false);
      return false;
    }
  }

  // Get subcategory by ID
  Future<SubcategoryModel?> getSubcategoryById(String subcategoryId) async {
    try {
      return await _repository.getSubcategoryById(subcategoryId);
    } catch (e) {
      print('❌ Error fetching subcategory: $e');
      _setError('Failed to fetch subcategory: $e');
      return null;
    }
  }



  // Get subcategories count for a category
  Future<int> getSubcategoriesCountForCategory(String categoryId) async {
    try {
      return await _repository.getSubcategoriesCountForCategory(categoryId);
    } catch (e) {
      print('❌ Error getting subcategories count: $e');
      return 0;
    }
  }
} 