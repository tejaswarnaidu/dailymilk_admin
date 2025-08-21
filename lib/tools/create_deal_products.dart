import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../features/product/model/enhanced_product_model.dart';
import '../services/teja_api_service.dart';

class CreateDealProducts {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final TejaApiService _tejaApiService = TejaApiService();

  /// Create sample deal products that will show up in "Deal of the Day"
  static Future<void> createSampleDeals() async {
    try {
      print('🎯 Creating sample deal products...');

      // Enable mock mode for Teja API to avoid connection errors
      _tejaApiService.enableMockMode();

      // Sample deal products with working image URLs
      final sampleDeals = [
        {
          'id': 'deal_milk_premium_001',
          'name': 'Premium Fresh Milk',
          'price': 4.99,
          'originalPrice': 6.99,
          'discountPercentage': 28.6,
          'description': 'Fresh premium quality milk from local dairy farms. Rich in calcium and protein. Perfect for your family\'s daily nutrition needs.',
          'shortDescription': 'Premium quality fresh milk - 29% off!',
          'productStatus': 'Available',
          'cities': ['New York', 'Los Angeles', 'Chicago'],
          'category': 'Dairy',
          'subcategory': 'Milk',
          'imageUrl': 'https://res.cloudinary.com/demo/image/upload/v1554814550/milk_bottle.jpg',
          'isDealOfTheDay': true,
          'dealStartDate': DateTime.now().toIso8601String(),
          'dealEndDate': DateTime.now().add(const Duration(days: 1)).toIso8601String(),
          'stockQuantity': 100,
          'unit': 'L',
          'rating': 4.8,
          'reviewCount': 156,
          'tags': ['Fresh', 'Premium', 'Local'],
          'isOrganic': true,
          'isFeatured': true,
          'createdAt': DateTime.now().toIso8601String(),
          'updatedAt': DateTime.now().toIso8601String(),
          'needsRealImage': false,
          'isActiveProduct': true,
        },
        {
          'id': 'deal_vegetables_organic_002',
          'name': 'Organic Vegetable Pack',
          'price': 8.99,
          'originalPrice': 12.99,
          'discountPercentage': 30.8,
          'description': 'Fresh organic vegetable bundle including spinach, carrots, tomatoes and more seasonal vegetables. Grown without pesticides for healthier meals.',
          'shortDescription': 'Organic vegetable bundle - 31% off!',
          'productStatus': 'Available',
          'cities': ['Houston', 'Phoenix', 'Philadelphia'],
          'category': 'Fresh Vegetables',
          'subcategory': 'Mixed',
          'imageUrl': 'https://res.cloudinary.com/demo/image/upload/v1312461204/sample.jpg',
          'isDealOfTheDay': true,
          'dealStartDate': DateTime.now().toIso8601String(),
          'dealEndDate': DateTime.now().add(const Duration(hours: 20)).toIso8601String(),
          'stockQuantity': 50,
          'unit': 'pack',
          'rating': 4.6,
          'reviewCount': 89,
          'tags': ['Organic', 'Fresh', 'Seasonal'],
          'isOrganic': true,
          'isFeatured': true,
          'createdAt': DateTime.now().toIso8601String(),
          'updatedAt': DateTime.now().toIso8601String(),
          'needsRealImage': false,
          'isActiveProduct': true,
        },
        {
          'id': 'deal_bread_artisan_003',
          'name': 'Artisan Whole Grain Bread',
          'price': 3.49,
          'originalPrice': 4.99,
          'discountPercentage': 30.1,
          'description': 'Freshly baked artisan whole grain bread made with organic flour. Perfect for sandwiches and toast. Baked daily in our local bakery.',
          'shortDescription': 'Artisan bread - 30% off today!',
          'productStatus': 'Available',
          'cities': ['San Antonio', 'San Diego', 'Dallas'],
          'category': 'Bakery',
          'subcategory': 'Bread',
          'imageUrl': 'https://res.cloudinary.com/demo/image/upload/v1312461200/icecloud_1.jpg',
          'isDealOfTheDay': true,
          'dealStartDate': DateTime.now().toIso8601String(),
          'dealEndDate': DateTime.now().add(const Duration(hours: 16)).toIso8601String(),
          'stockQuantity': 25,
          'unit': 'loaf',
          'rating': 4.7,
          'reviewCount': 203,
          'tags': ['Artisan', 'Whole Grain', 'Fresh Baked'],
          'isOrganic': false,
          'isFeatured': true,
          'createdAt': DateTime.now().toIso8601String(),
          'updatedAt': DateTime.now().toIso8601String(),
          'needsRealImage': false,
          'isActiveProduct': true,
        },
      ];

      int created = 0;
      for (final dealData in sampleDeals) {
        try {
                     // Check if deal already exists
           final dealId = dealData['id'] as String;
           final existingDoc = await _firestore.collection('products').doc(dealId).get();
           
           if (existingDoc.exists) {
             print('⚠️ Deal ${dealData['name']} already exists, updating...');
             await _firestore.collection('products').doc(dealId).update(dealData);
           } else {
             await _firestore.collection('products').doc(dealId).set(dealData);
           }

          // Create enhanced product for sync
          final enhancedProduct = EnhancedProductModel.fromMap(dealData);
          
          // Sync to Teja app (will use mock mode)
          await _tejaApiService.syncProductToTeja(enhancedProduct);
          
          created++;
          print('✅ Created/Updated deal: ${dealData['name']}');
          
        } catch (e) {
          print('❌ Failed to create deal ${dealData['name']}: $e');
        }
      }

      print('🎉 Deal creation completed: $created deals processed');

      // Log the deal creation event
      await _firestore.collection('admin_actions').add({
        'action': 'create_sample_deals',
        'timestamp': FieldValue.serverTimestamp(),
        'dealsCreated': created,
        'status': 'completed',
      });

    } catch (e) {
      print('❌ Error creating sample deals: $e');
      rethrow;
    }
  }

