import 'package:cloud_firestore/cloud_firestore.dart';

class OrderItem {
  final String itemName;
  final int quantity;
  final double price;

  OrderItem({
    required this.itemName,
    required this.quantity,
    required this.price,
  });

  Map<String, dynamic> toMap() {
    return {
      'itemName': itemName,
      'quantity': quantity,
      'price': price,
    };
  }

  factory OrderItem.fromMap(Map<String, dynamic> map) {
    return OrderItem(
      itemName: map['itemName'] ?? '',
      quantity: map['quantity']?.toInt() ?? 0,
      price: map['price']?.toDouble() ?? 0.0,
    );
  }

  double get totalPrice => quantity * price;
}

class ShippingDetails {
  final String fullName;
  final String phoneNumber;
  final String? emailAddress;
  final String streetAddress;
  final String? landmark;
  final String city;
  final String state;
  final String postalCode;
  final String country;
  final String? alternatePhone;
  final String? specialInstructions;
  final String? trackingNumber;
  final String? courierName;
  final DateTime? estimatedDeliveryDate;
  final String? deliveryPartner;

  ShippingDetails({
    required this.fullName,
    required this.phoneNumber,
    this.emailAddress,
    required this.streetAddress,
    this.landmark,
    required this.city,
    required this.state,
    required this.postalCode,
    required this.country,
    this.alternatePhone,
    this.specialInstructions,
    this.trackingNumber,
    this.courierName,
    this.estimatedDeliveryDate,
    this.deliveryPartner,
  });

  Map<String, dynamic> toMap() {
    return {
      'fullName': fullName,
      'phoneNumber': phoneNumber,
      'emailAddress': emailAddress,
      'streetAddress': streetAddress,
      'landmark': landmark,
      'city': city,
      'state': state,
      'postalCode': postalCode,
      'country': country,
      'alternatePhone': alternatePhone,
      'specialInstructions': specialInstructions,
      'trackingNumber': trackingNumber,
      'courierName': courierName,
      'estimatedDeliveryDate': estimatedDeliveryDate != null 
          ? Timestamp.fromDate(estimatedDeliveryDate!) 
          : null,
      'deliveryPartner': deliveryPartner,
    };
  }

  factory ShippingDetails.fromMap(Map<String, dynamic> map) {
    return ShippingDetails(
      fullName: map['fullName'] ?? map['customerName'] ?? 'Unknown',
      phoneNumber: map['phoneNumber'] ?? map['phone'] ?? '',
      emailAddress: map['emailAddress'] ?? map['email'] ?? map['customerEmail'],
      streetAddress: map['streetAddress'] ?? map['address'] ?? map['customerAddress'] ?? '',
      landmark: map['landmark'],
      city: map['city'] ?? 'Unknown City',
      state: map['state'] ?? 'Unknown State',
      postalCode: map['postalCode'] ?? map['pinCode'] ?? '000000',
      country: map['country'] ?? 'India',
      alternatePhone: map['alternatePhone'],
      specialInstructions: map['specialInstructions'],
      trackingNumber: map['trackingNumber'],
      courierName: map['courierName'],
      estimatedDeliveryDate: map['estimatedDeliveryDate'] != null 
          ? (map['estimatedDeliveryDate'] as Timestamp).toDate()
          : null,
      deliveryPartner: map['deliveryPartner'],
    );
  }

  String get formattedAddress {
    final parts = <String>[];
    if (streetAddress.isNotEmpty) parts.add(streetAddress);
    if (landmark != null && landmark!.isNotEmpty) parts.add('Near $landmark');
    if (city.isNotEmpty) parts.add(city);
    if (state.isNotEmpty) parts.add(state);
    if (postalCode.isNotEmpty) parts.add(postalCode);
    if (country.isNotEmpty && country != 'India') parts.add(country);
    
    return parts.join(', ');
  }

  String get shortAddress {
    return '$streetAddress, $city, $state - $postalCode';
  }
}

class OrderModel {
  final String orderId;
  final String customerName;
  final String customerEmail;
  final String customerAddress;
  final String phone;
  final List<OrderItem> orderItems;
  final double totalAmount;
  final String shippingStatus;
  final String paymentStatus;
  final String paymentMethod;
  final DateTime orderDate;
  final ShippingDetails? shippingDetails;
  final DateTime? estimatedDeliveryDate;
  final String? trackingNumber;
  final String? courierName;
  final String? specialInstructions;

  OrderModel({
    required this.orderId,
    required this.customerName,
    required this.customerEmail,
    required this.customerAddress,
    required this.phone,
    required this.orderItems,
    required this.totalAmount,
    required this.shippingStatus,
    required this.paymentStatus,
    this.paymentMethod = 'COD',
    required this.orderDate,
    this.shippingDetails,
    this.estimatedDeliveryDate,
    this.trackingNumber,
    this.courierName,
    this.specialInstructions,
  });

