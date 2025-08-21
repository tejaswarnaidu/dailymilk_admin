import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import '../features/banner/model/banner_model.dart';
import '../features/banner/repository/banner_repository.dart';
import '../services/cloudinary_service.dart';
import '../config/cloudinary_config.dart';

class TejaBannerService {
  static final TejaBannerService _instance = TejaBannerService._internal();
  factory TejaBannerService() => _instance;
  TejaBannerService._internal();

  final BannerRepository _bannerRepository = BannerRepository();
  final CloudinaryService _cloudinaryService = CloudinaryService();

  // Teja application endpoints
  static const String _tejaBaseUrl = 'http://localhost:3000/api'; // Local development
  static const String _bannersEndpoint = '/banners';
  static const String _syncBannersEndpoint = '/sync/banners';

  // Mock mode for testing
  bool _mockMode = true;

  // Headers for API calls
  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    'Authorization': 'Bearer ${_getApiKey()}',
    'X-Source': 'DailyMilk-Admin',
    'X-Timestamp': DateTime.now().toIso8601String(),
  };

  String _getApiKey() {
    return 'daily_milk_admin_2024_secure_key';
  }

  /// Upload banner image to Cloudinary and create banner in Firebase
  Future<String> createBannerWithImage({
    required String title,
    required String description,
    required String category,
    required Uint8List imageBytes,
    required String fileName,
    String type = 'promotional',
    String? actionType,
    String? actionValue,
    int priority = 0,
    DateTime? startDate,
    DateTime? endDate,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      print('🖼️ Creating banner with image: $title');

      // Upload image to Cloudinary
      final imageUrl = await _cloudinaryService.uploadBannerImage(
        imageBytes,
        fileName,
      );

      if (imageUrl == null || imageUrl.isEmpty) {
        throw Exception('Failed to upload image to Cloudinary');
      }
      print('✅ Image uploaded to Cloudinary: $imageUrl');

      // Create banner model
      final banner = BannerModel(
        id: '', // Will be set by repository
        title: title,
        description: description,
        category: category,
        imageUrl: imageUrl,
        type: type,
        actionType: actionType,
        actionValue: actionValue,
        priority: priority,
        isActive: true,
        startDate: startDate,
        endDate: endDate,
        metadata: {
          ...?metadata,
          'uploaded_to_cloudinary': true,
          'image_url': imageUrl,
        },
      );

      // Save banner to Firebase
      final bannerId = await _bannerRepository.addBanner(banner);
      print('✅ Banner saved to Firebase: $bannerId');

      // Sync to Teja app
      await _syncBannerToTeja(banner.copyWith(id: bannerId));

      return bannerId;
    } catch (e) {
      print('❌ Error creating banner with image: $e');
      throw Exception('Failed to create banner: $e');
    }
  }

  /// Update banner with new image
  Future<void> updateBannerWithImage({
    required String bannerId,
    required String title,
    required String description,
    required String category,
    Uint8List? imageBytes,
    String? fileName,
    String? existingImageUrl,
    String type = 'promotional',
    String? actionType,
    String? actionValue,
    int priority = 0,
    bool isActive = true,
    DateTime? startDate,
    DateTime? endDate,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      print('🔄 Updating banner: $title');

      String imageUrl = existingImageUrl ?? '';

      // Upload new image if provided
      if (imageBytes != null && fileName != null) {
        final newImageUrl = await _cloudinaryService.uploadBannerImage(
          imageBytes,
          fileName,
        );

        if (newImageUrl == null || newImageUrl.isEmpty) {
          throw Exception('Failed to upload new image to Cloudinary');
        }

        imageUrl = newImageUrl;
        print('✅ New image uploaded to Cloudinary: $imageUrl');

        // Update metadata with new image info
        metadata = {
          ...?metadata,
          'uploaded_to_cloudinary': true,
          'image_url': imageUrl,
        };
      }

      // Create updated banner model
      final updatedBanner = BannerModel(
        id: bannerId,
        title: title,
        description: description,
        category: category,
        imageUrl: imageUrl,
        type: type,
        actionType: actionType,
        actionValue: actionValue,
        priority: priority,
        isActive: isActive,
        startDate: startDate,
        endDate: endDate,
        metadata: metadata,
      );

      // Update banner in Firebase
      await _bannerRepository.updateBanner(bannerId, updatedBanner);
      print('✅ Banner updated in Firebase');

      // Sync to Teja app
      await _syncBannerToTeja(updatedBanner);

    } catch (e) {
      print('❌ Error updating banner: $e');
      throw Exception('Failed to update banner: $e');
    }
  }

  /// Sync single banner to Teja application
  Future<bool> _syncBannerToTeja(BannerModel banner) async {
    try {
      if (_mockMode) {
        print('🧪 Mock mode: Banner would be synced to Teja app');
        await Future.delayed(const Duration(milliseconds: 500)); // Simulate network delay
        return true;
      }

      print('🔄 Syncing banner to Teja app: ${banner.title}');

      final bannerData = banner.toTejaFormat();

      final response = await http.post(
        Uri.parse('$_tejaBaseUrl$_bannersEndpoint'),
        headers: _headers,
        body: jsonEncode(bannerData),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        print('✅ Banner synced to Teja app successfully');
        return true;
      } else {
        print('❌ Failed to sync banner: ${response.statusCode}');
        print('📝 Response: ${response.body}');
        return false;
      }
    } catch (e) {
      print('❌ Error syncing banner to Teja app: $e');
      return false;
    }
  }

  /// Sync all active banners to Teja application
  Future<bool> syncAllBannersToTeja() async {
    try {
      print('🔄 Syncing all banners to Teja application...');

      final banners = await _bannerRepository.getBannersForTejaApp();

      if (banners.isEmpty) {
        print('ℹ️ No active banners to sync');
        return true;
      }

      if (_mockMode) {
        print('🧪 Mock mode: ${banners.length} banners would be synced to Teja app');
        await Future.delayed(const Duration(seconds: 1)); // Simulate network delay
        return true;
      }

      final bannersData = banners.map((banner) => banner.toTejaFormat()).toList();

      final response = await http.post(
        Uri.parse('$_tejaBaseUrl$_syncBannersEndpoint'),
        headers: _headers,
        body: jsonEncode({'banners': bannersData}),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        print('✅ All banners synced to Teja app successfully (${banners.length} banners)');
        return true;
      } else {
        print('❌ Failed to sync banners: ${response.statusCode}');
        print('📝 Response: ${response.body}');
        return false;
      }
    } catch (e) {
      print('❌ Error syncing banners to Teja app: $e');
      return false;
    }
  }

  /// Get banners formatted for Teja application
  Future<Map<String, dynamic>> getBannersForTejaApp({
    String? category,
    String? type,
    int limit = 50,
  }) async {
    try {
      print('📱 Getting banners for Teja app...');

      List<BannerModel> banners = await _bannerRepository.getBannersForTejaApp();

      // Apply filters
      if (category != null && category.isNotEmpty) {
        banners = banners.where((b) => b.category == category).toList();
      }

      if (type != null && type.isNotEmpty) {
        banners = banners.where((b) => b.type == type).toList();
      }

      // Apply limit
      if (limit > 0 && banners.length > limit) {
        banners = banners.take(limit).toList();
      }

      // Convert to Teja format
      final bannersData = banners.map((banner) => banner.toTejaFormat()).toList();

      return {
        'success': true,
        'banners': bannersData,
        'count': bannersData.length,
        'categories': _getUniqueCategories(banners),
        'types': _getUniqueTypes(banners),
        'last_updated': DateTime.now().toIso8601String(),
      };
    } catch (e) {
      print('❌ Error getting banners for Teja app: $e');
      return {
        'success': false,
        'error': e.toString(),
        'banners': [],
        'count': 0,
      };
    }
  }

  /// Get banners by category for Teja app
  Future<Map<String, dynamic>> getBannersByCategory(String category) async {
    try {
      final banners = await _bannerRepository.getBannersForTejaApp();
      final categoryBanners = banners
          .where((banner) => banner.category == category)
          .toList();

      return {
        'success': true,
        'category': category,
        'banners': categoryBanners.map((b) => b.toTejaFormat()).toList(),
        'count': categoryBanners.length,
      };
    } catch (e) {
      print('❌ Error getting banners by category: $e');
      return {
        'success': false,
        'error': e.toString(),
        'banners': [],
        'count': 0,
      };
    }
  }

  /// Delete banner and remove from Teja app
  Future<bool> deleteBanner(String bannerId) async {
    try {
      print('🗑️ Deleting banner: $bannerId');

      // Delete from Firebase
      await _bannerRepository.deleteBanner(bannerId);
      print('✅ Banner deleted from Firebase');

      // Notify Teja app about deletion
      if (!_mockMode) {
        await http.delete(
          Uri.parse('$_tejaBaseUrl$_bannersEndpoint/$bannerId'),
          headers: _headers,
        );
        print('✅ Banner deletion synced to Teja app');
      } else {
        print('🧪 Mock mode: Banner deletion would be synced to Teja app');
      }

      return true;
    } catch (e) {
      print('❌ Error deleting banner: $e');
      return false;
    }
  }

  /// Enable/disable mock mode
  void setMockMode(bool enabled) {
    _mockMode = enabled;
    print('🧪 Teja Banner Service: Mock mode ${enabled ? 'enabled' : 'disabled'}');
  }

  /// Get unique categories from banners
  List<String> _getUniqueCategories(List<BannerModel> banners) {
    return banners.map((b) => b.category).toSet().toList()..sort();
  }

  /// Get unique types from banners
  List<String> _getUniqueTypes(List<BannerModel> banners) {
    return banners.map((b) => b.type).toSet().toList()..sort();
  }

  /// Test connection to Teja app
  Future<bool> testConnection() async {
    try {
      if (_mockMode) {
        print('🧪 Mock mode: Connection test would succeed');
        return true;
      }

      final response = await http.get(
        Uri.parse('$_tejaBaseUrl/health'),
        headers: _headers,
      ).timeout(const Duration(seconds: 5));

      return response.statusCode == 200;
    } catch (e) {
      print('❌ Teja app connection test failed: $e');
      return false;
    }
  }
} 