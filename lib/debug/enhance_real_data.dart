import 'package:cloud_firestore/cloud_firestore.dart';
import '../features/orders/model/order_model.dart';

class EnhanceRealData {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static Future<void> enhanceExistingOrders() async {
    print('🚀 Enhancing existing real Firestore data with shipping details...');

    try {
      // Get all existing completed orders
      final completedOrdersSnapshot = await _firestore.collection('completed_orders').get();
      print('📋 Found ${completedOrdersSnapshot.docs.length} existing completed orders');

      for (final doc in completedOrdersSnapshot.docs) {
        final data = doc.data();
        final orderId = data['orderId'] ?? doc.id;
        
        print('🔄 Enhancing order: $orderId');

        // Create enhanced shipping details
        final shippingDetails = _createShippingDetailsForOrder(orderId, data);
        
        // Create order items based on the order
        final orderItems = _createOrderItemsForOrder(orderId);
        
        // Calculate total amount
        final totalAmount = orderItems.fold(0.0, (sum, item) => sum + item.totalPrice);

        // Update the document with enhanced data
        await doc.reference.update({
          'shippingDetails': shippingDetails.toMap(),
          'orderItems': orderItems.map((item) => item.toMap()).toList(),
          'totalAmount': totalAmount,
          'shippingStatus': 'completed',
          'paymentStatus': 'paid',
          'paymentMethod': 'COD',
          'customerName': data['customerName'] ?? 'Customer ${doc.id.substring(0, 8)}',
          'customerEmail': data['customerEmail'] ?? 'customer@dailymilk.com',
          'customerAddress': data['customerAddress'] ?? _generateAddressForOrder(orderId),
          'phone': data['phone'] ?? '+91-9876543210',
          'trackingNumber': shippingDetails.trackingNumber,
          'courierName': shippingDetails.courierName,
          'estimatedDeliveryDate': Timestamp.fromDate(shippingDetails.estimatedDeliveryDate!),
        });

        print('✅ Enhanced order: $orderId with shipping details');
      }

      print('🎉 Successfully enhanced ${completedOrdersSnapshot.docs.length} orders with shipping details!');
      
    } catch (e) {
      print('❌ Error enhancing existing orders: $e');
      rethrow;
    }
  }

  static ShippingDetails _createShippingDetailsForOrder(String orderId, Map<String, dynamic> data) {
    // Create realistic shipping details based on order ID
    final couriers = [
      'DTDC Express',
      'Blue Dart Express', 
      'FedEx Express',
      'Delhivery',
      'Amazon Logistics',
      'DHL Express',
      'Ecom Express'
    ];
    
    final courier = couriers[orderId.hashCode % couriers.length];
    final trackingNumber = _generateTrackingNumber(courier, orderId);
    final customerName = data['customerName'] ?? 'Customer ${orderId.substring(0, 8)}';
    
    return ShippingDetails(
      fullName: customerName,
      phoneNumber: data['phone'] ?? '+91-9876543210',
      emailAddress: data['customerEmail'] ?? 'customer@dailymilk.com',
      streetAddress: data['customerAddress'] ?? _generateAddressForOrder(orderId),
      landmark: _generateLandmarkForOrder(orderId),
      city: _generateCityForOrder(orderId),
      state: _generateStateForOrder(orderId),
      postalCode: _generatePostalCodeForOrder(orderId),
      country: 'India',
      trackingNumber: trackingNumber,
      courierName: courier,
      estimatedDeliveryDate: DateTime.now().subtract(const Duration(days: 2)),
      deliveryPartner: courier,
    );
  }

  static List<OrderItem> _createOrderItemsForOrder(String orderId) {
    // Create realistic order items based on order ID
    final products = [
      {'name': 'Fresh Milk 1L', 'price': 60.0},
      {'name': 'Premium Fresh Milk 1L', 'price': 75.0},
      {'name': 'Skimmed Milk 500ml', 'price': 35.0},
      {'name': 'Paneer 250g', 'price': 90.0},
      {'name': 'Organic Butter 200g', 'price': 180.0},
      {'name': 'Greek Yogurt 500g', 'price': 145.0},
      {'name': 'Curd 400g', 'price': 60.0},
      {'name': 'Cheese Slices 200g', 'price': 120.0},
    ];
    
    final numItems = 1 + (orderId.hashCode % 4); // 1-4 items
    final selectedProducts = <OrderItem>[];
    
    for (int i = 0; i < numItems; i++) {
      final product = products[(orderId.hashCode + i) % products.length];
      final quantity = 1 + (orderId.hashCode % 3); // 1-3 quantity
      
      selectedProducts.add(OrderItem(
        itemName: product['name'] as String,
        quantity: quantity,
        price: product['price'] as double,
      ));
    }
    
    return selectedProducts;
  }

  static String _generateTrackingNumber(String courier, String orderId) {
    final prefixes = {
      'DTDC Express': 'DTDC',
      'Blue Dart Express': 'BLUEDART',
      'FedEx Express': 'FEDEX',
      'Delhivery': 'DELHIVERY',
      'Amazon Logistics': 'AMAZON',
      'DHL Express': 'DHL',
      'Ecom Express': 'ECOMEXPRESS'
    };
    
    final prefix = prefixes[courier] ?? 'TRACK';
    final suffix = orderId.substring(0, 9).toUpperCase();
    return '$prefix$suffix';
  }

  static String _generateAddressForOrder(String orderId) {
    final addresses = [
      'House No. 45, Sector 12',
      'Flat 302, Green Valley Apartments',
      'Office No. 15, Tech Park',
      'Villa 12, Sunshine Colony',
      'Apartment 8B, Royal Heights',
      'Shop No. 25, Food Court',
      'House No. 78, Krishna Nagar',
    ];
    
    return addresses[orderId.hashCode % addresses.length];
  }

  static String _generateLandmarkForOrder(String orderId) {
    final landmarks = [
      'Near DLF Cyber City',
      'Near Sector 62 Metro Station',
      'Near ITPL',
      'Near Thane Station',
      'Near IIT Bombay',
      'Connaught Place',
      'Near Railway Station',
    ];
    
    return landmarks[orderId.hashCode % landmarks.length];
  }

  static String _generateCityForOrder(String orderId) {
    final cities = [
      'Gurgaon',
      'Noida',
      'Bangalore',
      'Thane',
      'Mumbai',
      'Delhi',
      'Indore',
    ];
    
    return cities[orderId.hashCode % cities.length];
  }

  static String _generateStateForOrder(String orderId) {
    final states = [
      'Haryana',
      'Uttar Pradesh',
      'Karnataka',
      'Maharashtra',
      'Maharashtra',
      'Delhi',
      'Madhya Pradesh',
    ];
    
    return states[orderId.hashCode % states.length];
  }

  static String _generatePostalCodeForOrder(String orderId) {
    final postalCodes = [
      '122001',
      '201301',
      '560066',
      '400601',
      '400076',
      '110001',
      '452001',
    ];
    
    return postalCodes[orderId.hashCode % postalCodes.length];
  }

  static Future<void> createShippingCompanies() async {
    print('🚚 Creating shipping companies data...');
    
    try {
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
      print('❌ Error creating shipping companies: $e');
      rethrow;
    }
  }

  static Future<void> enhanceAllData() async {
    print('🎯 Starting comprehensive data enhancement...');
    
    try {
      // First create shipping companies
      await createShippingCompanies();
      
      // Then enhance existing orders
      await enhanceExistingOrders();
      
      print('🎉 All data enhancement completed successfully!');
      
    } catch (e) {
      print('❌ Error in data enhancement: $e');
      rethrow;
    }
  }
}