  Map<String, dynamic> toMap() {
    return {
      'orderId': orderId,
      'customerName': customerName,
      'customerEmail': customerEmail,
      'customerAddress': customerAddress,
      'phone': phone,
      'orderItems': orderItems.map((item) => item.toMap()).toList(),
      'totalAmount': totalAmount,
      'shippingStatus': shippingStatus,
      'paymentStatus': paymentStatus,
      'paymentMethod': paymentMethod,
      'orderDate': Timestamp.fromDate(orderDate),
      'shippingDetails': shippingDetails?.toMap(),
      'estimatedDeliveryDate': estimatedDeliveryDate != null 
          ? Timestamp.fromDate(estimatedDeliveryDate!) 
          : null,
      'trackingNumber': trackingNumber,
      'courierName': courierName,
      'specialInstructions': specialInstructions,
    };
  }

  factory OrderModel.fromMap(Map<String, dynamic> map, String documentId) {
    // Handle different possible field names from your Firestore
    String status = 'completed'; // Default since it's from completed_orders
    if (map.containsKey('shippingStatus')) {
      status = map['shippingStatus'];
    } else if (map.containsKey('status')) {
      status = map['status'];
    } else if (map.containsKey('completedBy')) {
      // If there's a completedBy field, it's definitely completed
      status = 'completed';
    }
    
    // Handle real Firestore data structure
    if (map.containsKey('completedBy')) {
      status = 'completed';
    }
    
    // Handle date fields - be more flexible
    DateTime orderDateTime = DateTime.now();
    try {
      if (map['completedAt'] != null) {
        if (map['completedAt'] is Timestamp) {
          orderDateTime = (map['completedAt'] as Timestamp).toDate();
        } else if (map['completedAt'] is String) {
          orderDateTime = DateTime.parse(map['completedAt']);
        }
      } else if (map['orderDate'] != null) {
        if (map['orderDate'] is Timestamp) {
          orderDateTime = (map['orderDate'] as Timestamp).toDate();
        } else if (map['orderDate'] is String) {
          orderDateTime = DateTime.parse(map['orderDate']);
        }
      } else if (map['createdAt'] != null) {
        if (map['createdAt'] is Timestamp) {
          orderDateTime = (map['createdAt'] as Timestamp).toDate();
        } else if (map['createdAt'] is String) {
          orderDateTime = DateTime.parse(map['createdAt']);
        }
      }
    } catch (e) {
      print('⚠️ Date parsing error: $e');
      orderDateTime = DateTime.now();
    }

    // Handle items - be flexible with field names
    List<OrderItem> items = [];
    if (map['orderItems'] != null) {
      try {
        items = (map['orderItems'] as List)
            .map((item) => OrderItem.fromMap(item))
            .toList();
      } catch (e) {
        print('⚠️ Error parsing orderItems: $e');
      }
    } else if (map['items'] != null) {
      try {
        items = (map['items'] as List)
            .map((item) => OrderItem.fromMap(item))
            .toList();
      } catch (e) {
        print('⚠️ Error parsing items: $e');
      }
    }

    // Handle customer name - be flexible
    String customerName = 'Unknown Customer';
    if (map['customerName'] != null) {
      customerName = map['customerName'];
    } else if (map['customer_name'] != null) {
      customerName = map['customer_name'];
    } else if (map['name'] != null) {
      customerName = map['name'];
    } else if (documentId.isNotEmpty) {
      // Create a better customer name from document ID
      customerName = 'Customer ${documentId.substring(0, 8)}';
    }
    
    // Handle real Firestore data structure - use document ID for customer name
    if (documentId.isNotEmpty && !map.containsKey('customerName') && !map.containsKey('customer_name') && !map.containsKey('name')) {
      customerName = 'Customer ${documentId.substring(0, 8)}';
    }
    
    String customerAddress = 'Address not provided';
    if (map['customerAddress'] != null) {
      customerAddress = map['customerAddress'];
    } else if (map['address'] != null) {
      customerAddress = map['address'];
    } else if (map['deliveryAddress'] != null) {
      customerAddress = map['deliveryAddress'];
    }
    
    String phone = '+91-XXXXXXXXXX';
    if (map['phone'] != null) {
      phone = map['phone'];
    } else if (map['customer_phone'] != null) {
      phone = map['customer_phone'];
    } else if (map['phoneNumber'] != null) {
      phone = map['phoneNumber'];
    }

    String customerEmail = 'customer@example.com';
    if (map['customerEmail'] != null) {
      customerEmail = map['customerEmail'];
    } else if (map['email'] != null) {
      customerEmail = map['email'];
    } else if (map['customer_email'] != null) {
      customerEmail = map['customer_email'];
    }

    String paymentStatus = 'Paid';
    if (map['paymentStatus'] != null) {
      paymentStatus = map['paymentStatus'];
    } else if (map['payment_status'] != null) {
      paymentStatus = map['payment_status'];
    } else if (map['paid'] != null) {
      paymentStatus = map['paid'] == true ? 'Paid' : 'Unpaid';
    }

    String paymentMethod = 'COD';
    if (map['paymentMethod'] != null) {
      paymentMethod = map['paymentMethod'];
    } else if (map['payment_method'] != null) {
      paymentMethod = map['payment_method'];
    }

    // Parse shipping details
    ShippingDetails? shippingDetails;
    if (map['shippingDetails'] != null) {
      try {
        shippingDetails = ShippingDetails.fromMap(map['shippingDetails']);
      } catch (e) {
        print('⚠️ Error parsing shippingDetails: $e');
      }
    }

    // Parse estimated delivery date
    DateTime? estimatedDeliveryDate;
    if (map['estimatedDeliveryDate'] != null) {
      try {
        if (map['estimatedDeliveryDate'] is Timestamp) {
          estimatedDeliveryDate = (map['estimatedDeliveryDate'] as Timestamp).toDate();
        } else if (map['estimatedDeliveryDate'] is String) {
          estimatedDeliveryDate = DateTime.parse(map['estimatedDeliveryDate']);
        }
      } catch (e) {
        print('⚠️ Error parsing estimatedDeliveryDate: $e');
      }
    }
    
    return OrderModel(
      orderId: map['orderId'] ?? documentId,
      customerName: customerName,
      customerEmail: customerEmail,
      customerAddress: customerAddress,
      phone: phone,
      orderItems: items,
      totalAmount: (map['totalAmount'] ?? map['total'] ?? map['amount'] ?? 150.0).toDouble(),
      shippingStatus: status,
      paymentStatus: paymentStatus,
      paymentMethod: paymentMethod,
      orderDate: orderDateTime,
      shippingDetails: shippingDetails,
      estimatedDeliveryDate: estimatedDeliveryDate,
      trackingNumber: map['trackingNumber'],
      courierName: map['courierName'],
      specialInstructions: map['specialInstructions'],
    );
  }

