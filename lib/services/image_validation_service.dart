import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';
import '../config/cloudinary_config.dart';

class ImageValidationService {
  static final ImageValidationService _instance =
      ImageValidationService._internal();
  factory ImageValidationService() => _instance;
  ImageValidationService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Validate if an image URL is accessible
  Future<bool> validateImageUrl(String imageUrl) async {
    if (imageUrl.isEmpty) {
      print('❌ Empty image URL');
      return false;
    }

    try {
      final response = await http
          .head(Uri.parse(imageUrl))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final contentType = response.headers['content-type'] ?? '';
        if (contentType.startsWith('image/')) {
          print('✅ Image URL validated: $imageUrl');
          return true;
        } else {
          print(
            '❌ URL is not an image: $imageUrl (Content-Type: $contentType)',
          );
          return false;
        }
      } else {
        print(
          '❌ Image URL not accessible: $imageUrl (Status: ${response.statusCode})',
        );
        return false;
      }
    } catch (e) {
      print('❌ Error validating image URL $imageUrl: $e');
      return false;
    }
  }

  /// Fix Cloudinary URL format
  String fixCloudinaryUrl(String imageUrl) {
    if (imageUrl.isEmpty) return imageUrl;

    // If it's already a full URL, return as is
    if (imageUrl.startsWith('http')) {
      return imageUrl;
    }

    // If it's a partial Cloudinary path, make it complete
    if (imageUrl.contains('cloudinary.com')) {
      return imageUrl.startsWith('https://') ? imageUrl : 'https://$imageUrl';
    }

    // If it's just a public ID, construct full URL
    if (!imageUrl.contains('/')) {
      return 'https://res.cloudinary.com/${CloudinaryConfig.cloudName}/image/upload/$imageUrl';
    }

    // If it's a path without domain, add domain
    return 'https://res.cloudinary.com/${CloudinaryConfig.cloudName}/image/upload/$imageUrl';
  }

  /// Generate optimized image URLs for different use cases
  Map<String, String> generateOptimizedUrls(String originalUrl) {
    if (originalUrl.isEmpty) {
      return {'original': '', 'thumbnail': '', 'medium': '', 'large': ''};
    }

    final fixedUrl = fixCloudinaryUrl(originalUrl);

    if (!fixedUrl.contains('cloudinary.com')) {
      // Non-Cloudinary URL, return as is
      return {
        'original': fixedUrl,
        'thumbnail': fixedUrl,
        'medium': fixedUrl,
        'large': fixedUrl,
      };
    }

    return {
      'original': fixedUrl,
      'thumbnail': _addTransformation(fixedUrl, 'c_fill,w_150,h_150,q_auto'),
      'medium': _addTransformation(fixedUrl, 'c_fill,w_400,h_400,q_auto'),
      'large': _addTransformation(fixedUrl, 'c_fill,w_800,h_800,q_auto'),
    };
  }

  /// Add Cloudinary transformation to URL
  String _addTransformation(String url, String transformation) {
    if (!url.contains('cloudinary.com')) return url;

    return url.replaceFirst('/image/upload/', '/image/upload/$transformation/');
  }

  /// Validate and fix all product images in database
  Future<Map<String, dynamic>> validateAllProductImages() async {
    print('🔍 Starting validation of all product images...');

    int totalProducts = 0;
    int validImages = 0;
    int invalidImages = 0;
    int fixedImages = 0;
    List<String> problemProducts = [];

    try {
      final snapshot = await _firestore.collection('products').get();
      totalProducts = snapshot.docs.length;

      for (final doc in snapshot.docs) {
        final data = doc.data();
        final productName = data['name'] ?? 'Unknown';
        final imageUrl = data['imageUrl'] ?? '';

        if (imageUrl.isEmpty) {
          print('⚠️ Product "$productName" has no image');
          problemProducts.add('$productName (No image)');
          invalidImages++;
          continue;
        }

        // Try to fix the URL format
        final fixedUrl = fixCloudinaryUrl(imageUrl);

        // Validate the fixed URL
        final isValid = await validateImageUrl(fixedUrl);

        if (isValid) {
          validImages++;

          // Update the URL if it was fixed
          if (fixedUrl != imageUrl) {
            await _firestore.collection('products').doc(doc.id).update({
              'imageUrl': fixedUrl,
              'image_validation_status': 'valid',
              'image_validated_at': FieldValue.serverTimestamp(),
            });
            fixedImages++;
            print('🔧 Fixed image URL for "$productName": $fixedUrl');
          } else {
            // Mark as validated
            await _firestore.collection('products').doc(doc.id).update({
              'image_validation_status': 'valid',
              'image_validated_at': FieldValue.serverTimestamp(),
            });
          }
        } else {
          invalidImages++;
          problemProducts.add('$productName ($imageUrl)');

          // Mark as invalid
          await _firestore.collection('products').doc(doc.id).update({
            'image_validation_status': 'invalid',
            'image_validated_at': FieldValue.serverTimestamp(),
            'invalid_image_url': imageUrl,
          });

          print('❌ Invalid image for "$productName": $imageUrl');
        }

        // Small delay to avoid overwhelming the server
        await Future.delayed(const Duration(milliseconds: 100));
      }

      final results = {
        'total_products': totalProducts,
        'valid_images': validImages,
        'invalid_images': invalidImages,
        'fixed_images': fixedImages,
        'problem_products': problemProducts,
        'success_rate': totalProducts > 0
            ? (validImages / totalProducts * 100).round()
            : 0,
      };

      print('✅ Image validation completed:');
      print('   Total products: $totalProducts');
      print('   Valid images: $validImages');
      print('   Invalid images: $invalidImages');
      print('   Fixed images: $fixedImages');
      print('   Success rate: ${results['success_rate']}%');

      // Log results to Firestore
      await _firestore.collection('image_validation_logs').add({
        'timestamp': FieldValue.serverTimestamp(),
        'results': results,
      });

      return results;
    } catch (e) {
      print('❌ Error during image validation: $e');
      return {
        'error': e.toString(),
        'total_products': totalProducts,
        'valid_images': validImages,
        'invalid_images': invalidImages,
        'fixed_images': fixedImages,
      };
    }
  }

  /// Validate single product image
  Future<bool> validateProductImage(String productId) async {
    try {
      final doc = await _firestore.collection('products').doc(productId).get();

      if (!doc.exists) {
        print('❌ Product not found: $productId');
        return false;
      }

      final data = doc.data()!;
      final imageUrl = data['imageUrl'] ?? '';
      final productName = data['name'] ?? 'Unknown';

      if (imageUrl.isEmpty) {
        print('⚠️ Product "$productName" has no image');
        return false;
      }

      final fixedUrl = fixCloudinaryUrl(imageUrl);
      final isValid = await validateImageUrl(fixedUrl);

      if (isValid) {
        await _firestore.collection('products').doc(productId).update({
          'imageUrl': fixedUrl,
          'image_validation_status': 'valid',
          'image_validated_at': FieldValue.serverTimestamp(),
        });

        if (fixedUrl != imageUrl) {
          print('🔧 Fixed image URL for "$productName": $fixedUrl');
        } else {
          print('✅ Image URL validated for "$productName": $fixedUrl');
        }

        return true;
      } else {
        await _firestore.collection('products').doc(productId).update({
          'image_validation_status': 'invalid',
          'image_validated_at': FieldValue.serverTimestamp(),
          'invalid_image_url': imageUrl,
        });

        print('❌ Invalid image for "$productName": $imageUrl');
        return false;
      }
    } catch (e) {
      print('❌ Error validating product image: $e');
      return false;
    }
  }

  /// Get image validation statistics
  Future<Map<String, dynamic>> getValidationStatistics() async {
    try {
      // Get total products
      final totalSnapshot = await _firestore.collection('products').get();
      final totalProducts = totalSnapshot.docs.length;

      // Get valid images
      final validSnapshot = await _firestore
          .collection('products')
          .where('image_validation_status', isEqualTo: 'valid')
          .get();
      final validImages = validSnapshot.docs.length;

      // Get invalid images
      final invalidSnapshot = await _firestore
          .collection('products')
          .where('image_validation_status', isEqualTo: 'invalid')
          .get();
      final invalidImages = invalidSnapshot.docs.length;

      // Get unvalidated
      final unvalidated = totalProducts - validImages - invalidImages;

      // Get recent validation log
      final logsSnapshot = await _firestore
          .collection('image_validation_logs')
          .orderBy('timestamp', descending: true)
          .limit(1)
          .get();

      DateTime? lastValidation;
      if (logsSnapshot.docs.isNotEmpty) {
        final timestamp =
            logsSnapshot.docs.first.data()['timestamp'] as Timestamp?;
        lastValidation = timestamp?.toDate();
      }

      return {
        'total_products': totalProducts,
        'valid_images': validImages,
        'invalid_images': invalidImages,
        'unvalidated': unvalidated,
        'success_rate': totalProducts > 0
            ? (validImages / totalProducts * 100).round()
            : 0,
        'last_validation': lastValidation?.toIso8601String(),
      };
    } catch (e) {
      print('❌ Error getting validation statistics: $e');
      return {
        'error': e.toString(),
        'total_products': 0,
        'valid_images': 0,
        'invalid_images': 0,
        'unvalidated': 0,
        'success_rate': 0,
      };
    }
  }

  /// Fix common image URL issues
  String fixCommonImageIssues(String imageUrl) {
    if (imageUrl.isEmpty) return imageUrl;

    String fixed = imageUrl;

    // Remove extra spaces
    fixed = fixed.trim();

    // Fix double slashes (except after protocol)
    fixed = fixed.replaceAll(RegExp(r'(?<!:)//+'), '/');

    // Ensure HTTPS for Cloudinary URLs
    if (fixed.contains('cloudinary.com') && fixed.startsWith('http:')) {
      fixed = fixed.replaceFirst('http:', 'https:');
    }

    // Fix common Cloudinary URL patterns
    if (fixed.contains('cloudinary.com')) {
      // Ensure proper format
      if (!fixed.contains('/image/upload/')) {
        final parts = fixed.split('/');
        final cloudNameIndex = parts.indexWhere(
          (part) => part.contains('cloudinary.com'),
        );
        if (cloudNameIndex != -1 && cloudNameIndex + 1 < parts.length) {
          final cloudName = parts[cloudNameIndex].split('.')[0];
          final publicId = parts.sublist(cloudNameIndex + 1).join('/');
          fixed =
              'https://res.cloudinary.com/$cloudName/image/upload/$publicId';
        }
      }
    }

    return fixed;
  }

  /// Test image validation service
  Future<bool> testService() async {
    try {
      print('🧪 Testing Image Validation Service...');

      // Test with a known good Cloudinary URL
      final testUrl =
          'https://res.cloudinary.com/${CloudinaryConfig.cloudName}/image/upload/sample.jpg';
      final isValid = await validateImageUrl(testUrl);

      print('✅ Image Validation Service test ${isValid ? "passed" : "failed"}');
      return isValid;
    } catch (e) {
      print('❌ Image Validation Service test failed: $e');
      return false;
    }
  }

  /// Get products with image issues
  Future<List<Map<String, dynamic>>> getProductsWithImageIssues() async {
    try {
      final invalidSnapshot = await _firestore
          .collection('products')
          .where('image_validation_status', isEqualTo: 'invalid')
          .get();

      final noImageSnapshot = await _firestore
          .collection('products')
          .where('imageUrl', isEqualTo: '')
          .get();

      final issues = <Map<String, dynamic>>[];

      for (final doc in invalidSnapshot.docs) {
        final data = doc.data();
        issues.add({
          'id': doc.id,
          'name': data['name'] ?? 'Unknown',
          'issue': 'Invalid image URL',
          'image_url': data['imageUrl'] ?? '',
          'invalid_url': data['invalid_image_url'] ?? '',
        });
      }

      for (final doc in noImageSnapshot.docs) {
        final data = doc.data();
        issues.add({
          'id': doc.id,
          'name': data['name'] ?? 'Unknown',
          'issue': 'No image',
          'image_url': '',
        });
      }

      return issues;
    } catch (e) {
      print('❌ Error getting products with image issues: $e');
      return [];
    }
  }

  /// Auto-fix product images
  Future<Map<String, dynamic>> autoFixProductImages() async {
    print('🔧 Starting auto-fix for product images...');

    int fixedCount = 0;
    int unfixableCount = 0;
    final List<String> fixedProducts = [];
    final List<String> unfixableProducts = [];

    try {
      final issues = await getProductsWithImageIssues();

      for (final issue in issues) {
        final productId = issue['id'];
        final productName = issue['name'];
        final imageUrl = issue['image_url'] ?? '';

        if (imageUrl.isEmpty) {
          unfixableCount++;
          unfixableProducts.add('$productName (No image provided)');
          continue;
        }

        final fixedUrl = fixCommonImageIssues(imageUrl);
        final isValid = await validateImageUrl(fixedUrl);

        if (isValid && fixedUrl != imageUrl) {
          await _firestore.collection('products').doc(productId).update({
            'imageUrl': fixedUrl,
            'image_validation_status': 'valid',
            'image_validated_at': FieldValue.serverTimestamp(),
            'auto_fixed': true,
            'original_url': imageUrl,
          });

          fixedCount++;
          fixedProducts.add('$productName: $fixedUrl');
          print('🔧 Auto-fixed: $productName');
        } else {
          unfixableCount++;
          unfixableProducts.add('$productName ($imageUrl)');
        }

        await Future.delayed(const Duration(milliseconds: 100));
      }

      final results = {
        'fixed_count': fixedCount,
        'unfixable_count': unfixableCount,
        'fixed_products': fixedProducts,
        'unfixable_products': unfixableProducts,
      };

      print('✅ Auto-fix completed:');
      print('   Fixed: $fixedCount');
      print('   Unfixable: $unfixableCount');

      return results;
    } catch (e) {
      print('❌ Error during auto-fix: $e');
      return {
        'error': e.toString(),
        'fixed_count': fixedCount,
        'unfixable_count': unfixableCount,
      };
    }
  }
}
