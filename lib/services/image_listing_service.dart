import 'package:cloud_firestore/cloud_firestore.dart';

class ImageListingService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get all images from Cloudinary collection
  Future<List<Map<String, dynamic>>> getAllCloudinaryImages() async {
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
      print('Error fetching cloudinary images: $e');
      return [];
    }
  }

  // Get images from products collection
  Future<List<Map<String, dynamic>>> getProductImages() async {
    try {
      final snapshot = await _firestore.collection('products').get();

      List<Map<String, dynamic>> images = [];
      for (final doc in snapshot.docs) {
        final data = doc.data();
        if (data['imageUrl'] != null && data['imageUrl'].toString().isNotEmpty) {
          images.add({
            'id': doc.id,
            'name': data['name'] ?? 'Unknown Product',
            'imageUrl': data['imageUrl'],
            'type': 'product',
            'collection': 'products',
          });
        }
      }
      return images;
    } catch (e) {
      print('Error fetching product images: $e');
      return [];
    }
  }

  // Get images from categories collection
  Future<List<Map<String, dynamic>>> getCategoryImages() async {
    try {
      final snapshot = await _firestore.collection('categories').get();

      List<Map<String, dynamic>> images = [];
      for (final doc in snapshot.docs) {
        final data = doc.data();
        if (data['imageUrl'] != null && data['imageUrl'].toString().isNotEmpty) {
          images.add({
            'id': doc.id,
            'name': data['name'] ?? 'Unknown Category',
            'imageUrl': data['imageUrl'],
            'type': 'category',
            'collection': 'categories',
          });
        }
      }
      return images;
    } catch (e) {
      print('Error fetching category images: $e');
      return [];
    }
  }

  // Get images from subcategories collection
  Future<List<Map<String, dynamic>>> getSubcategoryImages() async {
    try {
      final snapshot = await _firestore.collection('subcategories').get();

      List<Map<String, dynamic>> images = [];
      for (final doc in snapshot.docs) {
        final data = doc.data();
        if (data['imageUrl'] != null && data['imageUrl'].toString().isNotEmpty) {
          images.add({
            'id': doc.id,
            'name': data['name'] ?? 'Unknown Subcategory',
            'imageUrl': data['imageUrl'],
            'type': 'subcategory',
            'collection': 'subcategories',
          });
        }
      }
      return images;
    } catch (e) {
      print('Error fetching subcategory images: $e');
      return [];
    }
  }

  // Get images from banners collection
  Future<List<Map<String, dynamic>>> getBannerImages() async {
    try {
      final snapshot = await _firestore.collection('banners').get();

      List<Map<String, dynamic>> images = [];
      for (final doc in snapshot.docs) {
        final data = doc.data();
        if (data['imageUrl'] != null && data['imageUrl'].toString().isNotEmpty) {
          images.add({
            'id': doc.id,
            'name': data['title'] ?? data['name'] ?? 'Unknown Banner',
            'imageUrl': data['imageUrl'],
            'type': 'banner',
            'collection': 'banners',
          });
        }
      }
      return images;
    } catch (e) {
      print('Error fetching banner images: $e');
      return [];
    }
  }

  // Get images from users collection
  Future<List<Map<String, dynamic>>> getUserImages() async {
    try {
      final snapshot = await _firestore.collection('users').get();

      List<Map<String, dynamic>> images = [];
      for (final doc in snapshot.docs) {
        final data = doc.data();
        if (data['profileImageUrl'] != null && data['profileImageUrl'].toString().isNotEmpty) {
          images.add({
            'id': doc.id,
            'name': data['name'] ?? data['email'] ?? 'Unknown User',
            'imageUrl': data['profileImageUrl'],
            'type': 'user_profile',
            'collection': 'users',
          });
        }
      }
      return images;
    } catch (e) {
      print('Error fetching user images: $e');
      return [];
    }
  }

  // Get all images from all collections
  Future<Map<String, List<Map<String, dynamic>>>> getAllImages() async {
    try {
      final results = await Future.wait([
        getAllCloudinaryImages(),
        getProductImages(),
        getCategoryImages(),
        getSubcategoryImages(),
        getBannerImages(),
        getUserImages(),
      ]);

      return {
        'cloudinary': results[0],
        'products': results[1],
        'categories': results[2],
        'subcategories': results[3],
        'banners': results[4],
        'users': results[5],
      };
    } catch (e) {
      print('Error fetching all images: $e');
      return {
        'cloudinary': [],
        'products': [],
        'categories': [],
        'subcategories': [],
        'banners': [],
        'users': [],
      };
    }
  }

  // Get just the image names and URLs for easy copying
  Future<List<Map<String, String>>> getImageNamesList() async {
    try {
      final allImages = await getAllImages();
      List<Map<String, String>> namesList = [];

      // Add Cloudinary images
      for (final image in allImages['cloudinary']!) {
        final filename = image['cloudinary']?['original_filename'] ?? 'Unknown';
        final url = image['secureUrl'] ?? '';
        final publicId = image['publicId'] ?? '';

        namesList.add({
          'name': filename,
          'url': url,
          'publicId': publicId,
          'source': 'Cloudinary Storage',
          'folder': image['folder'] ?? '',
        });
      }

      // Add Product images
      for (final image in allImages['products']!) {
        namesList.add({
          'name': image['name'],
          'url': image['imageUrl'],
          'publicId': _extractPublicIdFromUrl(image['imageUrl']),
          'source': 'Product (${image['id']})',
          'folder': 'products',
        });
      }

      // Add Category images
      for (final image in allImages['categories']!) {
        namesList.add({
          'name': image['name'],
          'url': image['imageUrl'],
          'publicId': _extractPublicIdFromUrl(image['imageUrl']),
          'source': 'Category (${image['id']})',
          'folder': 'categories',
        });
      }

      // Add Subcategory images
      for (final image in allImages['subcategories']!) {
        namesList.add({
          'name': image['name'],
          'url': image['imageUrl'],
          'publicId': _extractPublicIdFromUrl(image['imageUrl']),
          'source': 'Subcategory (${image['id']})',
          'folder': 'subcategories',
        });
      }

      // Add Banner images
      for (final image in allImages['banners']!) {
        namesList.add({
          'name': image['name'],
          'url': image['imageUrl'],
          'publicId': _extractPublicIdFromUrl(image['imageUrl']),
          'source': 'Banner (${image['id']})',
          'folder': 'banners',
        });
      }

      // Add User images
      for (final image in allImages['users']!) {
        namesList.add({
          'name': image['name'],
          'url': image['imageUrl'],
          'publicId': _extractPublicIdFromUrl(image['imageUrl']),
          'source': 'User Profile (${image['id']})',
          'folder': 'users',
        });
      }

      return namesList;
    } catch (e) {
      print('Error getting images names list: $e');
      return [];
    }
  }

  // Extract public ID from Cloudinary URL
  String _extractPublicIdFromUrl(String url) {
    try {
      if (!url.contains('cloudinary.com')) return '';

      final uri = Uri.parse(url);
      final pathSegments = uri.pathSegments;

      if (pathSegments.length < 4) return '';

      // Remove the file extension
      final publicIdWithExtension = pathSegments.sublist(3).join('/');
      final lastDotIndex = publicIdWithExtension.lastIndexOf('.');

      if (lastDotIndex != -1) {
        return publicIdWithExtension.substring(0, lastDotIndex);
      }

      return publicIdWithExtension;
    } catch (e) {
      print('Error extracting public ID from URL: $e');
      return '';
    }
  }

  // Search images by name across all collections
  Future<List<Map<String, dynamic>>> searchImagesByName(String searchQuery) async {
    if (searchQuery.isEmpty) return [];

    try {
      final allImages = await getAllImages();
      List<Map<String, dynamic>> searchResults = [];

      final query = searchQuery.toLowerCase();

      // Search in all collections
      allImages.forEach((collectionName, images) {
        for (final image in images) {
          String name = '';

          if (collectionName == 'cloudinary') {
            name = image['cloudinary']?['original_filename'] ?? '';
          } else {
            name = image['name'] ?? '';
          }

          if (name.toLowerCase().contains(query)) {
            image['searchSource'] = collectionName;
            searchResults.add(image);
          }
        }
      });

      return searchResults;
    } catch (e) {
      print('Error searching images: $e');
      return [];
    }
  }

  // Get statistics about images
  Future<Map<String, dynamic>> getImageStatistics() async {
    try {
      final allImages = await getAllImages();

      int totalImages = 0;
      int totalSize = 0;
      Map<String, int> collectionCounts = {};

      allImages.forEach((collectionName, images) {
        totalImages += images.length;
        collectionCounts[collectionName] = images.length;

        // Calculate size for cloudinary images
        if (collectionName == 'cloudinary') {
          for (final image in images) {
            final bytes = image['cloudinary']?['bytes'] ?? 0;
            totalSize += bytes as int;
          }
        }
      });

      return {
        'totalImages': totalImages,
        'totalSizeMB': (totalSize / 1024 / 1024).toStringAsFixed(2),
        'collectionCounts': collectionCounts,
        'collections': allImages.keys.toList(),
      };
    } catch (e) {
      print('Error getting image statistics: $e');
      return {
        'totalImages': 0,
        'totalSizeMB': '0.00',
        'collectionCounts': {},
        'collections': [],
      };
    }
  }
}