  /// Update existing products to become deals
  static Future<void> promoteProductsToDeals() async {
    try {
      print('🎯 Promoting existing products to deals...');

      // Get all products that aren't already deals
      final snapshot = await _firestore
          .collection('products')
          .where('isDealOfTheDay', isEqualTo: false)
          .limit(3)
          .get();

      if (snapshot.docs.isEmpty) {
        print('⚠️ No products found to promote to deals');
        return;
      }

      int promoted = 0;
      for (final doc in snapshot.docs) {
        try {
          final data = doc.data();
          final originalPrice = (data['price'] ?? 0).toDouble();
          final discountedPrice = originalPrice * 0.7; // 30% discount
          
          await _firestore.collection('products').doc(doc.id).update({
            'isDealOfTheDay': true,
            'originalPrice': originalPrice,
            'price': discountedPrice,
            'discountPercentage': 30,
            'dealStartDate': DateTime.now().toIso8601String(),
            'dealEndDate': DateTime.now().add(const Duration(days: 1)).toIso8601String(),
            'updatedAt': DateTime.now().toIso8601String(),
            'promotedToDeal': true,
          });

          promoted++;
          print('✅ Promoted ${data['name']} to deal');

        } catch (e) {
          print('❌ Failed to promote product ${doc.id}: $e');
        }
      }

      print('🎉 Promotion completed: $promoted products promoted to deals');

    } catch (e) {
      print('❌ Error promoting products to deals: $e');
      rethrow;
    }
  }

  /// Verify deals are properly configured
  static Future<Map<String, dynamic>> verifyDeals() async {
    try {
      print('🔍 Verifying deal configuration...');

      final snapshot = await _firestore
          .collection('products')
          .where('isDealOfTheDay', isEqualTo: true)
          .get();

      final dealStats = {
        'totalDeals': snapshot.docs.length,
        'activeDeals': 0,
        'expiredDeals': 0,
        'withImages': 0,
        'withoutImages': 0,
        'deals': <Map<String, dynamic>>[],
      };

      final now = DateTime.now();

      for (final doc in snapshot.docs) {
        final data = doc.data();
        final dealEndDate = data['dealEndDate'] != null 
            ? DateTime.parse(data['dealEndDate'])
            : null;
        
        final isActive = dealEndDate == null || now.isBefore(dealEndDate);
        final hasImage = (data['imageUrl'] ?? '').isNotEmpty;

        if (isActive) {
          dealStats['activeDeals'] = (dealStats['activeDeals'] as int) + 1;
        } else {
          dealStats['expiredDeals'] = (dealStats['expiredDeals'] as int) + 1;
        }

        if (hasImage) {
          dealStats['withImages'] = (dealStats['withImages'] as int) + 1;
        } else {
          dealStats['withoutImages'] = (dealStats['withoutImages'] as int) + 1;
        }

        (dealStats['deals'] as List<Map<String, dynamic>>).add({
          'id': doc.id,
          'name': data['name'] ?? 'Unknown',
          'isActive': isActive,
          'hasImage': hasImage,
          'imageUrl': data['imageUrl'] ?? '',
          'price': data['price'] ?? 0,
          'originalPrice': data['originalPrice'] ?? 0,
          'discountPercentage': data['discountPercentage'] ?? 0,
        });
      }

      print('📊 Deal verification results:');
      print('   Total deals: ${dealStats['totalDeals']}');
      print('   Active deals: ${dealStats['activeDeals']}');
      print('   Expired deals: ${dealStats['expiredDeals']}');
      print('   With images: ${dealStats['withImages']}');
      print('   Without images: ${dealStats['withoutImages']}');

      return dealStats;

    } catch (e) {
      print('❌ Error verifying deals: $e');
      return {
        'error': e.toString(),
        'totalDeals': 0,
        'activeDeals': 0,
        'expiredDeals': 0,
        'withImages': 0,
        'withoutImages': 0,
        'deals': [],
      };
    }
  }
}