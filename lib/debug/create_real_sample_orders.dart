import 'package:cloud_firestore/cloud_firestore.dart';
import '../features/orders/model/order_model.dart';

class RealSampleOrdersCreator {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static Future<void> createRealisticOrders() async {
    print('🎯 Creating realistic sample orders with detailed information...');

    try {
      // Order 1 - Premium customer with detailed shipping
      final order1 = OrderModel(
        orderId: 'DM${DateTime.now().millisecondsSinceEpoch}',
        customerName: 'Rajesh Kumar',
        customerEmail: 'rajesh.kumar@example.com',
        customerAddress: 'House No. 45, Sector 12, Gurgaon, Haryana - 122001',
        phone: '+91-9876543210',
        paymentStatus: 'paid',
        orderItems: [
          OrderItem(itemName: 'Premium Fresh Milk 1L', quantity: 3, price: 75.0),
          OrderItem(itemName: 'Organic Paneer 250g', quantity: 2, price: 120.0),
          OrderItem(itemName: 'Fresh Butter 200g', quantity: 1, price: 180.0),
          OrderItem(itemName: 'Greek Yogurt 500g', quantity: 2, price: 145.0),
        ],
        totalAmount: 685.0,
        shippingStatus: 'completed',
        orderDate: DateTime.now().subtract(const Duration(days: 3)),
        shippingDetails: ShippingDetails(
          fullName: 'Rajesh Kumar',
          phoneNumber: '+91-9876543210',
          emailAddress: 'rajesh.kumar@example.com',
          streetAddress: 'House No. 45, Sector 12',
          landmark: 'Near DLF Cyber City',
          city: 'Gurgaon',
          state: 'Haryana',
          postalCode: '122001',
          country: 'India',
          trackingNumber: 'DTDC123456789',
          courierName: 'DTDC Express',
          estimatedDeliveryDate: DateTime.now().subtract(const Duration(days: 1)),
          deliveryPartner: 'DTDC Express',
        ),
      );

      // Order 2 - Regular customer
      final order2 = OrderModel(
        orderId: 'DM${DateTime.now().millisecondsSinceEpoch + 1}',
        customerName: 'Priya Sharma',
        customerEmail: 'priya.sharma@example.com',
        customerAddress: 'Flat 302, Green Valley Apartments, Noida, UP - 201301',
        phone: '+91-8765432109',
        paymentStatus: 'paid',
        orderItems: [
          OrderItem(itemName: 'Skimmed Milk 500ml', quantity: 4, price: 35.0),
          OrderItem(itemName: 'Paneer 250g', quantity: 1, price: 90.0),
          OrderItem(itemName: 'Curd 400g', quantity: 2, price: 60.0),
        ],
        totalAmount: 320.0,
        shippingStatus: 'completed',
        orderDate: DateTime.now().subtract(const Duration(days: 2)),
        shippingDetails: ShippingDetails(
          fullName: 'Priya Sharma',
          phoneNumber: '+91-8765432109',
          emailAddress: 'priya.sharma@example.com',
          streetAddress: 'Flat 302, Green Valley Apartments',
          landmark: 'Near Sector 62 Metro Station',
          city: 'Noida',
          state: 'Uttar Pradesh',
          postalCode: '201301',
          country: 'India',
          trackingNumber: 'BLUEDART987654321',
          courierName: 'Blue Dart Express',
          estimatedDeliveryDate: DateTime.now().subtract(const Duration(days: 1)),
          deliveryPartner: 'Blue Dart Express',
        ),
      );

      // Order 3 - Corporate customer
      final order3 = OrderModel(
        orderId: 'DM${DateTime.now().millisecondsSinceEpoch + 2}',
        customerName: 'Tech Solutions Pvt Ltd',
        customerEmail: 'orders@techsolutions.com',
        customerAddress: 'Office No. 15, Tech Park, Whitefield, Bangalore, KA - 560066',
        phone: '+91-7654321098',
        paymentStatus: 'paid',
        orderItems: [
          OrderItem(itemName: 'Premium Fresh Milk 1L', quantity: 10, price: 75.0),
          OrderItem(itemName: 'Organic Butter 200g', quantity: 5, price: 180.0),
          OrderItem(itemName: 'Greek Yogurt 500g', quantity: 8, price: 145.0),
          OrderItem(itemName: 'Cheese Slices 200g', quantity: 3, price: 120.0),
        ],
        totalAmount: 1895.0,
        shippingStatus: 'completed',
        orderDate: DateTime.now().subtract(const Duration(days: 4)),
        shippingDetails: ShippingDetails(
          fullName: 'Tech Solutions Pvt Ltd',
          phoneNumber: '+91-7654321098',
          emailAddress: 'orders@techsolutions.com',
          streetAddress: 'Office No. 15, Tech Park',
          landmark: 'Near ITPL',
          city: 'Bangalore',
          state: 'Karnataka',
          postalCode: '560066',
          country: 'India',
          trackingNumber: 'FEDEX456789123',
          courierName: 'FedEx Express',
          estimatedDeliveryDate: DateTime.now().subtract(const Duration(days: 2)),
          deliveryPartner: 'FedEx Express',
        ),
      );

      // Order 4 - Home delivery customer
      final order4 = OrderModel(
        orderId: 'DM${DateTime.now().millisecondsSinceEpoch + 3}',
        customerName: 'Amit Patel',
        customerEmail: 'amit.patel@example.com',
        customerAddress: 'Villa 12, Sunshine Colony, Thane, Maharashtra - 400601',
        phone: '+91-6543210987',
        paymentStatus: 'paid',
        orderItems: [
          OrderItem(itemName: 'Fresh Milk 1L', quantity: 2, price: 60.0),
          OrderItem(itemName: 'Paneer 250g', quantity: 1, price: 90.0),
          OrderItem(itemName: 'Curd 400g', quantity: 1, price: 60.0),
        ],
        totalAmount: 270.0,
        shippingStatus: 'completed',
        orderDate: DateTime.now().subtract(const Duration(days: 1)),
        shippingDetails: ShippingDetails(
          fullName: 'Amit Patel',
          phoneNumber: '+91-6543210987',
          emailAddress: 'amit.patel@example.com',
          streetAddress: 'Villa 12, Sunshine Colony',
          landmark: 'Near Thane Station',
          city: 'Thane',
          state: 'Maharashtra',
          postalCode: '400601',
          country: 'India',
          trackingNumber: 'DELHIVERY789123456',
          courierName: 'Delhivery',
          estimatedDeliveryDate: DateTime.now(),
          deliveryPartner: 'Delhivery',
        ),
      );

      // Order 5 - Premium residential customer
      final order5 = OrderModel(
        orderId: 'DM${DateTime.now().millisecondsSinceEpoch + 4}',
        customerName: 'Neha Singh',
        customerEmail: 'neha.singh@example.com',
        customerAddress: 'Apartment 8B, Royal Heights, Powai, Mumbai, MH - 400076',
        phone: '+91-5432109876',
        paymentStatus: 'paid',
        orderItems: [
          OrderItem(itemName: 'Premium Fresh Milk 1L', quantity: 2, price: 75.0),
          OrderItem(itemName: 'Organic Butter 200g', quantity: 1, price: 180.0),
          OrderItem(itemName: 'Greek Yogurt 500g', quantity: 2, price: 145.0),
          OrderItem(itemName: 'Cheese Slices 200g', quantity: 1, price: 120.0),
        ],
        totalAmount: 640.0,
        shippingStatus: 'completed',
        orderDate: DateTime.now().subtract(const Duration(days: 5)),
        shippingDetails: ShippingDetails(
          fullName: 'Neha Singh',
          phoneNumber: '+91-5432109876',
          emailAddress: 'neha.singh@example.com',
          streetAddress: 'Apartment 8B, Royal Heights',
          landmark: 'Near IIT Bombay',
          city: 'Mumbai',
          state: 'Maharashtra',
          postalCode: '400076',
          country: 'India',
          trackingNumber: 'AMAZON321654987',
          courierName: 'Amazon Logistics',
          estimatedDeliveryDate: DateTime.now().subtract(const Duration(days: 3)),
          deliveryPartner: 'Amazon Logistics',
        ),
      );

      // Order 6 - Bulk order customer
      final order6 = OrderModel(
        orderId: 'DM${DateTime.now().millisecondsSinceEpoch + 5}',
        customerName: 'Restaurant Delight',
        customerEmail: 'orders@restaurantdelight.com',
        customerAddress: 'Shop No. 25, Food Court, Connaught Place, Delhi - 110001',
        phone: '+91-4321098765',
        paymentStatus: 'paid',
        orderItems: [
          OrderItem(itemName: 'Fresh Milk 1L', quantity: 20, price: 60.0),
          OrderItem(itemName: 'Paneer 250g', quantity: 10, price: 90.0),
          OrderItem(itemName: 'Curd 400g', quantity: 15, price: 60.0),
          OrderItem(itemName: 'Butter 200g', quantity: 8, price: 180.0),
        ],
        totalAmount: 3300.0,
        shippingStatus: 'completed',
        orderDate: DateTime.now().subtract(const Duration(days: 6)),
        shippingDetails: ShippingDetails(
          fullName: 'Restaurant Delight',
          phoneNumber: '+91-4321098765',
          emailAddress: 'orders@restaurantdelight.com',
          streetAddress: 'Shop No. 25, Food Court',
          landmark: 'Connaught Place',
          city: 'Delhi',
          state: 'Delhi',
          postalCode: '110001',
          country: 'India',
          trackingNumber: 'DHL987654321',
          courierName: 'DHL Express',
          estimatedDeliveryDate: DateTime.now().subtract(const Duration(days: 4)),
          deliveryPartner: 'DHL Express',
        ),
      );

      // Order 7 - Regular home customer
      final order7 = OrderModel(
        orderId: 'DM${DateTime.now().millisecondsSinceEpoch + 6}',
        customerName: 'Ravi Verma',
        customerEmail: 'ravi.verma@example.com',
        customerAddress: 'House No. 78, Krishna Nagar, Indore, MP - 452001',
        phone: '+91-3210987654',
        paymentStatus: 'paid',
        orderItems: [
          OrderItem(itemName: 'Skimmed Milk 500ml', quantity: 3, price: 35.0),
          OrderItem(itemName: 'Paneer 250g', quantity: 1, price: 90.0),
        ],
        totalAmount: 195.0,
        shippingStatus: 'completed',
        orderDate: DateTime.now().subtract(const Duration(days: 7)),
        shippingDetails: ShippingDetails(
          fullName: 'Ravi Verma',
          phoneNumber: '+91-3210987654',
          emailAddress: 'ravi.verma@example.com',
          streetAddress: 'House No. 78, Krishna Nagar',
          landmark: 'Near Railway Station',
          city: 'Indore',
          state: 'Madhya Pradesh',
          postalCode: '452001',
          country: 'India',
          trackingNumber: 'ECOMEXPRESS654321987',
          courierName: 'Ecom Express',
          estimatedDeliveryDate: DateTime.now().subtract(const Duration(days: 5)),
          deliveryPartner: 'Ecom Express',
        ),
      );

      // Add all orders to Firestore
      final orders = [order1, order2, order3, order4, order5, order6, order7];
      
      for (final order in orders) {
        await _firestore
            .collection('completed_orders')
            .doc(order.orderId)
            .set(order.toMap());
        
        print('✅ Created order: ${order.orderId} - ${order.customerName}');
      }

      print('🎉 Successfully created ${orders.length} realistic completed orders with shipping details!');
      
    } catch (e) {
      print('❌ Error creating sample orders: $e');
    }
  }

