import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../firebase_options.dart';

// Standalone script to list all images in Firestore
// Run this with: flutter run lib/tools/list_images.dart

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  print('\n🖼️ ========================================');
  print('📋 DAILY MILK ADMIN - ALL IMAGES IN FIRESTORE');
  print('========================================\n');

  final imageListTool = ImageListTool();
  await imageListTool.listAllImages();

  print('\n✅ Done! You can now copy these names for easy reference.');
  print('========================================\n');
}

class ImageListTool {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> listAllImages() async {
    try {
      int totalCount = 0;

      // 1. Cloudinary Images
      print('📁 CLOUDINARY STORAGE IMAGES:');
      print('─' * 40);
      final cloudinaryImages = await _getCloudinaryImages();
      if (cloudinaryImages.isNotEmpty) {
        for (int i = 0; i < cloudinaryImages.length; i++) {
          final image = cloudinaryImages[i];
          final filename = image['cloudinary']?['original_filename'] ?? 'Unknown';
          final folder = image['folder'] ?? 'No folder';
          final uploadedAt = image['uploadedAt'] as Timestamp?;
          final dateStr = uploadedAt != null
              ? uploadedAt.toDate().toString().substring(0, 16)
              : 'Unknown date';

          print('${i + 1}. $filename');
          print('   📁 Folder: $folder');
          print('   📅 Uploaded: $dateStr');
          print('   🔗 ${image['secureUrl'] ?? 'No URL'}');
          print('');
        }
        totalCount += cloudinaryImages.length;
      } else {
        print('   ❌ No images found in Cloudinary storage');
        print('');
      }

      // 2. Product Images
      print('🥛 PRODUCT IMAGES:');
      print('─' * 40);
      final productImages = await _getProductImages();
      if (productImages.isNotEmpty) {
        for (int i = 0; i < productImages.length; i++) {
          final product = productImages[i];
          print('${i + 1}. ${product['name']} (Product ID: ${product['id']})');
          print('   💰 Price: \$${product['price'] ?? 'N/A'}');
          print('   📝 Status: ${product['productStatus'] ?? 'N/A'}');
          print('   🔗 ${product['imageUrl']}');
          print('');
        }
        totalCount += productImages.length;
      } else {
        print('   ❌ No product images found');
        print('');
      }

      // 3. Category Images
      print('📂 CATEGORY IMAGES:');
      print('─' * 40);
      final categoryImages = await _getCategoryImages();
      if (categoryImages.isNotEmpty) {
        for (int i = 0; i < categoryImages.length; i++) {
          final category = categoryImages[i];
          print('${i + 1}. ${category['name']} (Category ID: ${category['id']})');
          print('   📝 Status: ${category['status'] ?? 'N/A'}');
          print('   🔗 ${category['imageUrl']}');
          print('');
        }
        totalCount += categoryImages.length;
      } else {
        print('   ❌ No category images found');
        print('');
      }

      // 4. Subcategory Images
      print('📋 SUBCATEGORY IMAGES:');
      print('─' * 40);
      final subcategoryImages = await _getSubcategoryImages();
      if (subcategoryImages.isNotEmpty) {
        for (int i = 0; i < subcategoryImages.length; i++) {
          final subcategory = subcategoryImages[i];
          print('${i + 1}. ${subcategory['name']} (Subcategory ID: ${subcategory['id']})');
          print('   📂 Category: ${subcategory['categoryName'] ?? 'N/A'}');
          print('   📝 Status: ${subcategory['status'] ?? 'N/A'}');
          print('   🔗 ${subcategory['imageUrl']}');
          print('');
        }
        totalCount += subcategoryImages.length;
      } else {
        print('   ❌ No subcategory images found');
        print('');
      }

      // 5. Banner Images
      print('🎯 BANNER IMAGES:');
      print('─' * 40);
      final bannerImages = await _getBannerImages();
      if (bannerImages.isNotEmpty) {
        for (int i = 0; i < bannerImages.length; i++) {
          final banner = bannerImages[i];
          final title = banner['title'] ?? banner['name'] ?? 'Untitled';
          print('${i + 1}. $title (Banner ID: ${banner['id']})');
          print('   📝 Status: ${banner['status'] ?? 'N/A'}');
          print('   🔗 ${banner['imageUrl']}');
          print('');
        }
        totalCount += bannerImages.length;
      } else {
        print('   ❌ No banner images found');
        print('');
      }

      // 6. User Profile Images
      print('👤 USER PROFILE IMAGES:');
      print('─' * 40);
      final userImages = await _getUserImages();
      if (userImages.isNotEmpty) {
        for (int i = 0; i < userImages.length; i++) {
          final user = userImages[i];
          final name = user['name'] ?? user['email'] ?? 'Unknown User';
          print('${i + 1}. $name (User ID: ${user['id']})');
          print('   📧 Email: ${user['email'] ?? 'N/A'}');
          print('   🔗 ${user['profileImageUrl']}');
          print('');
        }
        totalCount += userImages.length;
      } else {
        print('   ❌ No user profile images found');
        print('');
      }

      // Summary
      print('📊 SUMMARY:');
      print('─' * 40);
      print('Total Images Found: $totalCount');
      print('├─ 🗄️  Cloudinary Storage: ${cloudinaryImages.length}');
      print('├─ 🥛 Products: ${productImages.length}');
      print('├─ 📂 Categories: ${categoryImages.length}');
      print('├─ 📋 Subcategories: ${subcategoryImages.length}');
      print('├─ 🎯 Banners: ${bannerImages.length}');
      print('└─ 👤 Users: ${userImages.length}');

      // Quick copy list
      print('\n📝 QUICK COPY LIST (Names Only):');
      print('─' * 40);

      int nameIndex = 1;

      for (final image in cloudinaryImages) {
        final filename = image['cloudinary']?['original_filename'] ?? 'Unknown';
        print('$nameIndex. $filename');
        nameIndex++;
      }

      for (final product in productImages) {
        print('$nameIndex. ${product['name']} (Product)');
        nameIndex++;
      }

      for (final category in categoryImages) {
        print('$nameIndex. ${category['name']} (Category)');
        nameIndex++;
      }

      for (final subcategory in subcategoryImages) {
        print('$nameIndex. ${subcategory['name']} (Subcategory)');
        nameIndex++;
      }

      for (final banner in bannerImages) {
        final title = banner['title'] ?? banner['name'] ?? 'Untitled';
        print('$nameIndex. $title (Banner)');
        nameIndex++;
      }

      for (final user in userImages) {
        final name = user['name'] ?? user['email'] ?? 'Unknown';
        print('$nameIndex. $name (User)');
        nameIndex++;
      }

    } catch (e) {
      print('❌ Error listing images: $e');
    }
  }

