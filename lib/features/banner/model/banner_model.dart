import 'package:cloud_firestore/cloud_firestore.dart';

class BannerModel {
  final String id;
  final String title;
  final String description;
  final String category;
  final String imageUrl;
  final String status;
  final String type; // 'promotional', 'category', 'product', 'seasonal'
  final String? actionType; // 'navigate', 'external_link', 'product_detail'
  final String? actionValue; // category_id, product_id, or URL
  final int priority; // Display order priority
  final bool isActive;
  final DateTime? startDate;
  final DateTime? endDate;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final Map<String, dynamic>? metadata; // Additional data for Teja app

  BannerModel({
    required this.id,
    required this.title,
    this.description = '',
    required this.category,
    required this.imageUrl,
    this.status = 'active',
    this.type = 'promotional',
    this.actionType,
    this.actionValue,
    this.priority = 0,
    this.isActive = true,
    this.startDate,
    this.endDate,
    this.createdAt,
    this.updatedAt,
    this.metadata,
  });

  // Create from Firestore document
  factory BannerModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return BannerModel.fromMap(data, doc.id);
  }

  // Create from Map with document ID
  factory BannerModel.fromMap(Map<String, dynamic> map, String documentId) {
    return BannerModel(
      id: documentId,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      category: map['category'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      status: map['status'] ?? 'active',
      type: map['type'] ?? 'promotional',
      actionType: map['actionType'],
      actionValue: map['actionValue'],
      priority: map['priority'] ?? 0,
      isActive: map['isActive'] ?? true,
      startDate: map['startDate'] != null 
          ? (map['startDate'] as Timestamp).toDate() 
          : null,
      endDate: map['endDate'] != null 
          ? (map['endDate'] as Timestamp).toDate() 
          : null,
      createdAt: map['createdAt'] != null 
          ? (map['createdAt'] as Timestamp).toDate() 
          : null,
      updatedAt: map['updatedAt'] != null 
          ? (map['updatedAt'] as Timestamp).toDate() 
          : null,
      metadata: map['metadata'] != null 
          ? Map<String, dynamic>.from(map['metadata']) 
          : null,
    );
  }

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'title': title,
      'description': description,
      'category': category,
      'imageUrl': imageUrl,
      'status': status,
      'type': type,
      'priority': priority,
      'isActive': isActive,
    };

    // Add optional fields only if they're not null
    if (actionType != null) map['actionType'] = actionType;
    if (actionValue != null) map['actionValue'] = actionValue;
    if (startDate != null) map['startDate'] = Timestamp.fromDate(startDate!);
    if (endDate != null) map['endDate'] = Timestamp.fromDate(endDate!);
    if (createdAt != null) map['createdAt'] = Timestamp.fromDate(createdAt!);
    if (updatedAt != null) map['updatedAt'] = Timestamp.fromDate(updatedAt!);
    if (metadata != null) map['metadata'] = metadata;

    return map;
  }

  // Convert to Teja app format
  Map<String, dynamic> toTejaFormat() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'imageUrl': imageUrl,
      'type': type,
      'actionType': actionType,
      'actionValue': actionValue,
      'priority': priority,
      'isActive': isActive && _isCurrentlyActive(),
      'startDate': startDate?.toIso8601String(),
      'endDate': endDate?.toIso8601String(),
      'metadata': metadata ?? {},
    };
  }

  // Check if banner is currently active based on dates
  bool _isCurrentlyActive() {
    final now = DateTime.now();
    
    if (startDate != null && now.isBefore(startDate!)) {
      return false; // Not started yet
    }
    
    if (endDate != null && now.isAfter(endDate!)) {
      return false; // Expired
    }
    
    return isActive;
  }

  // Create a copy with updated fields
  BannerModel copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    String? imageUrl,
    String? status,
    String? type,
    String? actionType,
    String? actionValue,
    int? priority,
    bool? isActive,
    DateTime? startDate,
    DateTime? endDate,
    DateTime? createdAt,
    DateTime? updatedAt,
    Map<String, dynamic>? metadata,
  }) {
    return BannerModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      imageUrl: imageUrl ?? this.imageUrl,
      status: status ?? this.status,
      type: type ?? this.type,
      actionType: actionType ?? this.actionType,
      actionValue: actionValue ?? this.actionValue,
      priority: priority ?? this.priority,
      isActive: isActive ?? this.isActive,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      metadata: metadata ?? this.metadata,
    );
  }

  @override
  String toString() {
    return 'BannerModel(id: $id, title: $title, category: $category, type: $type, isActive: ${_isCurrentlyActive()})';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is BannerModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