  static Future<void> createShippingData() async {
    print('🚚 Creating additional shipping data...');
    
    try {
      // Create shipping companies collection
      final shippingCompanies = [
        {
          'name': 'DTDC Express',
          'code': 'DTDC',
          'website': 'https://www.dtdc.com',
          'phone': '+91-1800-111-111',
          'trackingUrl': 'https://www.dtdc.com/tracking',
        },
        {
          'name': 'Blue Dart Express',
          'code': 'BLUEDART',
          'website': 'https://www.bluedart.com',
          'phone': '+91-1800-102-3456',
          'trackingUrl': 'https://www.bluedart.com/tracking',
        },
        {
          'name': 'FedEx Express',
          'code': 'FEDEX',
          'website': 'https://www.fedex.com',
          'phone': '+91-1800-419-4339',
          'trackingUrl': 'https://www.fedex.com/tracking',
        },
        {
          'name': 'Delhivery',
          'code': 'DELHIVERY',
          'website': 'https://www.delhivery.com',
          'phone': '+91-1800-258-5858',
          'trackingUrl': 'https://www.delhivery.com/track',
        },
        {
          'name': 'Amazon Logistics',
          'code': 'AMAZON',
          'website': 'https://www.amazon.in',
          'phone': '+91-1800-300-9009',
          'trackingUrl': 'https://www.amazon.in/track',
        },
        {
          'name': 'DHL Express',
          'code': 'DHL',
          'website': 'https://www.dhl.com',
          'phone': '+91-1800-111-345',
          'trackingUrl': 'https://www.dhl.com/tracking',
        },
        {
          'name': 'Ecom Express',
          'code': 'ECOMEXPRESS',
          'website': 'https://www.ecomexpress.in',
          'phone': '+91-1800-102-0202',
          'trackingUrl': 'https://www.ecomexpress.in/tracking',
        },
      ];

      for (final company in shippingCompanies) {
        await _firestore
            .collection('shipping_companies')
            .doc(company['code'])
            .set(company);
      }

      print('✅ Created ${shippingCompanies.length} shipping companies');
      
    } catch (e) {
      print('❌ Error creating shipping data: $e');
    }
  }
}




