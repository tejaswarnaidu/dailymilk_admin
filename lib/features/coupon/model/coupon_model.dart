import 'package:cloud_firestore/cloud_firestore.dart';

class CouponModel {
  final String id;
  final String code;
  final String title;
  final String description;
  final String type; // 'percentage', 'fixed', 'free_shipping'
  final double value; // percentage (0-100) or fixed amount
  final double? minimumOrderAmount;
  final double? maximumDiscountAmount;
  final int? usageLimit; // null = unlimited
  final int usageCount;
  final List<String>? applicableCategories; // null = all categories
  final List<String>? applicableProducts; // null = all products
  final bool isActive;
  final DateTime startDate;
  final DateTime endDate;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String createdBy;
  final Map<String, dynamic>? metadata;

  CouponModel({
    required this.id,
    required this.code,
    required this.title,
    this.description = '',
    required this.type,
    required this.value,
    this.minimumOrderAmount,
    this.maximumDiscountAmount,
    this.usageLimit,
    this.usageCount = 0,
    this.applicableCategories,
    this.applicableProducts,
    this.isActive = true,
    required this.startDate,
    required this.endDate,
    required this.createdAt,
    this.updatedAt,
    this.createdBy = 'admin',
    this.metadata,
  });

  // Create from Firestore document
  factory CouponModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return CouponModel.fromMap(data..['id'] = doc.id);
  }

  // Create from Map
  factory CouponModel.fromMap(Map<String, dynamic> map) {
    return CouponModel(
      id: map['id'] ?? '',
      code: map['code'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      type: map['type'] ?? 'percentage',
      value: (map['value'] ?? 0.0).toDouble(),
      minimumOrderAmount: map['minimumOrderAmount']?.toDouble(),
      maximumDiscountAmount: map['maximumDiscountAmount']?.toDouble(),
      usageLimit: map['usageLimit']?.toInt(),
      usageCount: map['usageCount'] ?? 0,
      applicableCategories: map['applicableCategories'] != null
          ? List<String>.from(map['applicableCategories'])
          : null,
      applicableProducts: map['applicableProducts'] != null
          ? List<String>.from(map['applicableProducts'])
          : null,
      isActive: map['isActive'] ?? true,
      startDate: map['startDate'] is Timestamp
          ? (map['startDate'] as Timestamp).toDate()
          : DateTime.parse(map['startDate']),
      endDate: map['endDate'] is Timestamp
          ? (map['endDate'] as Timestamp).toDate()
          : DateTime.parse(map['endDate']),
      createdAt: map['createdAt'] is Timestamp
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.parse(map['createdAt']),
      updatedAt: map['updatedAt'] is Timestamp
          ? (map['updatedAt'] as Timestamp).toDate()
          : map['updatedAt'] != null
              ? DateTime.parse(map['updatedAt'])
              : null,
      createdBy: map['createdBy'] ?? 'admin',
      metadata: map['metadata'],
    );
  }

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'code': code,
      'title': title,
      'description': description,
      'type': type,
      'value': value,
      'minimumOrderAmount': minimumOrderAmount,
      'maximumDiscountAmount': maximumDiscountAmount,
      'usageLimit': usageLimit,
      'usageCount': usageCount,
      'applicableCategories': applicableCategories,
      'applicableProducts': applicableProducts,
      'isActive': isActive,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
      'createdBy': createdBy,
      'metadata': metadata,
    };
  }

  // Check if coupon is currently valid
  bool get isCurrentlyActive {
    if (!isActive) return false;
    final now = DateTime.now();
    return now.isAfter(startDate) && now.isBefore(endDate);
  }

  // Check if coupon has usage limit reached
  bool get isUsageLimitReached {
    if (usageLimit == null) return false;
    return usageCount >= usageLimit!;
  }

  // Get discount display text
  String get discountText {
    switch (type) {
      case 'percentage':
        return '${value.toInt()}% OFF';
      case 'fixed':
        return '₹${value.toInt()} OFF';
      case 'free_shipping':
        return 'FREE SHIPPING';
      default:
        return 'DISCOUNT';
    }
  }

  // Get status display text
  String get statusText {
    if (!isActive) return 'INACTIVE';
    if (isUsageLimitReached) return 'LIMIT REACHED';
    final now = DateTime.now();
    if (now.isBefore(startDate)) return 'SCHEDULED';
    if (now.isAfter(endDate)) return 'EXPIRED';
    return 'ACTIVE';
  }

  // Create a copy with updated fields
  CouponModel copyWith({
    String? id,
    String? code,
    String? title,
    String? description,
    String? type,
    double? value,
    double? minimumOrderAmount,
    double? maximumDiscountAmount,
    int? usageLimit,
    int? usageCount,
    List<String>? applicableCategories,
    List<String>? applicableProducts,
    bool? isActive,
    DateTime? startDate,
    DateTime? endDate,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? createdBy,
    Map<String, dynamic>? metadata,
  }) {
    return CouponModel(
      id: id ?? this.id,
      code: code ?? this.code,
      title: title ?? this.title,
      description: description ?? this.description,
      type: type ?? this.type,
      value: value ?? this.value,
      minimumOrderAmount: minimumOrderAmount ?? this.minimumOrderAmount,
      maximumDiscountAmount: maximumDiscountAmount ?? this.maximumDiscountAmount,
      usageLimit: usageLimit ?? this.usageLimit,
      usageCount: usageCount ?? this.usageCount,
      applicableCategories: applicableCategories ?? this.applicableCategories,
      applicableProducts: applicableProducts ?? this.applicableProducts,
      isActive: isActive ?? this.isActive,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      createdBy: createdBy ?? this.createdBy,
      metadata: metadata ?? this.metadata,
    );
  }

  @override
  String toString() {
    return 'CouponModel(id: $id, code: $code, title: $title, type: $type, value: $value, isActive: $isActive)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CouponModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
