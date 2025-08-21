import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/coupon_model.dart';

class CouponRepository {
  static final CouponRepository _instance = CouponRepository._internal();
  factory CouponRepository() => _instance;
  CouponRepository._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'coupons';

  // Get all coupons stream
  Stream<List<CouponModel>> getCouponsStream() {
    return _firestore
        .collection(_collection)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => CouponModel.fromFirestore(doc))
            .toList());
  }

  // Get active coupons stream
  Stream<List<CouponModel>> getActiveCouponsStream() {
    return _firestore
        .collection(_collection)
        .where('isActive', isEqualTo: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => CouponModel.fromFirestore(doc))
            .toList());
  }

  // Get coupons by type stream
  Stream<List<CouponModel>> getCouponsByTypeStream(String type) {
    return _firestore
        .collection(_collection)
        .where('type', isEqualTo: type)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => CouponModel.fromFirestore(doc))
            .toList());
  }

  // Add new coupon
  Future<String> addCoupon(CouponModel coupon) async {
    try {
      // Check if coupon code already exists
      final existingCoupon = await getCouponByCode(coupon.code);
      if (existingCoupon != null) {
        throw Exception('Coupon code "${coupon.code}" already exists');
      }

      final docRef = await _firestore.collection(_collection).add(coupon.toMap());
      return docRef.id;
    } catch (e) {
      print('❌ Error adding coupon: $e');
      rethrow;
    }
  }

  // Update coupon
  Future<void> updateCoupon(String couponId, CouponModel coupon) async {
    try {
      await _firestore
          .collection(_collection)
          .doc(couponId)
          .update(coupon.copyWith(updatedAt: DateTime.now()).toMap());
    } catch (e) {
      print('❌ Error updating coupon: $e');
      rethrow;
    }
  }

  // Delete coupon
  Future<void> deleteCoupon(String couponId) async {
    try {
      await _firestore.collection(_collection).doc(couponId).delete();
    } catch (e) {
      print('❌ Error deleting coupon: $e');
      rethrow;
    }
  }

  // Get coupon by ID
  Future<CouponModel?> getCouponById(String couponId) async {
    try {
      final doc = await _firestore.collection(_collection).doc(couponId).get();
      if (doc.exists) {
        return CouponModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      print('❌ Error getting coupon by ID: $e');
      return null;
    }
  }

  // Get coupon by code
  Future<CouponModel?> getCouponByCode(String code) async {
    try {
      final querySnapshot = await _firestore
          .collection(_collection)
          .where('code', isEqualTo: code.toUpperCase())
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        return CouponModel.fromFirestore(querySnapshot.docs.first);
      }
      return null;
    } catch (e) {
      print('❌ Error getting coupon by code: $e');
      return null;
    }
  }

  // Toggle coupon active status
  Future<void> toggleCouponStatus(String couponId, bool isActive) async {
    try {
      await _firestore.collection(_collection).doc(couponId).update({
        'isActive': isActive,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('❌ Error toggling coupon status: $e');
      rethrow;
    }
  }

  // Increment usage count
  Future<void> incrementUsageCount(String couponId) async {
    try {
      await _firestore.collection(_collection).doc(couponId).update({
        'usageCount': FieldValue.increment(1),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('❌ Error incrementing usage count: $e');
      rethrow;
    }
  }

  // Get coupon statistics
  Future<Map<String, int>> getCouponStats() async {
    try {
      final snapshot = await _firestore.collection(_collection).get();
      final coupons = snapshot.docs
          .map((doc) => CouponModel.fromFirestore(doc))
          .toList();

      final now = DateTime.now();
      int totalCoupons = coupons.length;
      int activeCoupons = coupons.where((c) => c.isActive).length;
      int expiredCoupons = coupons.where((c) => c.endDate.isBefore(now)).length;
      int scheduledCoupons = coupons.where((c) => c.startDate.isAfter(now)).length;
      int percentageCoupons = coupons.where((c) => c.type == 'percentage').length;
      int fixedCoupons = coupons.where((c) => c.type == 'fixed').length;
      int freeShippingCoupons = coupons.where((c) => c.type == 'free_shipping').length;

      return {
        'total': totalCoupons,
        'active': activeCoupons,
        'expired': expiredCoupons,
        'scheduled': scheduledCoupons,
        'percentage': percentageCoupons,
        'fixed': fixedCoupons,
        'free_shipping': freeShippingCoupons,
      };
    } catch (e) {
      print('❌ Error getting coupon stats: $e');
      return {
        'total': 0,
        'active': 0,
        'expired': 0,
        'scheduled': 0,
        'percentage': 0,
        'fixed': 0,
        'free_shipping': 0,
      };
    }
  }

  // Search coupons
  Future<List<CouponModel>> searchCoupons(String query) async {
    try {
      final snapshot = await _firestore.collection(_collection).get();
      final coupons = snapshot.docs
          .map((doc) => CouponModel.fromFirestore(doc))
          .toList();

      final searchQuery = query.toLowerCase();
      return coupons.where((coupon) {
        return coupon.code.toLowerCase().contains(searchQuery) ||
               coupon.title.toLowerCase().contains(searchQuery) ||
               coupon.description.toLowerCase().contains(searchQuery);
      }).toList();
    } catch (e) {
      print('❌ Error searching coupons: $e');
      return [];
    }
  }

  // Get coupons by category
  Future<List<CouponModel>> getCouponsByCategory(String category) async {
    try {
      final snapshot = await _firestore.collection(_collection).get();
      final coupons = snapshot.docs
          .map((doc) => CouponModel.fromFirestore(doc))
          .toList();

      return coupons.where((coupon) {
        if (coupon.applicableCategories == null) return true; // Applies to all
        return coupon.applicableCategories!.contains(category);
      }).toList();
    } catch (e) {
      print('❌ Error getting coupons by category: $e');
      return [];
    }
  }

  // Validate coupon for order
  Future<Map<String, dynamic>> validateCoupon({
    required String code,
    required double orderAmount,
    String? category,
    List<String>? productIds,
  }) async {
    try {
      final coupon = await getCouponByCode(code);
      
      if (coupon == null) {
        return {'valid': false, 'message': 'Coupon not found'};
      }

      if (!coupon.isActive) {
        return {'valid': false, 'message': 'Coupon is inactive'};
      }

      final now = DateTime.now();
      if (now.isBefore(coupon.startDate)) {
        return {'valid': false, 'message': 'Coupon not yet active'};
      }

      if (now.isAfter(coupon.endDate)) {
        return {'valid': false, 'message': 'Coupon has expired'};
      }

      if (coupon.isUsageLimitReached) {
        return {'valid': false, 'message': 'Coupon usage limit reached'};
      }

      if (coupon.minimumOrderAmount != null && orderAmount < coupon.minimumOrderAmount!) {
        return {
          'valid': false, 
          'message': 'Minimum order amount ₹${coupon.minimumOrderAmount!.toInt()} required'
        };
      }

      // Check category restrictions
      if (coupon.applicableCategories != null && category != null) {
        if (!coupon.applicableCategories!.contains(category)) {
          return {'valid': false, 'message': 'Coupon not applicable to this category'};
        }
      }

      // Check product restrictions
      if (coupon.applicableProducts != null && productIds != null) {
        final hasApplicableProduct = productIds.any(
          (productId) => coupon.applicableProducts!.contains(productId)
        );
        if (!hasApplicableProduct) {
          return {'valid': false, 'message': 'Coupon not applicable to selected products'};
        }
      }

      // Calculate discount
      double discountAmount = 0;
      switch (coupon.type) {
        case 'percentage':
          discountAmount = (orderAmount * coupon.value) / 100;
          if (coupon.maximumDiscountAmount != null) {
            discountAmount = discountAmount.clamp(0, coupon.maximumDiscountAmount!);
          }
          break;
        case 'fixed':
          discountAmount = coupon.value;
          break;
        case 'free_shipping':
          // This would typically be handled differently in a real app
          discountAmount = 0; // Shipping cost would be set to 0
          break;
      }

      return {
        'valid': true,
        'coupon': coupon,
        'discountAmount': discountAmount,
        'message': 'Coupon applied successfully'
      };

    } catch (e) {
      print('❌ Error validating coupon: $e');
      return {'valid': false, 'message': 'Error validating coupon'};
    }
  }

  // Get expired coupons for cleanup
  Future<List<CouponModel>> getExpiredCoupons() async {
    try {
      final now = Timestamp.now();
      final snapshot = await _firestore
          .collection(_collection)
          .where('endDate', isLessThan: now)
          .get();

      return snapshot.docs
          .map((doc) => CouponModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      print('❌ Error getting expired coupons: $e');
      return [];
    }
  }
} 