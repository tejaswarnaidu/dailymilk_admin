import 'package:cloud_firestore/cloud_firestore.dart';
import '../features/coupon/model/coupon_model.dart';

class SimpleCouponCreate {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static Future<String?> createCoupon({
    required String code,
    required String title,
    required String description,
    required String type,
    required double value,
    double? minimumOrderAmount,
    int? usageLimit,
    List<String>? applicableCategories,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      print('🚀 Creating coupon: $code');

      // Check if coupon code already exists
      final existingQuery = await _firestore
          .collection('coupons')
          .where('code', isEqualTo: code.toUpperCase())
          .limit(1)
          .get();

      if (existingQuery.docs.isNotEmpty) {
        throw Exception('Coupon code "$code" already exists');
      }

      // Create coupon data
      final couponData = {
        'code': code.toUpperCase(),
        'title': title,
        'description': description,
        'type': type,
        'value': value,
        'minimumOrderAmount': minimumOrderAmount,
        'maximumDiscountAmount': null,
        'usageLimit': usageLimit,
        'usageCount': 0,
        'applicableCategories': applicableCategories,
        'applicableProducts': null,
        'isActive': true,
        'startDate': Timestamp.fromDate(startDate ?? DateTime.now()),
        'endDate': Timestamp.fromDate(endDate ?? DateTime.now().add(const Duration(days: 30))),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'createdBy': 'admin',
        'metadata': null,
      };

      // Save to Firebase
      print('💾 Saving coupon to Firebase...');
      final docRef = await _firestore.collection('coupons').add(couponData);
      
      print('✅ Coupon saved with ID: ${docRef.id}');
      
      // Verify save
      final savedDoc = await docRef.get();
      if (savedDoc.exists) {
        print('✅ Coupon verified in Firebase');
        return docRef.id;
      } else {
        throw Exception('Coupon not found after saving');
      }
      
    } catch (e) {
      print('❌ Error creating coupon: $e');
      return null;
    }
  }
  
  static Future<List<Map<String, dynamic>>> getAllCoupons() async {
    try {
      print('📋 Fetching all coupons from Firebase...');
      
      final snapshot = await _firestore.collection('coupons').get();
      
      final coupons = snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
      
      print('✅ Found ${coupons.length} coupons');
      return coupons;
      
    } catch (e) {
      print('❌ Error fetching coupons: $e');
      return [];
    }
  }

  static Future<void> createSampleCoupons() async {
    try {
      print('🧪 Creating sample coupons...');

      final sampleCoupons = [
        {
          'code': 'WELCOME20',
          'title': '20% Off Welcome Offer',
          'description': 'Get 20% off on your first order',
          'type': 'percentage',
          'value': 20.0,
          'minimumOrderAmount': 500.0,
        },
        {
          'code': 'SAVE100',
          'title': 'Save ₹100',
          'description': 'Get ₹100 off on orders above ₹1000',
          'type': 'fixed',
          'value': 100.0,
          'minimumOrderAmount': 1000.0,
        },
        {
          'code': 'FREESHIP',
          'title': 'Free Shipping',
          'description': 'Free shipping on all orders',
          'type': 'free_shipping',
          'value': 50.0,
          'minimumOrderAmount': 300.0,
        },
      ];

      for (final sample in sampleCoupons) {
        final result = await createCoupon(
          code: sample['code'] as String,
          title: sample['title'] as String,
          description: sample['description'] as String,
          type: sample['type'] as String,
          value: sample['value'] as double,
          minimumOrderAmount: sample['minimumOrderAmount'] as double?,
          usageLimit: 100, // Sample usage limit
        );

        if (result != null) {
          print('✅ Sample coupon created: ${sample['code']}');
        } else {
          print('❌ Failed to create sample coupon: ${sample['code']}');
        }
      }

      print('🎉 Sample coupons creation completed!');
    } catch (e) {
      print('❌ Error creating sample coupons: $e');
    }
  }
} 