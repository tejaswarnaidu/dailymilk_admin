import 'package:cloud_firestore/cloud_firestore.dart';
import '../features/orders/model/order_model.dart';

class SampleOrdersCreator {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static Future<void> createSampleCompletedOrders() async {
    print('🎯 Creating sample completed orders with invoices...');

    try {
      // Sample Order 1 - Completed with Invoice
      final order1 = OrderModel(
        orderId: DateTime.now().millisecondsSinceEpoch.toString(),
        customerName: 'John Doe',
        customerEmail: 'john.doe@example.com',
        customerAddress: '123 Main Street, City Center, PIN: 123456',
        phone: '+91-9876543210',
        orderItems: [
          OrderItem(itemName: 'Fresh Milk 1L', quantity: 2, price: 60.0),
          OrderItem(itemName: 'Organic Butter 200g', quantity: 1, price: 180.0),
          OrderItem(itemName: 'Greek Yogurt 500g', quantity: 1, price: 120.0),
        ],
        totalAmount: 420.0,
        shippingStatus: 'completed',
        paymentStatus: 'paid',
        orderDate: DateTime.now().subtract(const Duration(days: 2)),

      );

      // Sample Order 2 - Completed without Invoice
      final order2 = OrderModel(
        orderId: (DateTime.now().millisecondsSinceEpoch + 1).toString(),
        customerName: 'Sarah Johnson',
        customerEmail: 'sarah.johnson@example.com',
        customerAddress: '456 Oak Avenue, Residential Area, PIN: 654321',
        phone: '+91-8765432109',
        orderItems: [
          OrderItem(itemName: 'Skimmed Milk 500ml', quantity: 4, price: 35.0),
          OrderItem(itemName: 'Paneer 250g', quantity: 1, price: 90.0),
        ],
        totalAmount: 230.0,
        shippingStatus: 'completed',
        paymentStatus: 'paid',
        orderDate: DateTime.now().subtract(const Duration(days: 1)),
        // No invoiceUrl - to test without invoice
      );

      // Sample Order 3 - Delivered with Invoice
      final order3 = OrderModel(
        orderId: (DateTime.now().millisecondsSinceEpoch + 2).toString(),
        customerName: 'Mike Wilson',
        customerEmail: 'mike.wilson@example.com',
        customerAddress: '789 Pine Road, Suburb District, PIN: 789012',
        phone: '+91-7654321098',
        orderItems: [
          OrderItem(itemName: 'Whole Milk 1L', quantity: 3, price: 65.0),
          OrderItem(itemName: 'Cheese Slices 200g', quantity: 2, price: 150.0),
          OrderItem(itemName: 'Cream 250ml', quantity: 1, price: 80.0),
        ],
        totalAmount: 575.0,
        shippingStatus: 'delivered',
        paymentStatus: 'paid',
        orderDate: DateTime.now().subtract(const Duration(hours: 12)),

      );

      // Add orders to Firestore using auto-generated IDs
      await _firestore.collection('orders').add(order1.toMap());
      await _firestore.collection('orders').add(order2.toMap());
      await _firestore.collection('orders').add(order3.toMap());

      print('✅ Sample orders created successfully!');
      print('📦 Order 1: ${order1.customerName} - ₹${order1.totalAmount} (With Invoice)');
      print('📦 Order 2: ${order2.customerName} - ₹${order2.totalAmount} (No Invoice)');
      print('📦 Order 3: ${order3.customerName} - ₹${order3.totalAmount} (With Invoice)');

    } catch (e) {
      print('❌ Error creating sample orders: $e');
    }
  }

  static Future<void> createMoreSampleOrders() async {
    print('🎯 Creating more sample orders with different statuses...');

    try {
      final orders = [
        // Pending Orders
        OrderModel(
          orderId: 'ORD004',
          customerName: 'Emma Brown',
          customerEmail: 'emma.brown@example.com',
          customerAddress: '321 Elm Street, Downtown, PIN: 321654',
          phone: '+91-6543210987',
          orderItems: [
            OrderItem(itemName: 'Toned Milk 1L', quantity: 2, price: 55.0),
          ],
          totalAmount: 110.0,
          shippingStatus: 'pending',
          paymentStatus: 'pending',
          orderDate: DateTime.now().subtract(const Duration(hours: 6)),
        ),

        // Processing Orders
        OrderModel(
          orderId: 'ORD005',
          customerName: 'David Lee',
          customerEmail: 'david.lee@example.com',
          customerAddress: '654 Maple Drive, Uptown, PIN: 987654',
          phone: '+91-5432109876',
          orderItems: [
            OrderItem(itemName: 'Organic Milk 1L', quantity: 1, price: 85.0),
            OrderItem(itemName: 'Cottage Cheese 300g', quantity: 1, price: 110.0),
          ],
          totalAmount: 195.0,
          shippingStatus: 'processing',
          paymentStatus: 'paid',
          orderDate: DateTime.now().subtract(const Duration(hours: 4)),
        ),

        // Shipped Orders
        OrderModel(
          orderId: 'ORD006',
          customerName: 'Lisa Garcia',
          customerEmail: 'lisa.garcia@example.com',
          customerAddress: '987 Cedar Lane, Midtown, PIN: 456789',
          phone: '+91-4321098765',
          orderItems: [
            OrderItem(itemName: 'Low Fat Milk 500ml', quantity: 6, price: 40.0),
            OrderItem(itemName: 'Ghee 500g', quantity: 1, price: 450.0),
          ],
          totalAmount: 690.0,
          shippingStatus: 'shipped',
          paymentStatus: 'paid',
          orderDate: DateTime.now().subtract(const Duration(hours: 2)),

        ),
      ];

      // Add to Firestore
      for (final order in orders) {
        await _firestore.collection('orders').doc(order.orderId).set(order.toMap());
        print('📦 Created: ${order.customerName} - ${order.shippingStatus.toUpperCase()}');
      }

      print('✅ Additional sample orders created successfully!');

    } catch (e) {
      print('❌ Error creating additional orders: $e');
    }
  }
}
