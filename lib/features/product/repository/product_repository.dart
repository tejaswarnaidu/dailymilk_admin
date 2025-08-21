import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/product_model.dart';
import '../../../services/cloudinary_firestore_service.dart';
import '../../../services/image_validation_service.dart';

class ProductRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final CloudinaryFirestoreService _cloudinaryService =
      CloudinaryFirestoreService();
  final ImageValidationService _imageValidationService =
      ImageValidationService();

  // ✅ Add Product to Firestore
  Future<void> addProduct(ProductModel product) async {
    // Validate and fix image URL before saving
    final fixedProduct = await _validateAndFixProductImage(product);
    await _firestore
        .collection('products')
        .doc(fixedProduct.id)
        .set(fixedProduct.toMap());
  }

  // ✅ Update Product
  Future<void> updateProduct(ProductModel product) async {
    // Validate and fix image URL before updating
    final fixedProduct = await _validateAndFixProductImage(product);
    await _firestore
        .collection('products')
        .doc(fixedProduct.id)
        .update(fixedProduct.toMap());
  }

  // ✅ Delete Product
  Future<void> deleteProduct(String productId) async {
    await _firestore.collection('products').doc(productId).delete();
  }

  // ✅ Get Products as Stream
  Stream<List<ProductModel>> getProducts() {
    return _firestore.collection('products').snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => ProductModel.fromMap(doc.data()))
          .toList();
    });
  }

  // ✅ Upload image to Cloudinary and return URL
  Future<String?> uploadImage(
    Uint8List imageBytes,
    String fileName,
    String productId,
  ) async {
    try {
      // Use CloudinaryFirestore service to upload image
      final imageUrl = await _cloudinaryService.uploadProductImage(
        imageBytes,
        fileName,
        productId,
      );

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
  Future<void> addProductWithImage(
    ProductModel product,
    Uint8List? imageBytes,
  ) async {
    try {
      String imageUrl = product.imageUrl;

      // Upload image to Cloudinary if provided
      if (imageBytes != null) {
        final fileName =
            'product_${product.id}_${DateTime.now().millisecondsSinceEpoch}.jpg';
        final uploadedUrl = await uploadImage(imageBytes, fileName, product.id);

        if (uploadedUrl != null) {
          imageUrl = uploadedUrl;
          print('✅ Image uploaded to Cloudinary: $imageUrl');

          // Validate the uploaded image URL
          final isValid = await _imageValidationService.validateImageUrl(
            imageUrl,
          );
          if (!isValid) {
            print(
              '⚠️ Warning: Uploaded image URL validation failed: $imageUrl',
            );
          }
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
  Future<void> updateProductWithImage(
    ProductModel product,
    Uint8List? imageBytes,
  ) async {
    try {
      String imageUrl = product.imageUrl;

      // Upload new image to Cloudinary if provided
      if (imageBytes != null) {
        final fileName =
            'product_${product.id}_${DateTime.now().millisecondsSinceEpoch}.jpg';
        final uploadedUrl = await uploadImage(imageBytes, fileName, product.id);

        if (uploadedUrl != null) {
          imageUrl = uploadedUrl;
          print('✅ Image updated to Cloudinary: $imageUrl');

          // Validate the uploaded image URL
          final isValid = await _imageValidationService.validateImageUrl(
            imageUrl,
          );
          if (!isValid) {
            print('⚠️ Warning: Updated image URL validation failed: $imageUrl');
          }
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

  // ✅ Validate and fix product image URL
  Future<ProductModel> _validateAndFixProductImage(ProductModel product) async {
    if (product.imageUrl.isEmpty) {
      return product;
    }

    try {
      // Fix common image URL issues
      final fixedUrl = _imageValidationService.fixCommonImageIssues(
        product.imageUrl,
      );

      if (fixedUrl != product.imageUrl) {
        print('🔧 Fixed image URL for ${product.name}:');
        print('   Original: ${product.imageUrl}');
        print('   Fixed: $fixedUrl');

        return ProductModel(
          id: product.id,
          name: product.name,
          price: product.price,
          description: product.description,
          productStatus: product.productStatus,
          cities: product.cities,
          category: product.category,
          subcategory: product.subcategory,
          imageUrl: fixedUrl,
        );
      }

      // Validate the image URL
      final isValid = await _imageValidationService.validateImageUrl(
        product.imageUrl,
      );
      if (!isValid) {
        print(
          '⚠️ Warning: Image URL validation failed for ${product.name}: ${product.imageUrl}',
        );
      }

      return product;
    } catch (e) {
      print('❌ Error validating image URL for ${product.name}: $e');
      return product;
    }
  }

  // ✅ Get products with valid images only
  Stream<List<ProductModel>> getProductsWithValidImages() {
    return _firestore
        .collection('products')
        .where('image_validation_status', isEqualTo: 'valid')
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => ProductModel.fromMap(doc.data()))
              .toList();
        });
  }

  // ✅ Fix all product images in database
  Future<Map<String, dynamic>> fixAllProductImages() async {
    try {
      return await _imageValidationService.validateAllProductImages();
    } catch (e) {
      print('❌ Error fixing all product images: $e');
      return {'error': e.toString()};
    }
  }

  // ✅ Get image validation statistics
  Future<Map<String, dynamic>> getImageValidationStats() async {
    try {
      return await _imageValidationService.getValidationStatistics();
    } catch (e) {
      print('❌ Error getting image validation stats: $e');
      return {'error': e.toString()};
    }
  }
}
