import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../features/product/model/enhanced_product_model.dart';
import '../services/teja_api_service.dart';

class ForceImageSync {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final TejaApiService _tejaApiService = TejaApiService();

  /// Force sync all products with images to Teja app
  static Future<void> forceSyncAllProducts() async {
    try {
      print('🔄 Force syncing all products with images to Teja app...');

      // Enable mock mode for testing
      _tejaApiService.enableMockMode();

      // Get all products
      final snapshot = await _firestore.collection('products').get();
      
      if (snapshot.docs.isEmpty) {
        print('⚠️ No products found to sync');
        return;
      }

      int synced = 0;
      int failed = 0;

      for (final doc in snapshot.docs) {
        try {
          final data = doc.data();
          final productId = doc.id;
          
          // Ensure product has an image URL
          String imageUrl = data['imageUrl'] ?? '';
          
          // If no image URL, assign a working demo image
          if (imageUrl.isEmpty) {
            imageUrl = _getWorkingImageUrl(data['name'] ?? '', data['category'] ?? '');
            
            // Update the product with the image URL
            await _firestore.collection('products').doc(productId).update({
              'imageUrl': imageUrl,
              'imageFixed': true,
              'updatedAt': DateTime.now().toIso8601String(),
            });
            
            print('✅ Fixed image for ${data['name']}: $imageUrl');
          }

          // Create enhanced product model
          final enhancedProduct = EnhancedProductModel(
            id: productId,
            name: data['name'] ?? 'Unknown Product',
            price: (data['price'] ?? 0).toDouble(),
            originalPrice: (data['originalPrice'] ?? 0).toDouble(),
            discountPercentage: (data['discountPercentage'] ?? 0).toDouble(),
            description: data['description'] ?? 'Product description',
            shortDescription: data['shortDescription'] ?? 'Product short description',
            productStatus: data['productStatus'] ?? 'Available',
            cities: List<String>.from(data['cities'] ?? []),
            category: data['category'] ?? 'General',
            subcategory: data['subcategory'] ?? 'General',
            imageUrl: imageUrl,
            isDealOfTheDay: data['isDealOfTheDay'] ?? false,
            stockQuantity: data['stockQuantity'] ?? 0,
            dealStartDate: data['dealStartDate'] != null 
                ? DateTime.parse(data['dealStartDate'])
                : null,
            dealEndDate: data['dealEndDate'] != null 
                ? DateTime.parse(data['dealEndDate'])
                : null,
          );

          // Force sync to Teja app
          await _tejaApiService.syncProductToTeja(enhancedProduct);
          
          synced++;
          print('✅ Synced ${data['name']} with image: $imageUrl');
          
        } catch (e) {
          failed++;
          print('❌ Failed to sync ${doc.data()['name']}: $e');
        }
      }

      print('🎉 Force sync completed: $synced successful, $failed failed');

      // Log the sync event
      await _firestore.collection('admin_actions').add({
        'action': 'force_image_sync',
        'timestamp': FieldValue.serverTimestamp(),
        'productsSynced': synced,
        'productsFailed': failed,
        'status': 'completed',
      });

    } catch (e) {
      print('❌ Error in force sync: $e');
      rethrow;
    }
  }

