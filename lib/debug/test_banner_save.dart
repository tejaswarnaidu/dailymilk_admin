import 'package:cloud_firestore/cloud_firestore.dart';

class TestBannerSave {
  static Future<void> testDirectSave() async {
    try {
      print('🧪 Testing direct banner save to Firebase...');
      
      final firestore = FirebaseFirestore.instance;
      
      // Create a simple test banner
      final testBanner = {
        'title': 'Test Banner',
        'description': 'This is a test banner',
        'category': 'Milk',
        'type': 'promotional',
        'imageUrl': 'https://via.placeholder.com/400x200',
        'status': 'active',
        'priority': 0,
        'isActive': true,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };
      
      // Try to save to banners collection
      final docRef = await firestore.collection('banners').add(testBanner);
      
      print('✅ Test banner saved successfully with ID: ${docRef.id}');
      
      // Verify it was saved
      final savedDoc = await docRef.get();
      if (savedDoc.exists) {
        print('✅ Banner verified in Firebase: ${savedDoc.data()}');
      } else {
        print('❌ Banner not found after saving');
      }
      
    } catch (e) {
      print('❌ Error testing banner save: $e');
    }
  }
  
  static Future<void> testBannerRepository() async {
    try {
      print('🧪 Testing BannerRepository...');
      
      // This would test the actual repository
      print('Repository test would go here');
      
    } catch (e) {
      print('❌ Error testing repository: $e');
    }
  }
} 