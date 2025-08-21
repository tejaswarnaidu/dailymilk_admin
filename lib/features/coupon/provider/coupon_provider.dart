import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../model/coupon_model.dart';
import '../repository/coupon_repository.dart';

// Repository provider
final couponRepositoryProvider = Provider<CouponRepository>((ref) {
  return CouponRepository();
});

// Stream providers for lists
final couponsListProvider = StreamProvider<List<CouponModel>>((ref) {
  final repository = ref.read(couponRepositoryProvider);
  return repository.getCouponsStream();
});

final activeCouponsProvider = StreamProvider<List<CouponModel>>((ref) {
  final repository = ref.read(couponRepositoryProvider);
  return repository.getActiveCouponsStream();
});

// Future providers for stats and operations
final couponStatsProvider = FutureProvider<Map<String, int>>((ref) {
  final repository = ref.read(couponRepositoryProvider);
  return repository.getCouponStats();
});

// CRUD operation providers
final addCouponProvider = Provider((ref) {
  return (CouponModel coupon) async {
    final repository = ref.read(couponRepositoryProvider);
    return await repository.addCoupon(coupon);
  };
});

final updateCouponProvider = Provider((ref) {
  return (String couponId, CouponModel coupon) async {
    final repository = ref.read(couponRepositoryProvider);
    await repository.updateCoupon(couponId, coupon);
  };
});

final deleteCouponProvider = Provider((ref) {
  return (String couponId) async {
    final repository = ref.read(couponRepositoryProvider);
    await repository.deleteCoupon(couponId);
  };
});

final toggleCouponStatusProvider = Provider((ref) {
  return (String couponId, bool isActive) async {
    final repository = ref.read(couponRepositoryProvider);
    await repository.toggleCouponStatus(couponId, isActive);
  };
});

// Search provider
final searchCouponsProvider = FutureProvider.family<List<CouponModel>, String>((ref, query) {
  final repository = ref.read(couponRepositoryProvider);
  return repository.searchCoupons(query);
});

// Get coupon by code provider
final getCouponByCodeProvider = FutureProvider.family<CouponModel?, String>((ref, code) {
  final repository = ref.read(couponRepositoryProvider);
  return repository.getCouponByCode(code);
});

// Validate coupon provider
final validateCouponProvider = Provider((ref) {
  return ({
    required String code,
    required double orderAmount,
    String? category,
    List<String>? productIds,
  }) async {
    final repository = ref.read(couponRepositoryProvider);
    return await repository.validateCoupon(
      code: code,
      orderAmount: orderAmount,
      category: category,
      productIds: productIds,
    );
  };
});

// Get coupons by type provider
final getCouponsByTypeProvider = StreamProvider.family<List<CouponModel>, String>((ref, type) {
  final repository = ref.read(couponRepositoryProvider);
  return repository.getCouponsByTypeStream(type);
});

// Get coupons by category provider
final getCouponsByCategoryProvider = FutureProvider.family<List<CouponModel>, String>((ref, category) {
  final repository = ref.read(couponRepositoryProvider);
  return repository.getCouponsByCategory(category);
});

// Increment usage count provider
final incrementUsageCountProvider = Provider((ref) {
  return (String couponId) async {
    final repository = ref.read(couponRepositoryProvider);
    await repository.incrementUsageCount(couponId);
  };
});

// Get expired coupons provider
final expiredCouponsProvider = FutureProvider<List<CouponModel>>((ref) {
  final repository = ref.read(couponRepositoryProvider);
  return repository.getExpiredCoupons();
});

// Coupon form state management
class CouponFormState {
  final String code;
  final String title;
  final String description;
  final String type;
  final double value;
  final double? minimumOrderAmount;
  final double? maximumDiscountAmount;
  final int? usageLimit;
  final List<String>? applicableCategories;
  final List<String>? applicableProducts;
  final bool isActive;
  final DateTime startDate;
  final DateTime endDate;
  final bool isLoading;
  final String? error;

  CouponFormState({
    this.code = '',
    this.title = '',
    this.description = '',
    this.type = 'percentage',
    this.value = 0.0,
    this.minimumOrderAmount,
    this.maximumDiscountAmount,
    this.usageLimit,
    this.applicableCategories,
    this.applicableProducts,
    this.isActive = true,
    DateTime? startDate,
    DateTime? endDate,
    this.isLoading = false,
    this.error,
  }) : startDate = startDate ?? DateTime.now(),
       endDate = endDate ?? DateTime.now().add(const Duration(days: 30));

