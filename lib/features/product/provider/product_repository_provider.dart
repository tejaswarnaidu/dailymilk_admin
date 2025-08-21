import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../model/product_model.dart';
import '../../../services/cloudinary_firestore_service.dart';

class ProductRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final CloudinaryFirestoreService _cloudinaryService = CloudinaryFirestoreService();

  Future<void> addProduct(ProductModel product) async {
    final docRef = await _firestore.collection('products').add(product.toMap());
    await docRef.update({'id': docRef.id});
  }

  Future<void> updateProduct(ProductModel product) async {
    await _firestore.collection('products').doc(product.id).update(product.toMap());
  }

  Future<void> deleteProduct(String productId) async {
    await _firestore.collection('products').doc(productId).delete();
  }

  Stream<List<ProductModel>> getProducts() {
    return _firestore.collection('products').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => ProductModel.fromMap(doc.data())).toList();
    });
  }

  // ✅ Upload image to Cloudinary and return URL
  Future<String?> uploadImage(Uint8List imageBytes, String fileName, String productId) async {
    try {
      // Use CloudinaryFirestore service to upload image
      final imageUrl = await _cloudinaryService.uploadProductImage(imageBytes, fileName, productId);

      if (imageUrl != null) {
        print('✅ Product image uploaded to Cloudinary: $imageUrl');
        return imageUrl;
      } else {
        print('❌ Failed to upload image to Cloudinary');
        return null;
      }
    } catch (e) {
      print('❌ Cloudinary upload error: $e');
      return null;
    }
  }

  // ✅ Upload image and create product with Cloudinary URL
  Future<void> addProductWithImage(ProductModel product, Uint8List? imageBytes) async {
    try {
      String imageUrl = product.imageUrl;

      // Upload image to Cloudinary if provided
      if (imageBytes != null) {
        final fileName = 'product_${product.id}_${DateTime.now().millisecondsSinceEpoch}.jpg';
        final uploadedUrl = await uploadImage(imageBytes, fileName, product.id);

        if (uploadedUrl != null) {
          imageUrl = uploadedUrl;
        }
      }

      // Create product with updated image URL
      final productWithImage = ProductModel(
        id: product.id,
        name: product.name,
        price: product.price,
        description: product.description,
        productStatus: product.productStatus,
        cities: product.cities,
        category: product.category,
        subcategory: product.subcategory,
        imageUrl: imageUrl,
      );

      // Save to Firestore
      await addProduct(productWithImage);
      print('✅ Product added to Firestore with Cloudinary image URL');

    } catch (e) {
      print('❌ Error adding product with image: $e');
      rethrow;
    }
  }

  // ✅ Update product with new image
  Future<void> updateProductWithImage(ProductModel product, Uint8List? imageBytes) async {
    try {
      String imageUrl = product.imageUrl;

      // Upload new image to Cloudinary if provided
      if (imageBytes != null) {
        final fileName = 'product_${product.id}_${DateTime.now().millisecondsSinceEpoch}.jpg';
        final uploadedUrl = await uploadImage(imageBytes, fileName, product.id);

        if (uploadedUrl != null) {
          imageUrl = uploadedUrl;
        }
      }

      // Create product with updated image URL
      final productWithImage = ProductModel(
        id: product.id,
        name: product.name,
        price: product.price,
        description: product.description,
        productStatus: product.productStatus,
        cities: product.cities,
        category: product.category,
        subcategory: product.subcategory,
        imageUrl: imageUrl,
      );

      // Update in Firestore
      await updateProduct(productWithImage);
      print('✅ Product updated in Firestore with Cloudinary image URL');

    } catch (e) {
      print('❌ Error updating product with image: $e');
      rethrow;
    }
  }
}

/// Riverpod provider to access ProductRepository anywhere
final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return ProductRepository();
});
