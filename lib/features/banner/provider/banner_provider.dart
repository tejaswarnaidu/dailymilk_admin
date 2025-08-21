import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../model/banner_model.dart';
import '../repository/banner_repository.dart';
import '../../../services/teja_banner_service.dart';

// Provider for BannerRepository
final bannerRepositoryProvider = Provider<BannerRepository>((ref) {
  return BannerRepository();
});

// Provider for TejaBannerService
final tejaBannerServiceProvider = Provider<TejaBannerService>((ref) {
  return TejaBannerService();
});

// StreamProvider for all banners
final bannersListProvider = StreamProvider<List<BannerModel>>((ref) {
  return ref.read(bannerRepositoryProvider).getBannersStream();
});

// StreamProvider for active banners only
final activeBannersProvider = StreamProvider<List<BannerModel>>((ref) {
  return ref.read(bannerRepositoryProvider).getActiveBannersStream();
});

// StreamProvider for banners by category
final bannersByCategoryProvider = StreamProvider.family<List<BannerModel>, String>((ref, category) {
  return ref.read(bannerRepositoryProvider).getBannersByCategoryStream(category);
});

// StreamProvider for banners by type
final bannersByTypeProvider = StreamProvider.family<List<BannerModel>, String>((ref, type) {
  return ref.read(bannerRepositoryProvider).getBannersByTypeStream(type);
});

// FutureProvider for banner statistics
final bannerStatsProvider = FutureProvider<Map<String, int>>((ref) {
  return ref.read(bannerRepositoryProvider).getBannerStats();
});

// Provider for adding a new banner
final addBannerProvider = Provider((ref) {
  return (BannerModel banner) async {
    final repository = ref.read(bannerRepositoryProvider);
    return await repository.addBanner(banner);
  };
});

// Provider for updating a banner
final updateBannerProvider = Provider((ref) {
  return (String bannerId, BannerModel banner) async {
    final repository = ref.read(bannerRepositoryProvider);
    await repository.updateBanner(bannerId, banner);
  };
});

// Provider for deleting a banner
final deleteBannerProvider = Provider((ref) {
  return (String bannerId) async {
    final tejaBannerService = ref.read(tejaBannerServiceProvider);
    return await tejaBannerService.deleteBanner(bannerId);
  };
});

// Provider for toggling banner status
final toggleBannerStatusProvider = Provider((ref) {
  return (String bannerId, bool isActive) async {
    final repository = ref.read(bannerRepositoryProvider);
    await repository.toggleBannerStatus(bannerId, isActive);
    
    // Refresh the banners list after status change
    ref.invalidate(bannersListProvider);
    ref.invalidate(activeBannersProvider);
  };
});

// Provider for updating banner priority
final updateBannerPriorityProvider = Provider((ref) {
  return (String bannerId, int priority) async {
    final repository = ref.read(bannerRepositoryProvider);
    await repository.updateBannerPriority(bannerId, priority);
    
    // Refresh the banners list after priority change
    ref.invalidate(bannersListProvider);
    ref.invalidate(activeBannersProvider);
  };
});

