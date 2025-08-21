import 'package:cloud_firestore/cloud_firestore.dart';
import '../../orders/model/order_model.dart';

class InvoiceItem {
  final String productName;
  final int quantity;
  final double pricePerItem;
  final double totalPrice;

  InvoiceItem({
    required this.productName,
    required this.quantity,
    required this.pricePerItem,
  }) : totalPrice = quantity * pricePerItem;

  factory InvoiceItem.fromOrderItem(OrderItem orderItem) {
    return InvoiceItem(
      productName: orderItem.itemName,
      quantity: orderItem.quantity,
      pricePerItem: orderItem.price,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'productName': productName,
      'quantity': quantity,
      'pricePerItem': pricePerItem,
      'totalPrice': totalPrice,
    };
  }

  factory InvoiceItem.fromMap(Map<String, dynamic> map) {
    return InvoiceItem(
      productName: map['productName'] ?? '',
      quantity: map['quantity']?.toInt() ?? 0,
      pricePerItem: map['pricePerItem']?.toDouble() ?? 0.0,
    );
  }
}

class InvoiceModel {
  final String invoiceNumber;
  final String orderId;
  final DateTime orderDate;
  final DateTime invoiceDate;
  final String customerName;
  final String customerEmail;
  final String customerPhone;
  final String shippingAddress;
  final List<InvoiceItem> items;
  final double totalAmount;
  final String paymentStatus;
  final String companyName;
  final String companyAddress;
  final String companyPhone;
  final String companyEmail;
  final String? notes;

  InvoiceModel({
    required this.invoiceNumber,
    required this.orderId,
    required this.orderDate,
    required this.invoiceDate,
    required this.customerName,
    required this.customerEmail,
    required this.customerPhone,
    required this.shippingAddress,
    required this.items,
    required this.totalAmount,
    required this.paymentStatus,
    this.companyName = 'Daily Milk Admin',
    this.companyAddress = 'Your Company Address',
    this.companyPhone = '+91-XXXXXXXXXX',
    this.companyEmail = 'admin@dailymilk.com',
    this.notes,
  });

  factory InvoiceModel.fromOrder(OrderModel order) {
    return InvoiceModel(
      invoiceNumber: 'INV-${order.orderId}',
      orderId: order.orderId,
      orderDate: order.orderDate,
      invoiceDate: DateTime.now(),
      customerName: order.customerName,
      customerEmail: order.customerEmail,
      customerPhone: order.phone,
      shippingAddress: order.customerAddress,
      items: order.orderItems.map((item) => InvoiceItem.fromOrderItem(item)).toList(),
      totalAmount: order.totalAmount,
      paymentStatus: order.paymentStatus,
    );
  }

  double get subtotal => items.fold(0.0, (sum, item) => sum + item.totalPrice);
  double get taxAmount => subtotal * 0.05; // 5% tax
  double get grandTotal => subtotal + taxAmount;

  String get formattedOrderDate {
    return '${orderDate.day.toString().padLeft(2, '0')}/${orderDate.month.toString().padLeft(2, '0')}/${orderDate.year}';
  }

  String get formattedInvoiceDate {
    return '${invoiceDate.day.toString().padLeft(2, '0')}/${invoiceDate.month.toString().padLeft(2, '0')}/${invoiceDate.year}';
  }

  Map<String, dynamic> toMap() {
    return {
      'invoiceNumber': invoiceNumber,
      'orderId': orderId,
      'orderDate': Timestamp.fromDate(orderDate),
      'invoiceDate': Timestamp.fromDate(invoiceDate),
      'customerName': customerName,
      'customerEmail': customerEmail,
      'customerPhone': customerPhone,
      'shippingAddress': shippingAddress,
      'items': items.map((item) => item.toMap()).toList(),
      'totalAmount': totalAmount,
      'paymentStatus': paymentStatus,
      'companyName': companyName,
      'companyAddress': companyAddress,
      'companyPhone': companyPhone,
      'companyEmail': companyEmail,
      'notes': notes,
    };
  }

  factory InvoiceModel.fromMap(Map<String, dynamic> map) {
    return InvoiceModel(
      invoiceNumber: map['invoiceNumber'] ?? '',
      orderId: map['orderId'] ?? '',
      orderDate: (map['orderDate'] as Timestamp).toDate(),
      invoiceDate: (map['invoiceDate'] as Timestamp).toDate(),
      customerName: map['customerName'] ?? '',
      customerEmail: map['customerEmail'] ?? '',
      customerPhone: map['customerPhone'] ?? '',
      shippingAddress: map['shippingAddress'] ?? '',
      items: (map['items'] as List<dynamic>?)
              ?.map((item) => InvoiceItem.fromMap(item))
              .toList() ??
          [],
      totalAmount: map['totalAmount']?.toDouble() ?? 0.0,
      paymentStatus: map['paymentStatus'] ?? '',
      companyName: map['companyName'] ?? 'Daily Milk Admin',
      companyAddress: map['companyAddress'] ?? '',
      companyPhone: map['companyPhone'] ?? '',
      companyEmail: map['companyEmail'] ?? '',
      notes: map['notes'],
    );
  }
}
