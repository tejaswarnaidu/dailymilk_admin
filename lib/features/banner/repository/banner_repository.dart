import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/banner_model.dart';

class BannerRepository {
  static final BannerRepository _instance = BannerRepository._internal();
  factory BannerRepository() => _instance;
  BannerRepository._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'banners';

  /// Get all banners as a stream
  Stream<List<BannerModel>> getBannersStream() {
    return _firestore
        .collection(_collection)
        .orderBy('priority', descending: false)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => BannerModel.fromFirestore(doc))
          .toList();
    });
  }

  /// Get active banners only
  Stream<List<BannerModel>> getActiveBannersStream() {
    return _firestore
        .collection(_collection)
        .where('isActive', isEqualTo: true)
        .where('status', isEqualTo: 'active')
        .orderBy('priority', descending: false)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      final now = DateTime.now();
      return snapshot.docs
          .map((doc) => BannerModel.fromFirestore(doc))
          .where((banner) {
            // Filter by date range
            if (banner.startDate != null && now.isBefore(banner.startDate!)) {
              return false;
            }
            if (banner.endDate != null && now.isAfter(banner.endDate!)) {
              return false;
            }
            return true;
          })
          .toList();
    });
  }

  /// Get banners by category
  Stream<List<BannerModel>> getBannersByCategoryStream(String category) {
    return _firestore
        .collection(_collection)
        .where('category', isEqualTo: category)
        .where('isActive', isEqualTo: true)
        .orderBy('priority', descending: false)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => BannerModel.fromFirestore(doc))
          .toList();
    });
  }

  /// Get banners by type
  Stream<List<BannerModel>> getBannersByTypeStream(String type) {
    return _firestore
        .collection(_collection)
        .where('type', isEqualTo: type)
        .where('isActive', isEqualTo: true)
        .orderBy('priority', descending: false)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => BannerModel.fromFirestore(doc))
          .toList();
    });
  }

  /// Add a new banner
  Future<String> addBanner(BannerModel banner) async {
    try {
      final docRef = _firestore.collection(_collection).doc();
      final bannerWithTimestamps = banner.copyWith(
        id: docRef.id,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      
      await docRef.set(bannerWithTimestamps.toMap());
      
      print('✅ Banner added successfully: ${banner.title}');
      return docRef.id;
    } catch (e) {
      print('❌ Error adding banner: $e');
      throw Exception('Failed to add banner: $e');
    }
  }

  /// Update an existing banner
  Future<void> updateBanner(String bannerId, BannerModel banner) async {
    try {
      final bannerWithTimestamp = banner.copyWith(
        updatedAt: DateTime.now(),
      );
      
      await _firestore
          .collection(_collection)
          .doc(bannerId)
          .update(bannerWithTimestamp.toMap());
      
      print('✅ Banner updated successfully: ${banner.title}');
    } catch (e) {
      print('❌ Error updating banner: $e');
      throw Exception('Failed to update banner: $e');
    }
  }

  /// Delete a banner
  Future<void> deleteBanner(String bannerId) async {
    try {
      await _firestore.collection(_collection).doc(bannerId).delete();
      print('✅ Banner deleted successfully');
    } catch (e) {
      print('❌ Error deleting banner: $e');
      throw Exception('Failed to delete banner: $e');
    }
  }

  /// Get a single banner by ID
  Future<BannerModel?> getBannerById(String bannerId) async {
    try {
      final doc = await _firestore.collection(_collection).doc(bannerId).get();
      if (doc.exists) {
        return BannerModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      print('❌ Error getting banner: $e');
      return null;
    }
  }

  /// Toggle banner active status
  Future<void> toggleBannerStatus(String bannerId, bool isActive) async {
    try {
      await _firestore.collection(_collection).doc(bannerId).update({
        'isActive': isActive,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      
      print('✅ Banner status updated: $isActive');
    } catch (e) {
      print('❌ Error updating banner status: $e');
      throw Exception('Failed to update banner status: $e');
    }
  }

  /// Update banner priority
  Future<void> updateBannerPriority(String bannerId, int priority) async {
    try {
      await _firestore.collection(_collection).doc(bannerId).update({
        'priority': priority,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      
      print('✅ Banner priority updated: $priority');
    } catch (e) {
      print('❌ Error updating banner priority: $e');
      throw Exception('Failed to update banner priority: $e');
    }
  }

  /// Get banners for Teja app (active and within date range)
  Future<List<BannerModel>> getBannersForTejaApp() async {
    try {
      final snapshot = await _firestore
          .collection(_collection)
          .where('isActive', isEqualTo: true)
          .where('status', isEqualTo: 'active')
          .orderBy('priority', descending: false)
          .get();

      final now = DateTime.now();
      return snapshot.docs
          .map((doc) => BannerModel.fromFirestore(doc))
          .where((banner) {
            // Filter by date range
            if (banner.startDate != null && now.isBefore(banner.startDate!)) {
              return false;
            }
            if (banner.endDate != null && now.isAfter(banner.endDate!)) {
              return false;
            }
            return true;
          })
          .toList();
    } catch (e) {
      print('❌ Error getting banners for Teja app: $e');
      return [];
    }
  }

  /// Get banner statistics
  Future<Map<String, int>> getBannerStats() async {
    try {
      final snapshot = await _firestore.collection(_collection).get();
      final banners = snapshot.docs.map((doc) => BannerModel.fromFirestore(doc)).toList();
      
      final now = DateTime.now();
      int active = 0;
      int inactive = 0;
      int expired = 0;
      int scheduled = 0;

      for (final banner in banners) {
        if (!banner.isActive) {
          inactive++;
        } else if (banner.startDate != null && now.isBefore(banner.startDate!)) {
          scheduled++;
        } else if (banner.endDate != null && now.isAfter(banner.endDate!)) {
          expired++;
        } else {
          active++;
        }
      }

      return {
        'total': banners.length,
        'active': active,
        'inactive': inactive,
        'expired': expired,
        'scheduled': scheduled,
      };
    } catch (e) {
      print('❌ Error getting banner stats: $e');
      return {
        'total': 0,
        'active': 0,
        'inactive': 0,
        'expired': 0,
        'scheduled': 0,
      };
    }
  }

  /// Search banners by title or description
  Future<List<BannerModel>> searchBanners(String query) async {
    try {
      final snapshot = await _firestore.collection(_collection).get();
      final banners = snapshot.docs.map((doc) => BannerModel.fromFirestore(doc)).toList();
      
      final lowerQuery = query.toLowerCase();
      return banners.where((banner) {
        return banner.title.toLowerCase().contains(lowerQuery) ||
               banner.description.toLowerCase().contains(lowerQuery) ||
               banner.category.toLowerCase().contains(lowerQuery);
      }).toList();
    } catch (e) {
      print('❌ Error searching banners: $e');
      return [];
    }
  }
} 