// Provider for creating banner with image
final createBannerWithImageProvider = Provider((ref) {
  return ({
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
    final tejaBannerService = ref.read(tejaBannerServiceProvider);
    final bannerId = await tejaBannerService.createBannerWithImage(
      title: title,
      description: description,
      category: category,
      imageBytes: imageBytes,
      fileName: fileName,
      type: type,
      actionType: actionType,
      actionValue: actionValue,
      priority: priority,
      startDate: startDate,
      endDate: endDate,
      metadata: metadata,
    );
    
    // Refresh the banners list after creation
    ref.invalidate(bannersListProvider);
    ref.invalidate(activeBannersProvider);
    ref.invalidate(bannerStatsProvider);
    
    return bannerId;
  };
});

// Provider for updating banner with image
final updateBannerWithImageProvider = Provider((ref) {
  return ({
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
    final tejaBannerService = ref.read(tejaBannerServiceProvider);
    await tejaBannerService.updateBannerWithImage(
      bannerId: bannerId,
      title: title,
      description: description,
      category: category,
      imageBytes: imageBytes,
      fileName: fileName,
      existingImageUrl: existingImageUrl,
      type: type,
      actionType: actionType,
      actionValue: actionValue,
      priority: priority,
      isActive: isActive,
      startDate: startDate,
      endDate: endDate,
      metadata: metadata,
    );
    
    // Refresh the banners list after update
    ref.invalidate(bannersListProvider);
    ref.invalidate(activeBannersProvider);
  };
});

// Provider for syncing all banners to Teja app
final syncAllBannersToTejaProvider = Provider((ref) {
  return () async {
    final tejaBannerService = ref.read(tejaBannerServiceProvider);
    return await tejaBannerService.syncAllBannersToTeja();
  };
});

// Provider for getting banners for Teja app
final getBannersForTejaAppProvider = Provider((ref) {
  return ({String? category, String? type, int limit = 50}) async {
    final tejaBannerService = ref.read(tejaBannerServiceProvider);
    return await tejaBannerService.getBannersForTejaApp(
      category: category,
      type: type,
      limit: limit,
    );
  };
});

// Provider for searching banners
final searchBannersProvider = FutureProvider.family<List<BannerModel>, String>((ref, query) {
  if (query.isEmpty) {
    return [];
  }
  return ref.read(bannerRepositoryProvider).searchBanners(query);
});

// Provider for testing Teja app connection
final testTejaConnectionProvider = FutureProvider<bool>((ref) {
  return ref.read(tejaBannerServiceProvider).testConnection();
});

// State provider for banner form data
final bannerFormProvider = StateNotifierProvider<BannerFormNotifier, BannerFormState>((ref) {
  return BannerFormNotifier();
});

// Banner form state
class BannerFormState {
  final String title;
  final String description;
  final String category;
  final String type;
  final String? actionType;
  final String? actionValue;
  final int priority;
  final bool isActive;
  final DateTime? startDate;
  final DateTime? endDate;
  final Uint8List? imageBytes;
  final String? fileName;
  final String? existingImageUrl;
  final bool isLoading;
  final String? error;

  const BannerFormState({
    this.title = '',
    this.description = '',
    this.category = '',
    this.type = 'promotional',
    this.actionType,
    this.actionValue,
    this.priority = 0,
    this.isActive = true,
    this.startDate,
    this.endDate,
    this.imageBytes,
    this.fileName,
    this.existingImageUrl,
    this.isLoading = false,
    this.error,
  });

  BannerFormState copyWith({
    String? title,
    String? description,
    String? category,
    String? type,
    String? actionType,
    String? actionValue,
    int? priority,
    bool? isActive,
    DateTime? startDate,
    DateTime? endDate,
    Uint8List? imageBytes,
    String? fileName,
    String? existingImageUrl,
    bool? isLoading,
    String? error,
  }) {
    return BannerFormState(
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      type: type ?? this.type,
      actionType: actionType ?? this.actionType,
      actionValue: actionValue ?? this.actionValue,
      priority: priority ?? this.priority,
      isActive: isActive ?? this.isActive,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      imageBytes: imageBytes ?? this.imageBytes,
      fileName: fileName ?? this.fileName,
      existingImageUrl: existingImageUrl ?? this.existingImageUrl,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

// Banner form state notifier
class BannerFormNotifier extends StateNotifier<BannerFormState> {
  BannerFormNotifier() : super(const BannerFormState());

  void updateTitle(String title) {
    state = state.copyWith(title: title);
  }

  void updateDescription(String description) {
    state = state.copyWith(description: description);
  }

  void updateCategory(String category) {
    state = state.copyWith(category: category);
  }

  void updateType(String type) {
    state = state.copyWith(type: type);
  }

  void updateActionType(String? actionType) {
    state = state.copyWith(actionType: actionType);
  }

  void updateActionValue(String? actionValue) {
    state = state.copyWith(actionValue: actionValue);
  }

  void updatePriority(int priority) {
    state = state.copyWith(priority: priority);
  }

  void updateIsActive(bool isActive) {
    state = state.copyWith(isActive: isActive);
  }

  void updateStartDate(DateTime? startDate) {
    state = state.copyWith(startDate: startDate);
  }

  void updateEndDate(DateTime? endDate) {
    state = state.copyWith(endDate: endDate);
  }

  void updateImage(Uint8List imageBytes, String fileName) {
    state = state.copyWith(imageBytes: imageBytes, fileName: fileName);
  }

  void updateExistingImageUrl(String? imageUrl) {
    state = state.copyWith(existingImageUrl: imageUrl);
  }

  void setLoading(bool isLoading) {
    state = state.copyWith(isLoading: isLoading);
  }

  void setError(String? error) {
    state = state.copyWith(error: error);
  }

  void reset() {
    state = const BannerFormState();
  }

  void loadFromBanner(BannerModel banner) {
    state = BannerFormState(
      title: banner.title,
      description: banner.description,
      category: banner.category,
      type: banner.type,
      actionType: banner.actionType,
      actionValue: banner.actionValue,
      priority: banner.priority,
      isActive: banner.isActive,
      startDate: banner.startDate,
      endDate: banner.endDate,
      existingImageUrl: banner.imageUrl,
    );
  }
} 