  factory OrderModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return OrderModel.fromMap(data, doc.id);
  }

  OrderModel copyWith({
    String? orderId,
    String? customerName,
    String? customerEmail,
    String? customerAddress,
    String? phone,
    List<OrderItem>? orderItems,
    double? totalAmount,
    String? shippingStatus,
    String? paymentStatus,
    String? paymentMethod,
    DateTime? orderDate,
    ShippingDetails? shippingDetails,
    DateTime? estimatedDeliveryDate,
    String? trackingNumber,
    String? courierName,
    String? specialInstructions,
  }) {
    return OrderModel(
      orderId: orderId ?? this.orderId,
      customerName: customerName ?? this.customerName,
      customerEmail: customerEmail ?? this.customerEmail,
      customerAddress: customerAddress ?? this.customerAddress,
      phone: phone ?? this.phone,
      orderItems: orderItems ?? this.orderItems,
      totalAmount: totalAmount ?? this.totalAmount,
      shippingStatus: shippingStatus ?? this.shippingStatus,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      orderDate: orderDate ?? this.orderDate,
      shippingDetails: shippingDetails ?? this.shippingDetails,
      estimatedDeliveryDate: estimatedDeliveryDate ?? this.estimatedDeliveryDate,
      trackingNumber: trackingNumber ?? this.trackingNumber,
      courierName: courierName ?? this.courierName,
      specialInstructions: specialInstructions ?? this.specialInstructions,
    );
  }

  String get formattedOrderDate {
    return '${orderDate.day}/${orderDate.month}/${orderDate.year}';
  }

  String get formattedTotalAmount {
    return '₹${totalAmount.toStringAsFixed(2)}';
  }

  bool get hasInvoice => paymentStatus.toLowerCase() == 'paid';

  String get formattedEstimatedDeliveryDate {
    if (estimatedDeliveryDate == null) return 'Not set';
    return '${estimatedDeliveryDate!.day}/${estimatedDeliveryDate!.month}/${estimatedDeliveryDate!.year}';
  }

  String get deliveryAddress {
    if (shippingDetails != null) {
      return shippingDetails!.formattedAddress;
    }
    return customerAddress;
  }

  String get deliveryPhone {
    if (shippingDetails != null && shippingDetails!.phoneNumber.isNotEmpty) {
      return shippingDetails!.phoneNumber;
    }
    return phone;
  }
}
