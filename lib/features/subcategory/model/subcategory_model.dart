import 'package:cloud_firestore/cloud_firestore.dart';

class SubcategoryModel {
  final String id;
  String name;
  String categoryId; // ID of the parent category
  String categoryName; // Name of the parent category for display
  String? imageUrl; // can be a network URL or base64/image path
  String status; // Publish or Unpublish
  final DateTime createdAt;

  SubcategoryModel({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.categoryName,
    this.imageUrl,
    required this.status,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory SubcategoryModel.fromMap(Map<String, dynamic> map, String docId) {
    return SubcategoryModel(
      id: docId,
      name: map['name'] ?? '',
      categoryId: map['categoryId'] ?? '',
      categoryName: map['categoryName'] ?? '',
      imageUrl: map['imageUrl'],
      status: map['status'] ?? 'Publish',
      createdAt: map['createdAt'] != null
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'categoryId': categoryId,
      'categoryName': categoryName,
      'imageUrl': imageUrl,
      'status': status,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  SubcategoryModel copyWith({
    String? id,
    String? name,
    String? categoryId,
    String? categoryName,
    String? imageUrl,
    String? status,
    DateTime? createdAt,
  }) {
    return SubcategoryModel(
      id: id ?? this.id,
      name: name ?? this.name,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      imageUrl: imageUrl ?? this.imageUrl,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
