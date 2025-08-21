import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_collection_checker.dart';

class GetCategories {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Get all category names from Firebase - tries all possible sources
  static Future<List<String>> getCategoryNames() async {
    try {
      print('🔍 Fetching categories from Firebase...');
      
      // Use the smart checker to find categories
      final categoryNames = await FirebaseCollectionChecker.getRealCategories();
      
      if (categoryNames.isNotEmpty) {
        categoryNames.sort(); // Sort alphabetically
        
        print('📋 Final categories found (${categoryNames.length}):');
        for (int i = 0; i < categoryNames.length; i++) {
          print('   ${i + 1}. ${categoryNames[i]}');
        }
        
        return categoryNames;
      } else {
        print('⚠️ No categories found, using fallback');
        return [];
      }
      
    } catch (e) {
      print('❌ Error fetching categories: $e');
      return [];
    }
  }

  /// Test method to print categories
  static Future<void> printCategories() async {
    final categories = await getCategoryNames();
    print('\n🎯 FINAL CATEGORY LIST (${categories.length} categories):');
    categories.forEach((category) => print('  - $category'));
  }
} 