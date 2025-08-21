import 'package:cloud_firestore/cloud_firestore.dart';

class NormalOrder {
  final String id;
  final String deliveryAddress;
  final DateTime? deliveryDate;
  final String email;
  final bool isSubscribed;
  final List<OrderItem> items;
  final String status;
  final String? deliveryBoyName;
  final DateTime? createdAt;
  final DateTime? orderDate;
  final String orderId;
  final String phone;
  final double totalAmount;
  final String userId;
  final String username;
  final String notes;

  NormalOrder({
    required this.id,
    required this.deliveryAddress,
    this.deliveryDate,
    required this.email,
    required this.isSubscribed,
    required this.items,
    this.status = 'pending',
    this.deliveryBoyName,
    this.createdAt,
    this.orderDate,
    this.orderId = '',
    this.phone = '',
    this.totalAmount = 0.0,
    this.userId = '',
    this.username = '',
    this.notes = '',
  });

  factory NormalOrder.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    print('🔍 Parsing order ${doc.id} with data: $data');
    
    // Handle items array - it can be array of objects or simple array
    List<OrderItem> orderItems = [];
    if (data['items'] != null) {
      try {
        final itemsData = data['items'] as List<dynamic>;
        orderItems = itemsData.map((item) {
          if (item is Map<String, dynamic>) {
            return OrderItem.fromMap(item);
          } else {
            // If items is just a simple array, create basic OrderItem
            return OrderItem(
              id: item['id']?.toString() ?? '',
              category: item['category']?.toString() ?? '',
              description: item['description']?.toString() ?? item.toString(),
            );
          }
        }).toList();
      } catch (e) {
        print('⚠️ Error parsing items for order ${doc.id}: $e');
        orderItems = [];
      }
    }

    // Handle date parsing more safely
    DateTime? parsedDeliveryDate;
    if (data['deliveryDate'] != null) {
      try {
        if (data['deliveryDate'] is Timestamp) {
          parsedDeliveryDate = (data['deliveryDate'] as Timestamp).toDate();
        } else if (data['deliveryDate'] is String) {
          parsedDeliveryDate = DateTime.tryParse(data['deliveryDate']);
        }
      } catch (e) {
        print('⚠️ Error parsing deliveryDate: $e');
      }
    }

    DateTime? parsedCreatedAt;
    if (data['createdAt'] != null) {
      try {
        if (data['createdAt'] is Timestamp) {
          parsedCreatedAt = (data['createdAt'] as Timestamp).toDate();
        }
      } catch (e) {
        print('⚠️ Error parsing createdAt: $e');
      }
    }

    DateTime? parsedOrderDate;
    if (data['orderDate'] != null) {
      try {
        if (data['orderDate'] is Timestamp) {
          parsedOrderDate = (data['orderDate'] as Timestamp).toDate();
        }
      } catch (e) {
        print('⚠️ Error parsing orderDate: $e');
      }
    }
    
    final order = NormalOrder(
      id: doc.id,
      deliveryAddress: data['deliveryAddress']?.toString() ?? 'No address provided',
      deliveryDate: parsedDeliveryDate,
      email: data['email']?.toString() ?? 'No email provided',
      isSubscribed: data['isSubscribed'] == true,
      items: orderItems,
      status: data['status']?.toString() ?? 'pending',
      deliveryBoyName: data['deliveryBoyName']?.toString(),
      createdAt: parsedCreatedAt,
      orderDate: parsedOrderDate,
      orderId: data['orderId']?.toString() ?? '',
      phone: data['phone']?.toString() ?? '',
      totalAmount: (data['totalAmount'] ?? 0).toDouble(),
      userId: data['userId']?.toString() ?? '',
      username: data['username']?.toString() ?? '',
      notes: data['notes']?.toString() ?? '',
    );

    print('✅ Successfully created order: ${order.id}');
    return order;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'deliveryAddress': deliveryAddress,
      'deliveryDate': deliveryDate != null ? Timestamp.fromDate(deliveryDate!) : null,
      'email': email,
      'isSubscribed': isSubscribed,
      'items': items.map((item) => item.toMap()).toList(),
      'status': status,
      'deliveryBoyName': deliveryBoyName,
      'createdAt': createdAt != null ? Timestamp.fromDate(createdAt!) : null,
    };
  }
}

class OrderItem {
  final String id;
  final String category;
  final String description;
  final String name;
  final String imageUrl;
  final bool isAvailable;
  final bool isDiscounted;
  final double originalPrice;
  final double price;
  final int stock;
  final String subcategory;
  final String unit;
  final int quantity;

  OrderItem({
    required this.id,
    required this.category,
    this.description = '',
    this.name = '',
    this.imageUrl = '',
    this.isAvailable = true,
    this.isDiscounted = false,
    this.originalPrice = 0.0,
    this.price = 0.0,
    this.stock = 0,
    this.subcategory = '',
    this.unit = '',
    this.quantity = 1,
  });

  factory OrderItem.fromMap(Map<String, dynamic> map) {
    print('🔍 Parsing order item: $map');
    return OrderItem(
      id: map['id']?.toString() ?? '',
      category: map['category']?.toString() ?? '',
      description: map['description']?.toString() ?? '',
      name: map['name']?.toString() ?? '',
      imageUrl: map['imageUrl']?.toString() ?? '',
      isAvailable: map['isAvailable'] == true,
      isDiscounted: map['isDiscounted'] == true,
      originalPrice: (map['originalPrice'] ?? 0).toDouble(),
      price: (map['price'] ?? 0).toDouble(),
      stock: (map['stock'] ?? 0).toInt(),
      subcategory: map['subcategory']?.toString() ?? '',
      unit: map['unit']?.toString() ?? '',
      quantity: (map['quantity'] ?? 1).toInt(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'category': category,
      'description': description,
      'name': name,
      'imageUrl': imageUrl,
      'isAvailable': isAvailable,
      'isDiscounted': isDiscounted,
      'originalPrice': originalPrice,
      'price': price,
      'stock': stock,
      'subcategory': subcategory,
      'unit': unit,
      'quantity': quantity,
    };
  }
}