  Future<List<Map<String, dynamic>>> _getCloudinaryImages() async {
    try {
      final snapshot = await _firestore
          .collection('cloudinary_images')
          .where('isActive', isEqualTo: true)
          .orderBy('uploadedAt', descending: true)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      print('⚠️ Error fetching cloudinary images: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> _getProductImages() async {
    try {
      final snapshot = await _firestore.collection('products').get();
      return snapshot.docs
          .where((doc) {
            final data = doc.data();
            return data['imageUrl'] != null && data['imageUrl'].toString().isNotEmpty;
          })
          .map((doc) {
            final data = doc.data();
            data['id'] = doc.id;
            return data;
          })
          .toList();
    } catch (e) {
      print('⚠️ Error fetching product images: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> _getCategoryImages() async {
    try {
      final snapshot = await _firestore.collection('categories').get();
      return snapshot.docs
          .where((doc) {
            final data = doc.data();
            return data['imageUrl'] != null && data['imageUrl'].toString().isNotEmpty;
          })
          .map((doc) {
            final data = doc.data();
            data['id'] = doc.id;
            return data;
          })
          .toList();
    } catch (e) {
      print('⚠️ Error fetching category images: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> _getSubcategoryImages() async {
    try {
      final snapshot = await _firestore.collection('subcategories').get();
      return snapshot.docs
          .where((doc) {
            final data = doc.data();
            return data['imageUrl'] != null && data['imageUrl'].toString().isNotEmpty;
          })
          .map((doc) {
            final data = doc.data();
            data['id'] = doc.id;
            return data;
          })
          .toList();
    } catch (e) {
      print('⚠️ Error fetching subcategory images: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> _getBannerImages() async {
    try {
      final snapshot = await _firestore.collection('banners').get();
      return snapshot.docs
          .where((doc) {
            final data = doc.data();
            return data['imageUrl'] != null && data['imageUrl'].toString().isNotEmpty;
          })
          .map((doc) {
            final data = doc.data();
            data['id'] = doc.id;
            return data;
          })
          .toList();
    } catch (e) {
      print('⚠️ Error fetching banner images: $e');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> _getUserImages() async {
    try {
      final snapshot = await _firestore.collection('users').get();
      return snapshot.docs
          .where((doc) {
            final data = doc.data();
            return data['profileImageUrl'] != null && data['profileImageUrl'].toString().isNotEmpty;
          })
          .map((doc) {
            final data = doc.data();
            data['id'] = doc.id;
            return data;
          })
          .toList();
    } catch (e) {
      print('⚠️ Error fetching user images: $e');
      return [];
    }
  }
}
