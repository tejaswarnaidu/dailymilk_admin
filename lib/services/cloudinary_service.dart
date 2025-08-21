import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';

class CloudinaryService {
  // TODO: Move these to environment variables for production
  final String cloudName = 'dijo2oheu';
  final String apiKey = '762252672757543';
  final String apiSecret = '2v0c47pkYW5YxrBMSJ7Tf91AFCs';
  final String uploadPreset = 'teja_dailymilk';

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Upload image to Cloudinary with folder organization
  Future<String?> uploadImage(Uint8List imageBytes, String fileName, {String folder = 'dailymilk/general'}) async {
    try {
      // Validate input
      if (imageBytes.isEmpty) {
        print('❌ Cloudinary: Image bytes are empty');
        return null;
      }

      if (fileName.isEmpty) {
        fileName = 'image_${DateTime.now().millisecondsSinceEpoch}.jpg';
      }

      print('📤 Cloudinary: Uploading image - ${fileName} (${imageBytes.length} bytes) to folder: $folder');

      final url = Uri.parse('https://api.cloudinary.com/v1_1/$cloudName/image/upload');
      final request = http.MultipartRequest('POST', url);

      request.fields['upload_preset'] = uploadPreset;
      request.fields['folder'] = folder;
      request.fields['public_id'] = '${folder}/${fileName.split('.').first}_${DateTime.now().millisecondsSinceEpoch}';

      request.files.add(
        http.MultipartFile.fromBytes(
          'file',
          imageBytes,
          filename: fileName,
        ),
      );

      final response = await request.send();
      final respStr = await response.stream.bytesToString();

      if (response.statusCode == 200) {
        final data = jsonDecode(respStr);
        final imageUrl = data['secure_url'] as String?;
        final publicId = data['public_id'] as String?;

        if (imageUrl != null && imageUrl.isNotEmpty) {
          print('✅ Cloudinary: Upload successful - $imageUrl');

          // Store image metadata in Firestore for tracking
          await _storeImageMetadata(publicId, imageUrl, fileName, folder);

          return imageUrl;
        } else {
          print('❌ Cloudinary: No URL in response');
          return null;
        }
      } else {
        print('❌ Cloudinary: Upload failed with status ${response.statusCode}');
        print('📝 Response body: $respStr');
        return null;
      }
    } catch (e) {
      print('❌ Cloudinary: Upload error - $e');
      return null;
    }
  }

  // Upload product image with specific folder structure
  Future<String?> uploadProductImage(Uint8List imageBytes, String fileName, String productId) async {
    return uploadImage(imageBytes, fileName, folder: 'dailymilk/products');
  }

  // Upload category image
  Future<String?> uploadCategoryImage(Uint8List imageBytes, String fileName, String categoryId) async {
    return uploadImage(imageBytes, fileName, folder: 'dailymilk/categories');
  }

  // Upload banner image
  Future<String?> uploadBannerImage(Uint8List imageBytes, String fileName) async {
    return uploadImage(imageBytes, fileName, folder: 'dailymilk/banners');
  }

  // Store image metadata in Firestore for tracking and management
  Future<void> _storeImageMetadata(String? publicId, String imageUrl, String fileName, String folder) async {
    try {
      if (publicId != null) {
        await _firestore.collection('cloudinary_images').doc(publicId).set({
          'publicId': publicId,
          'imageUrl': imageUrl,
          'fileName': fileName,
          'folder': folder,
          'uploadedAt': FieldValue.serverTimestamp(),
          'isActive': true,
        });
        print('✅ Image metadata stored in Firestore');
      }
    } catch (e) {
      print('⚠️ Warning: Could not store image metadata: $e');
      // Don't throw error here, as the main upload was successful
    }
  }

  // Get transformed image URL with Cloudinary transformations
  String getTransformedUrl(String imageUrl, {String? transformation}) {
    if (transformation == null) return imageUrl;

    // Extract public ID from URL
    final uri = Uri.parse(imageUrl);
    final pathSegments = uri.pathSegments;

    if (pathSegments.length < 3) return imageUrl;

    final publicIdWithExtension = pathSegments.sublist(3).join('/');

    return 'https://res.cloudinary.com/$cloudName/image/upload/$transformation/$publicIdWithExtension';
  }

  // Common transformation presets
  String getThumbnailUrl(String imageUrl) => getTransformedUrl(imageUrl, transformation: 'c_fill,w_150,h_150,q_auto');
  String getMediumUrl(String imageUrl) => getTransformedUrl(imageUrl, transformation: 'c_fill,w_400,h_400,q_auto');
  String getLargeUrl(String imageUrl) => getTransformedUrl(imageUrl, transformation: 'c_fill,w_800,h_800,q_auto');

  // Delete image from Cloudinary (for cleanup)
  Future<bool> deleteImage(String publicId) async {
    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch ~/ 1000;
      final stringToSign = 'public_id=$publicId&timestamp=$timestamp$apiSecret';

      // Note: You'll need to implement signature generation for delete operations
      // This is a simplified version - in production, implement proper signature

      final url = Uri.parse('https://api.cloudinary.com/v1_1/$cloudName/image/destroy');
      final response = await http.post(
        url,
        body: {
          'public_id': publicId,
          'api_key': apiKey,
          'timestamp': timestamp.toString(),
          // 'signature': signature, // Implement signature generation
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['result'] == 'ok') {
          // Update Firestore metadata
          await _firestore.collection('cloudinary_images').doc(publicId).update({
            'isActive': false,
            'deletedAt': FieldValue.serverTimestamp(),
          });
          print('✅ Image deleted from Cloudinary: $publicId');
          return true;
        }
      }

      print('❌ Failed to delete image from Cloudinary: ${response.body}');
      return false;
    } catch (e) {
      print('❌ Error deleting image from Cloudinary: $e');
      return false;
    }
  }
}
