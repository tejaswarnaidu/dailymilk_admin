import 'package:cloud_firestore/cloud_firestore.dart';

class DeliveryBoyStats {
  final int totalDeliveries;
  final int completedDeliveries;
  final int cancelledDeliveries;
  final double rating;

  DeliveryBoyStats({
    this.totalDeliveries = 0,
    this.completedDeliveries = 0,
    this.cancelledDeliveries = 0,
    this.rating = 0.0,
  });

  Map<String, dynamic> toMap() {
    return {
      'totalDeliveries': totalDeliveries,
      'completedDeliveries': completedDeliveries,
      'cancelledDeliveries': cancelledDeliveries,
      'rating': rating,
    };
  }

  factory DeliveryBoyStats.fromMap(Map<String, dynamic> map) {
    return DeliveryBoyStats(
      totalDeliveries: map['totalDeliveries'] ?? 0,
      completedDeliveries: map['completedDeliveries'] ?? 0,
      cancelledDeliveries: map['cancelledDeliveries'] ?? 0,
      rating: (map['rating'] ?? 0.0).toDouble(),
    );
  }
}

class DeliveryBoy {
  final String id;
  final String name;
  final String mobile;
  final String email;
  final String? password;
  final String? city;
  final String status;
  final double commission;
  final String address;
  final bool isAvailable; // Changed from isOnline to match Firebase
  final DeliveryBoyStats stats;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  DeliveryBoy({
    required this.id,
    required this.name,
    required this.mobile,
    required this.email,
    this.password,
    this.city,
    this.status = 'active',
    this.commission = 0.0,
    required this.address,
    this.isAvailable = true,
    DeliveryBoyStats? stats,
    this.createdAt,
    this.updatedAt,
  }) : stats = stats ?? DeliveryBoyStats();

  // Convert from Firestore document to DeliveryBoy object
  factory DeliveryBoy.fromMap(Map<String, dynamic> map, String documentId) {
    return DeliveryBoy(
      id: documentId,
      name: map['name'] ?? '',
      mobile: map['mobile'] ?? '',
      email: map['email'] ?? '',
      password: map['password'],
      city: map['city'],
      status: map['status'] ?? 'active',
      commission: (map['commission'] ?? 0.0).toDouble(),
      address: map['address'] ?? '',
      isAvailable: map['isAvailable'] ?? true,
      stats: map['stats'] != null 
          ? DeliveryBoyStats.fromMap(Map<String, dynamic>.from(map['stats']))
          : DeliveryBoyStats(),
      createdAt: map['createdAt'] != null 
          ? (map['createdAt'] as Timestamp).toDate()
          : null,
      updatedAt: map['updatedAt'] != null 
          ? (map['updatedAt'] as Timestamp).toDate()
          : null,
    );
  }

  // Convert DeliveryBoy object to Firestore document
  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'name': name,
      'mobile': mobile,
      'email': email,
      'status': status,
      'commission': commission,
      'address': address,
      'isAvailable': isAvailable,
      'stats': stats.toMap(),
    };

    // Add optional fields only if they're not null
    if (password != null) map['password'] = password;
    if (city != null) map['city'] = city;
    if (createdAt != null) map['createdAt'] = Timestamp.fromDate(createdAt!);
    if (updatedAt != null) map['updatedAt'] = Timestamp.fromDate(updatedAt!);

    return map;
  }

  // Create a copy with updated fields
  DeliveryBoy copyWith({
    String? id,
    String? name,
    String? mobile,
    String? email,
    String? password,
    String? city,
    String? status,
    double? commission,
    String? address,
    bool? isAvailable,
    DeliveryBoyStats? stats,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return DeliveryBoy(
      id: id ?? this.id,
      name: name ?? this.name,
      mobile: mobile ?? this.mobile,
      email: email ?? this.email,
      password: password ?? this.password,
      city: city ?? this.city,
      status: status ?? this.status,
      commission: commission ?? this.commission,
      address: address ?? this.address,
      isAvailable: isAvailable ?? this.isAvailable,
      stats: stats ?? this.stats,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
