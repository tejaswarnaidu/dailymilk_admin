import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';
import '../config/cloudinary_config.dart';

class CloudinaryFirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Upload image to Cloudinary and store metadata in Firestore
  Future<Map<String, dynamic>?> uploadImageWithMetadata({
    required Uint8List imageBytes,
    required String fileName,
    required String folder,
    String? documentId,
    String? collectionName,
    Map<String, dynamic>? additionalData,
  }) async {
    try {
      // Validate input
      if (imageBytes.isEmpty) {
        print('❌ CloudinaryFirestore: Image bytes are empty');
        return null;
      }

      if (fileName.isEmpty) {
        fileName = 'image_${DateTime.now().millisecondsSinceEpoch}.jpg';
      }

      print('📤 CloudinaryFirestore: Uploading image - $fileName (${imageBytes.length} bytes) to folder: $folder');

      // Upload to Cloudinary
      final imageData = await _uploadToCloudinary(imageBytes, fileName, folder);

      if (imageData == null) {
        print('❌ CloudinaryFirestore: Failed to upload to Cloudinary');
        return null;
      }

      // Store metadata in Firestore
      await _storeImageMetadata(imageData, collectionName, documentId, additionalData);

      print('✅ CloudinaryFirestore: Image uploaded and metadata stored successfully');
      return imageData;

    } catch (e) {
      print('❌ CloudinaryFirestore: Error in uploadImageWithMetadata - $e');
      return null;
    }
  }

  // Private method to upload to Cloudinary
  Future<Map<String, dynamic>?> _uploadToCloudinary(Uint8List imageBytes, String fileName, String folder) async {
    try {
      final url = Uri.parse('https://api.cloudinary.com/v1_1/${CloudinaryConfig.cloudName}/image/upload');
      final request = http.MultipartRequest('POST', url);

      // Generate unique public ID
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final publicId = '$folder/${fileName.split('.').first}_$timestamp';

      // Set upload parameters
      request.fields['upload_preset'] = CloudinaryConfig.uploadPreset;
      request.fields['folder'] = folder;
      request.fields['public_id'] = publicId;

      // Add the image file
      request.files.add(
        http.MultipartFile.fromBytes(
          'file',
          imageBytes,
          filename: fileName,
        ),
      );

      // Send request
      final response = await request.send();
      final respStr = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        final data = jsonDecode(respStr);

        return {
          'secure_url': data['secure_url'],
          'public_id': data['public_id'],
          'asset_id': data['asset_id'],
          'version': data['version'],
          'format': data['format'],
          'resource_type': data['resource_type'],
          'width': data['width'],
          'height': data['height'],
          'bytes': data['bytes'],
          'created_at': data['created_at'],
          'folder': folder,
          'original_filename': fileName,
        };
      } else {
        print('❌ Cloudinary upload failed with status ${response.statusCode}');
        print('📝 Response: $respStr');
        return null;
      }
    } catch (e) {
      print('❌ Error uploading to Cloudinary: $e');
      return null;
    }
  }

  // Private method to store metadata in Firestore
  Future<void> _storeImageMetadata(
    Map<String, dynamic> imageData,
    String? collectionName,
    String? documentId,
    Map<String, dynamic>? additionalData,
  ) async {
    try {
      final metadata = {
        'cloudinary': imageData,
        'uploadedAt': FieldValue.serverTimestamp(),
        'isActive': true,
        'folder': imageData['folder'],
        'publicId': imageData['public_id'],
        'secureUrl': imageData['secure_url'],
        ...?additionalData,
      };

      // Store in general images collection
      await _firestore
          .collection('cloudinary_images')
          .doc(imageData['public_id'])
          .set(metadata);

      // Store in specific collection if provided
      if (collectionName != null && documentId != null) {
        await _firestore
            .collection(collectionName)
            .doc(documentId)
            .update({
          'imageUrl': imageData['secure_url'],
          'imageMetadata': metadata,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }

      print('✅ Image metadata stored in Firestore');
    } catch (e) {
      print('⚠️ Warning: Could not store image metadata: $e');
      // Don't throw error here, as the main upload was successful
    }
  }

  // Upload product image
  Future<String?> uploadProductImage(Uint8List imageBytes, String fileName, String productId) async {
    final result = await uploadImageWithMetadata(
      imageBytes: imageBytes,
      fileName: fileName,
      folder: CloudinaryConfig.productImagesFolder,
      collectionName: 'products',
      documentId: productId,
      additionalData: {
        'type': 'product_image',
        'productId': productId,
      },
    );

    return result?['secure_url'];
  }

  // Upload category image
  Future<String?> uploadCategoryImage(Uint8List imageBytes, String fileName, String categoryId) async {
    final result = await uploadImageWithMetadata(
      imageBytes: imageBytes,
      fileName: fileName,
      folder: CloudinaryConfig.categoryImagesFolder,
      collectionName: 'categories',
      documentId: categoryId,
      additionalData: {
        'type': 'category_image',
        'categoryId': categoryId,
      },
    );

    return result?['secure_url'];
  }

  // Upload banner image
  Future<String?> uploadBannerImage(Uint8List imageBytes, String fileName, String bannerId) async {
    final result = await uploadImageWithMetadata(
      imageBytes: imageBytes,
      fileName: fileName,
      folder: CloudinaryConfig.bannerImagesFolder,
      collectionName: 'banners',
      documentId: bannerId,
      additionalData: {
        'type': 'banner_image',
        'bannerId': bannerId,
      },
    );

    return result?['secure_url'];
  }

  // Upload user profile image
  Future<String?> uploadUserProfileImage(Uint8List imageBytes, String fileName, String userId) async {
    final result = await uploadImageWithMetadata(
      imageBytes: imageBytes,
      fileName: fileName,
      folder: CloudinaryConfig.userProfileFolder,
      collectionName: 'users',
      documentId: userId,
      additionalData: {
        'type': 'profile_image',
        'userId': userId,
      },
    );

    return result?['secure_url'];
  }

  // Get transformed image URLs
  String getThumbnailUrl(String originalUrl) {
    return _getTransformedUrl(originalUrl, CloudinaryConfig.transformations['thumbnail']!);
  }

  String getMediumUrl(String originalUrl) {
    return _getTransformedUrl(originalUrl, CloudinaryConfig.transformations['medium']!);
  }

  String getLargeUrl(String originalUrl) {
    return _getTransformedUrl(originalUrl, CloudinaryConfig.transformations['large']!);
  }

  String _getTransformedUrl(String originalUrl, String transformation) {
    if (!originalUrl.contains('cloudinary.com')) return originalUrl;

    final uri = Uri.parse(originalUrl);
    final pathSegments = uri.pathSegments;

    if (pathSegments.length < 4) return originalUrl;

    // Extract public ID from URL
    final publicIdWithExtension = pathSegments.sublist(3).join('/');

    return 'https://res.cloudinary.com/${CloudinaryConfig.cloudName}/image/upload/$transformation/$publicIdWithExtension';
  }

  // Delete image from Cloudinary and update Firestore
  Future<bool> deleteImage(String publicId) async {
    try {
      // For now, just mark as inactive in Firestore
      // Actual deletion from Cloudinary requires signed requests
      await _firestore.collection('cloudinary_images').doc(publicId).update({
        'isActive': false,
        'deletedAt': FieldValue.serverTimestamp(),
      });

      print('✅ Image marked as deleted in Firestore: $publicId');
      return true;
    } catch (e) {
      print('❌ Error marking image as deleted: $e');
      return false;
    }
  }

  // Get all active images from Firestore
  Stream<List<Map<String, dynamic>>> getActiveImages({String? folder}) {
    Query query = _firestore
        .collection('cloudinary_images')
        .where('isActive', isEqualTo: true);

    if (folder != null) {
      query = query.where('folder', isEqualTo: folder);
    }

    return query.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return data;
      }).toList();
    });
  }

  // Test connection to both Cloudinary and Firestore
  Future<Map<String, bool>> testConnection() async {
    try {
      // Test Firestore connection
      bool firestoreConnected = false;
      try {
        await _firestore.collection('test').limit(1).get();
        firestoreConnected = true;
        print('✅ Firestore connection successful');
      } catch (e) {
        print('❌ Firestore connection failed: $e');
      }

      // Test Cloudinary connection with a small test upload
      bool cloudinaryConnected = false;
      try {
        // Create a 1x1 pixel test image
        final testBytes = Uint8List.fromList([
          0xFF, 0xD8, 0xFF, 0xE0, 0x00, 0x10, 0x4A, 0x46, 0x49, 0x46, // JPEG header
        ]);

        final testResult = await _uploadToCloudinary(
          testBytes,
          'connection_test.jpg',
          'test'
        );

        if (testResult != null) {
          cloudinaryConnected = true;
          print('✅ Cloudinary connection successful');

          // Clean up test image
          await deleteImage(testResult['public_id']);
        }
      } catch (e) {
        print('❌ Cloudinary connection failed: $e');
      }

      return {
        'firestore': firestoreConnected,
        'cloudinary': cloudinaryConnected,
      };
    } catch (e) {
      print('❌ Error testing connections: $e');
      return {
        'firestore': false,
        'cloudinary': false,
      };
    }
  }

  // Initialize the service and verify connections
  Future<bool> initialize() async {
    try {
      print('🚀 Initializing CloudinaryFirestoreService...');

      final connectionStatus = await testConnection();

      if (connectionStatus['firestore'] == true && connectionStatus['cloudinary'] == true) {
        print('✅ CloudinaryFirestoreService initialized successfully!');
        print('✅ Firestore: Connected');
        print('✅ Cloudinary: Connected');

        // Create indexes if they don't exist
        await _createFirestoreIndexes();

        return true;
      } else {
        print('❌ CloudinaryFirestoreService initialization failed:');
        print('   Firestore: ${connectionStatus['firestore'] == true ? "Connected" : "Failed"}');
        print('   Cloudinary: ${connectionStatus['cloudinary'] == true ? "Connected" : "Failed"}');
        return false;
      }
    } catch (e) {
      print('❌ Error initializing CloudinaryFirestoreService: $e');
      return false;
    }
  }

  // Create necessary Firestore indexes and collections
  Future<void> _createFirestoreIndexes() async {
    try {
      // Ensure the cloudinary_images collection exists with proper structure
      final docRef = _firestore.collection('cloudinary_images').doc('_schema');
      await docRef.set({
        'schema_version': '1.0',
        'created_at': FieldValue.serverTimestamp(),
        'fields': {
          'publicId': 'string',
          'secureUrl': 'string',
          'folder': 'string',
          'isActive': 'boolean',
          'uploadedAt': 'timestamp',
          'type': 'string',
        },
      });

      print('✅ Firestore schema initialized');
    } catch (e) {
      print('⚠️ Warning: Could not create Firestore schema: $e');
    }
  }
}
