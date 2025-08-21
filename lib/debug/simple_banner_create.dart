import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/cloudinary_service.dart';

class SimpleBannerCreate {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final CloudinaryService _cloudinaryService = CloudinaryService();

  static Future<String?> createBanner({
    required String title,
    required String description,
    required String category,
    required Uint8List imageBytes,
    required String fileName,
    String type = 'promotional',
  }) async {
    try {
      print('🚀 Creating banner: $title');

      // Step 1: Upload image to Cloudinary
      print('📤 Uploading image to Cloudinary...');
      final imageUrl = await _cloudinaryService.uploadBannerImage(imageBytes, fileName);
      
      if (imageUrl == null || imageUrl.isEmpty) {
        throw Exception('Failed to upload image to Cloudinary');
      }
      
      print('✅ Image uploaded: $imageUrl');

      // Step 2: Create banner data
      final bannerData = {
        'title': title,
        'description': description,
        'category': category,
        'type': type,
        'imageUrl': imageUrl,
        'status': 'active',
        'priority': 0,
        'isActive': true,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      // Step 3: Save to Firebase
      print('💾 Saving banner to Firebase...');
      final docRef = await _firestore.collection('banners').add(bannerData);
      
      print('✅ Banner saved with ID: ${docRef.id}');
      
      // Step 4: Verify save
      final savedDoc = await docRef.get();
      if (savedDoc.exists) {
        print('✅ Banner verified in Firebase');
        return docRef.id;
      } else {
        throw Exception('Banner not found after saving');
      }
      
    } catch (e) {
      print('❌ Error creating banner: $e');
      return null;
    }
  }
  
  static Future<List<Map<String, dynamic>>> getAllBanners() async {
    try {
      print('📋 Fetching all banners from Firebase...');
      
      final snapshot = await _firestore.collection('banners').get();
      
      final banners = snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
      
      print('✅ Found ${banners.length} banners');
      return banners;
      
    } catch (e) {
      print('❌ Error fetching banners: $e');
      return [];
    }
  }
} 