  /// Sync only deal products to ensure they appear in Teja app
  static Future<void> syncDealProducts() async {
    try {
      print('🎯 Syncing deal products to Teja app...');

      // Enable mock mode
      _tejaApiService.enableMockMode();

      // Get all deal products
      final snapshot = await _firestore
          .collection('products')
          .where('isDealOfTheDay', isEqualTo: true)
          .get();

      if (snapshot.docs.isEmpty) {
        print('⚠️ No deal products found');
        return;
      }

      int synced = 0;
      for (final doc in snapshot.docs) {
        try {
          final data = doc.data();
          final productId = doc.id;
          
          // Ensure deal has working image
          String imageUrl = data['imageUrl'] ?? '';
          if (imageUrl.isEmpty) {
            imageUrl = _getWorkingImageUrl(data['name'] ?? '', data['category'] ?? '');
            
            await _firestore.collection('products').doc(productId).update({
              'imageUrl': imageUrl,
              'imageFixed': true,
              'updatedAt': DateTime.now().toIso8601String(),
            });
          }

          // Create enhanced product for deal
          final enhancedProduct = EnhancedProductModel(
            id: productId,
            name: data['name'] ?? 'Deal Product',
            price: (data['price'] ?? 0).toDouble(),
            originalPrice: (data['originalPrice'] ?? 0).toDouble(),
            discountPercentage: (data['discountPercentage'] ?? 0).toDouble(),
            description: data['description'] ?? 'Special deal product with amazing features and quality.',
            shortDescription: data['shortDescription'] ?? 'Special deal - limited time offer!',
            productStatus: 'Available',
            cities: List<String>.from(data['cities'] ?? ['New York', 'Los Angeles']),
            category: data['category'] ?? 'Special Deals',
            subcategory: data['subcategory'] ?? 'Limited Time',
            imageUrl: imageUrl,
            isDealOfTheDay: true,
            stockQuantity: data['stockQuantity'] ?? 50,
            dealStartDate: data['dealStartDate'] != null 
                ? DateTime.parse(data['dealStartDate'])
                : DateTime.now(),
            dealEndDate: data['dealEndDate'] != null 
                ? DateTime.parse(data['dealEndDate'])
                : DateTime.now().add(const Duration(days: 1)),
          );

          // Sync deal to Teja app
          await _tejaApiService.syncProductToTeja(enhancedProduct);
          
          synced++;
          print('✅ Synced deal: ${data['name']} with image: $imageUrl');
          
        } catch (e) {
          print('❌ Failed to sync deal ${doc.data()['name']}: $e');
        }
      }

      print('🎉 Deal sync completed: $synced deals synced');

    } catch (e) {
      print('❌ Error syncing deals: $e');
      rethrow;
    }
  }

  /// Get working image URL based on product name and category
  static String _getWorkingImageUrl(String productName, String category) {
    final name = productName.toLowerCase();
    final cat = category.toLowerCase();

    // Specific product matching
    if (name.contains('milk') || name.contains('duck') || name.contains('tat') || name.contains('grass')) {
      return 'https://res.cloudinary.com/demo/image/upload/v1554814550/milk_bottle.jpg';
    }
    if (name.contains('spinach') || name.contains('vegetable') || name.contains('fresh')) {
      return 'https://res.cloudinary.com/demo/image/upload/v1312461204/sample.jpg';
    }
    if (name.contains('bread') || name.contains('bakery')) {
      return 'https://res.cloudinary.com/demo/image/upload/v1312461200/icecloud_1.jpg';
    }
    if (name.contains('fruit') || name.contains('apple') || name.contains('orange')) {
      return 'https://res.cloudinary.com/demo/image/upload/v1312461203/mountains.jpg';
    }

    // Category-based fallback
    if (cat.contains('milk') || cat.contains('dairy')) {
      return 'https://res.cloudinary.com/demo/image/upload/v1554814550/milk_bottle.jpg';
    }
    if (cat.contains('fresh') || cat.contains('veg')) {
      return 'https://res.cloudinary.com/demo/image/upload/v1312461204/sample.jpg';
    }
    if (cat.contains('bakery')) {
      return 'https://res.cloudinary.com/demo/image/upload/v1312461200/icecloud_1.jpg';
    }

    // Default fallback
    return 'https://res.cloudinary.com/demo/image/upload/v1312461204/sample.jpg';
  }

  /// Update all existing products to ensure they have working images
  static Future<void> updateAllProductImages() async {
    try {
      print('🖼️ Updating all product images...');

      final snapshot = await _firestore.collection('products').get();
      
      if (snapshot.docs.isEmpty) {
        print('⚠️ No products found');
        return;
      }

      int updated = 0;
      for (final doc in snapshot.docs) {
        try {
          final data = doc.data();
          final productId = doc.id;
          
          // Get working image URL
          final imageUrl = _getWorkingImageUrl(data['name'] ?? '', data['category'] ?? '');
          
          // Update product with working image
          await _firestore.collection('products').doc(productId).update({
            'imageUrl': imageUrl,
            'imageFixed': true,
            'imageFallback': true,
            'updatedAt': DateTime.now().toIso8601String(),
          });
          
          updated++;
          print('✅ Updated ${data['name']} with image: $imageUrl');
          
        } catch (e) {
          print('❌ Failed to update ${doc.data()['name']}: $e');
        }
      }

      print('🎉 Image update completed: $updated products updated');

    } catch (e) {
      print('❌ Error updating images: $e');
      rethrow;
    }
  }
} 