  CouponFormState copyWith({
    String? code,
    String? title,
    String? description,
    String? type,
    double? value,
    double? minimumOrderAmount,
    double? maximumDiscountAmount,
    int? usageLimit,
    List<String>? applicableCategories,
    List<String>? applicableProducts,
    bool? isActive,
    DateTime? startDate,
    DateTime? endDate,
    bool? isLoading,
    String? error,
  }) {
    return CouponFormState(
      code: code ?? this.code,
      title: title ?? this.title,
      description: description ?? this.description,
      type: type ?? this.type,
      value: value ?? this.value,
      minimumOrderAmount: minimumOrderAmount ?? this.minimumOrderAmount,
      maximumDiscountAmount: maximumDiscountAmount ?? this.maximumDiscountAmount,
      usageLimit: usageLimit ?? this.usageLimit,
      applicableCategories: applicableCategories ?? this.applicableCategories,
      applicableProducts: applicableProducts ?? this.applicableProducts,
      isActive: isActive ?? this.isActive,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

class CouponFormNotifier extends StateNotifier<CouponFormState> {
  CouponFormNotifier() : super(CouponFormState());

  void updateCode(String code) {
    state = state.copyWith(code: code.toUpperCase());
  }

  void updateTitle(String title) {
    state = state.copyWith(title: title);
  }

  void updateDescription(String description) {
    state = state.copyWith(description: description);
  }

  void updateType(String type) {
    state = state.copyWith(type: type);
  }

  void updateValue(double value) {
    state = state.copyWith(value: value);
  }

  void updateMinimumOrderAmount(double? amount) {
    state = state.copyWith(minimumOrderAmount: amount);
  }

  void updateMaximumDiscountAmount(double? amount) {
    state = state.copyWith(maximumDiscountAmount: amount);
  }

  void updateUsageLimit(int? limit) {
    state = state.copyWith(usageLimit: limit);
  }

  void updateApplicableCategories(List<String>? categories) {
    state = state.copyWith(applicableCategories: categories);
  }

  void updateApplicableProducts(List<String>? products) {
    state = state.copyWith(applicableProducts: products);
  }

  void updateIsActive(bool isActive) {
    state = state.copyWith(isActive: isActive);
  }

  void updateStartDate(DateTime startDate) {
    state = state.copyWith(startDate: startDate);
  }

  void updateEndDate(DateTime endDate) {
    state = state.copyWith(endDate: endDate);
  }

  void setLoading(bool isLoading) {
    state = state.copyWith(isLoading: isLoading);
  }

  void setError(String? error) {
    state = state.copyWith(error: error);
  }

  void reset() {
    state = CouponFormState();
  }

  void loadCoupon(CouponModel coupon) {
    state = CouponFormState(
      code: coupon.code,
      title: coupon.title,
      description: coupon.description,
      type: coupon.type,
      value: coupon.value,
      minimumOrderAmount: coupon.minimumOrderAmount,
      maximumDiscountAmount: coupon.maximumDiscountAmount,
      usageLimit: coupon.usageLimit,
      applicableCategories: coupon.applicableCategories,
      applicableProducts: coupon.applicableProducts,
      isActive: coupon.isActive,
      startDate: coupon.startDate,
      endDate: coupon.endDate,
    );
  }

  CouponModel toCouponModel() {
    return CouponModel(
      id: '', // Will be set by Firestore
      code: state.code,
      title: state.title,
      description: state.description,
      type: state.type,
      value: state.value,
      minimumOrderAmount: state.minimumOrderAmount,
      maximumDiscountAmount: state.maximumDiscountAmount,
      usageLimit: state.usageLimit,
      applicableCategories: state.applicableCategories,
      applicableProducts: state.applicableProducts,
      isActive: state.isActive,
      startDate: state.startDate,
      endDate: state.endDate,
      createdAt: DateTime.now(),
    );
  }
}

final couponFormProvider = StateNotifierProvider<CouponFormNotifier, CouponFormState>((ref) {
  return CouponFormNotifier();
});
