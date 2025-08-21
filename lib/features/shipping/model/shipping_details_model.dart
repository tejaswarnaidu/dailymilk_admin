import 'package:cloud_firestore/cloud_firestore.dart';
import '../../orders/model/order_model.dart';

class ShippingDetailsModel {
  final String orderId;
  final String customerName;
  final String fullAddress;
  final String contactNumber;
  final String email;
  final String deliveryStatus;
  final DateTime orderDate;
  final DateTime? estimatedDeliveryDate;
  final DateTime? actualDeliveryDate;
  final String? deliveryBoyName;
  final String? deliveryBoyPhone;
  final String? trackingNumber;
  final List<String> deliveryInstructions;
  final String? notes;

  ShippingDetailsModel({
    required this.orderId,
    required this.customerName,
    required this.fullAddress,
    required this.contactNumber,
    required this.email,
    required this.deliveryStatus,
    required this.orderDate,
    this.estimatedDeliveryDate,
    this.actualDeliveryDate,
    this.deliveryBoyName,
    this.deliveryBoyPhone,
    this.trackingNumber,
    this.deliveryInstructions = const [],
    this.notes,
  });

  factory ShippingDetailsModel.fromOrder(OrderModel order) {
    // Calculate estimated delivery date (next day for daily milk)
    final estimatedDelivery = order.orderDate.add(const Duration(days: 1));
    
    return ShippingDetailsModel(
      orderId: order.orderId,
      customerName: order.customerName,
      fullAddress: order.customerAddress,
      contactNumber: order.phone,
      email: order.customerEmail,
      deliveryStatus: order.shippingStatus,
      orderDate: order.orderDate,
      estimatedDeliveryDate: estimatedDelivery,
      trackingNumber: 'TRK-${order.orderId}',
    );
  }

  String get statusColor {
    switch (deliveryStatus.toLowerCase()) {
      case 'delivered':
      case 'completed':
        return '#4CAF50'; // Green
      case 'out for delivery':
      case 'shipped':
        return '#FF9800'; // Orange
      case 'processing':
      case 'confirmed':
        return '#2196F3'; // Blue
      case 'cancelled':
        return '#F44336'; // Red
      default:
        return '#9E9E9E'; // Grey
    }
  }

  String get formattedOrderDate {
    return '${orderDate.day.toString().padLeft(2, '0')}/${orderDate.month.toString().padLeft(2, '0')}/${orderDate.year}';
  }

  String get formattedEstimatedDeliveryDate {
    if (estimatedDeliveryDate == null) return 'N/A';
    return '${estimatedDeliveryDate!.day.toString().padLeft(2, '0')}/${estimatedDeliveryDate!.month.toString().padLeft(2, '0')}/${estimatedDeliveryDate!.year}';
  }

  String get formattedActualDeliveryDate {
    if (actualDeliveryDate == null) return 'N/A';
    return '${actualDeliveryDate!.day.toString().padLeft(2, '0')}/${actualDeliveryDate!.month.toString().padLeft(2, '0')}/${actualDeliveryDate!.year}';
  }

  Map<String, dynamic> toMap() {
    return {
      'orderId': orderId,
      'customerName': customerName,
      'fullAddress': fullAddress,
      'contactNumber': contactNumber,
      'email': email,
      'deliveryStatus': deliveryStatus,
      'orderDate': Timestamp.fromDate(orderDate),
      'estimatedDeliveryDate': estimatedDeliveryDate != null 
          ? Timestamp.fromDate(estimatedDeliveryDate!) 
          : null,
      'actualDeliveryDate': actualDeliveryDate != null 
          ? Timestamp.fromDate(actualDeliveryDate!) 
          : null,
      'deliveryBoyName': deliveryBoyName,
      'deliveryBoyPhone': deliveryBoyPhone,
      'trackingNumber': trackingNumber,
      'deliveryInstructions': deliveryInstructions,
      'notes': notes,
    };
  }

  factory ShippingDetailsModel.fromMap(Map<String, dynamic> map) {
    return ShippingDetailsModel(
      orderId: map['orderId'] ?? '',
      customerName: map['customerName'] ?? '',
      fullAddress: map['fullAddress'] ?? '',
      contactNumber: map['contactNumber'] ?? '',
      email: map['email'] ?? '',
      deliveryStatus: map['deliveryStatus'] ?? '',
      orderDate: (map['orderDate'] as Timestamp).toDate(),
      estimatedDeliveryDate: map['estimatedDeliveryDate'] != null 
          ? (map['estimatedDeliveryDate'] as Timestamp).toDate() 
          : null,
      actualDeliveryDate: map['actualDeliveryDate'] != null 
          ? (map['actualDeliveryDate'] as Timestamp).toDate() 
          : null,
      deliveryBoyName: map['deliveryBoyName'],
      deliveryBoyPhone: map['deliveryBoyPhone'],
      trackingNumber: map['trackingNumber'],
      deliveryInstructions: List<String>.from(map['deliveryInstructions'] ?? []),
      notes: map['notes'],
    );
  }
}
