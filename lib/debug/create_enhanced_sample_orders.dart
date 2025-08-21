import 'package:cloud_firestore/cloud_firestore.dart';
import '../features/orders/model/order_model.dart';

class EnhancedSampleOrdersCreator {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static Future<void> createEnhancedSampleOrders() async {
    try {
      print('🚀 Creating enhanced sample orders with shipping details...');

      // Sample 1: Premium Customer with Full Shipping Details
      final order1 = OrderModel(
        orderId: 'ENH_${DateTime.now().millisecondsSinceEpoch}_001',
        customerName: 'Rahul Sharma',
        customerEmail: 'rahul.sharma@email.com',
        customerAddress: 'Old Address',
        phone: '+91-9876543210',
        orderItems: [
          OrderItem(itemName: 'Premium Buffalo Milk', quantity: 2, price: 80.0),
          OrderItem(itemName: 'Organic Curd', quantity: 1, price: 45.0),
          OrderItem(itemName: 'Fresh Butter', quantity: 1, price: 120.0),
        ],
        totalAmount: 325.0,
        shippingStatus: 'completed',
        paymentStatus: 'paid',
        paymentMethod: 'Razorpay',
        orderDate: DateTime.now().subtract(const Duration(days: 2)),
        shippingDetails: ShippingDetails(
          fullName: 'Rahul Sharma',
          phoneNumber: '+91-9876543210',
          emailAddress: 'rahul.sharma@email.com',
          streetAddress: 'Flat 302, Sunshine Apartments',
          landmark: 'Near Central Park',
          city: 'Mumbai',
          state: 'Maharashtra',
          postalCode: '400001',
          country: 'India',
          alternatePhone: '+91-8765432109',
          specialInstructions: 'Please call before delivery, leave at security desk if not home',
          trackingNumber: 'TRK${DateTime.now().millisecondsSinceEpoch}001',
          courierName: 'BlueDart Express',
          estimatedDeliveryDate: DateTime.now().add(const Duration(days: 1)),
          deliveryPartner: 'BlueDart',
        ),
        estimatedDeliveryDate: DateTime.now().add(const Duration(days: 1)),
        trackingNumber: 'TRK${DateTime.now().millisecondsSinceEpoch}001',
        courierName: 'BlueDart Express',
        specialInstructions: 'Please call before delivery, leave at security desk if not home',
      );

      // Sample 2: Corporate Order with Business Address
      final order2 = OrderModel(
        orderId: 'ENH_${DateTime.now().millisecondsSinceEpoch}_002',
        customerName: 'TechCorp Solutions',
        customerEmail: 'procurement@techcorp.com',
        customerAddress: 'Old Business Address',
        phone: '+91-9876543211',
        orderItems: [
          OrderItem(itemName: 'Bulk Cow Milk', quantity: 10, price: 60.0),
          OrderItem(itemName: 'Fresh Paneer', quantity: 5, price: 200.0),
          OrderItem(itemName: 'Organic Ghee', quantity: 3, price: 350.0),
        ],
        totalAmount: 1750.0,
        shippingStatus: 'completed',
        paymentStatus: 'paid',
        paymentMethod: 'Bank Transfer',
        orderDate: DateTime.now().subtract(const Duration(hours: 8)),
        shippingDetails: ShippingDetails(
          fullName: 'Mr. Amit Patel - Procurement Manager',
          phoneNumber: '+91-9876543211',
          emailAddress: 'procurement@techcorp.com',
          streetAddress: 'TechCorp Tower, 15th Floor',
          landmark: 'Opposite Central Station',
          city: 'Bangalore',
          state: 'Karnataka',
          postalCode: '560001',
          country: 'India',
          alternatePhone: '+91-8765432110',
          specialInstructions: 'Deliver to reception desk, ask for Mr. Amit Patel',
          trackingNumber: 'TRK${DateTime.now().millisecondsSinceEpoch}002',
          courierName: 'DTDC Express',
          estimatedDeliveryDate: DateTime.now().add(const Duration(hours: 4)),
          deliveryPartner: 'DTDC',
        ),
        estimatedDeliveryDate: DateTime.now().add(const Duration(hours: 4)),
        trackingNumber: 'TRK${DateTime.now().millisecondsSinceEpoch}002',
        courierName: 'DTDC Express',
        specialInstructions: 'Deliver to reception desk, ask for Mr. Amit Patel',
      );

      // Sample 3: Residential Order with Simple Address
      final order3 = OrderModel(
        orderId: 'ENH_${DateTime.now().millisecondsSinceEpoch}_003',
        customerName: 'Priya Singh',
        customerEmail: 'priya.singh@gmail.com',
        customerAddress: 'Old Home Address',
        phone: '+91-9876543212',
        orderItems: [
          OrderItem(itemName: 'Regular Cow Milk', quantity: 1, price: 50.0),
          OrderItem(itemName: 'Fresh Curd', quantity: 1, price: 40.0),
        ],
        totalAmount: 90.0,
        shippingStatus: 'completed',
        paymentStatus: 'paid',
        paymentMethod: 'COD',
        orderDate: DateTime.now().subtract(const Duration(hours: 2)),
        shippingDetails: ShippingDetails(
          fullName: 'Priya Singh',
          phoneNumber: '+91-9876543212',
          emailAddress: 'priya.singh@gmail.com',
          streetAddress: 'House No. 45, Green Valley Colony',
          landmark: 'Near City Hospital',
          city: 'Pune',
          state: 'Maharashtra',
          postalCode: '411001',
          country: 'India',
          alternatePhone: '+91-8765432111',
          specialInstructions: 'Ring doorbell twice, leave at doorstep if not home',
          trackingNumber: 'TRK${DateTime.now().millisecondsSinceEpoch}003',
          courierName: 'Internal Delivery',
          estimatedDeliveryDate: DateTime.now().add(const Duration(hours: 2)),
          deliveryPartner: 'Daily Milk Delivery Team',
        ),
        estimatedDeliveryDate: DateTime.now().add(const Duration(hours: 2)),
        trackingNumber: 'TRK${DateTime.now().millisecondsSinceEpoch}003',
        courierName: 'Internal Delivery',
        specialInstructions: 'Ring doorbell twice, leave at doorstep if not home',
      );

      // Sample 4: Order without Shipping Details (Legacy Format)
      final order4 = OrderModel(
        orderId: 'ENH_${DateTime.now().millisecondsSinceEpoch}_004',
        customerName: 'Rajesh Kumar',
        customerEmail: 'rajesh.kumar@yahoo.com',
        customerAddress: 'Flat 12, Sunshine Society, Near Bus Stand, Delhi - 110001',
        phone: '+91-9876543213',
        orderItems: [
          OrderItem(itemName: 'Premium Milk', quantity: 1, price: 70.0),
          OrderItem(itemName: 'Fresh Butter', quantity: 1, price: 120.0),
        ],
        totalAmount: 190.0,
        shippingStatus: 'completed',
        paymentStatus: 'paid',
        paymentMethod: 'COD',
        orderDate: DateTime.now().subtract(const Duration(hours: 1)),
        trackingNumber: 'TRK${DateTime.now().millisecondsSinceEpoch}004',
        courierName: 'Internal Delivery',
        specialInstructions: 'Call before delivery',
      );

      // Save to Firestore
      await _firestore.collection('completed_orders').doc(order1.orderId).set(order1.toMap());
      await _firestore.collection('completed_orders').doc(order2.orderId).set(order2.toMap());
      await _firestore.collection('completed_orders').doc(order3.orderId).set(order3.toMap());
      await _firestore.collection('completed_orders').doc(order4.orderId).set(order4.toMap());

      print('✅ Enhanced sample orders created successfully!');
      print('📦 Order 1: ${order1.customerName} - Rs.${order1.totalAmount} (${order1.shippingStatus}) ${order1.paymentStatus == 'paid' ? '📄' : '❌'}');
      print('   📍 ${order1.shippingDetails?.formattedAddress ?? order1.customerAddress}');
      print('   🚚 ${order1.courierName ?? 'No courier'}');
      
      print('📦 Order 2: ${order2.customerName} - Rs.${order2.totalAmount} (${order2.shippingStatus}) ${order2.paymentStatus == 'paid' ? '📄' : '❌'}');
      print('   📍 ${order2.shippingDetails?.formattedAddress ?? order2.customerAddress}');
      print('   🚚 ${order2.courierName ?? 'No courier'}');
      
      print('📦 Order 3: ${order3.customerName} - Rs.${order3.totalAmount} (${order3.shippingStatus}) ${order3.paymentStatus == 'paid' ? '📄' : '❌'}');
      print('   📍 ${order3.shippingDetails?.formattedAddress ?? order3.customerAddress}');
      print('   🚚 ${order3.courierName ?? 'No courier'}');
      
      print('📦 Order 4: ${order4.customerName} - Rs.${order4.totalAmount} (${order4.shippingStatus}) ${order4.paymentStatus == 'paid' ? '📄' : '❌'}');
      print('   📍 ${order4.customerAddress} (Legacy format)');
      print('   🚚 ${order4.courierName ?? 'No courier'}');

    } catch (e) {
      print('❌ Error creating enhanced sample orders: $e');
    }
  }
}


