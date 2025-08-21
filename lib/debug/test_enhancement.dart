import 'package:cloud_firestore/cloud_firestore.dart';
import 'enhance_real_data.dart';

class TestEnhancement {
  static Future<void> testEnhancement() async {
    print('🧪 Testing data enhancement functionality...');
    
    try {
      // Test the enhancement function
      await EnhanceRealData.enhanceAllData();
      
      // Verify the data was enhanced
      final firestore = FirebaseFirestore.instance;
      
      // Check completed orders
      final completedOrdersSnapshot = await firestore.collection('completed_orders').get();
      print('✅ Found ${completedOrdersSnapshot.docs.length} completed orders');
      
      // Check shipping companies
      final shippingCompaniesSnapshot = await firestore.collection('shipping_companies').get();
      print('✅ Found ${shippingCompaniesSnapshot.docs.length} shipping companies');
      
      // Show sample enhanced data
      if (completedOrdersSnapshot.docs.isNotEmpty) {
        final sampleDoc = completedOrdersSnapshot.docs.first;
        final data = sampleDoc.data();
        print('📋 Sample enhanced order data:');
        print('   Document ID: ${sampleDoc.id}');
        print('   Order ID: ${data['orderId']}');
        print('   Customer Name: ${data['customerName']}');
        print('   Total Amount: ${data['totalAmount']}');
        print('   Shipping Status: ${data['shippingStatus']}');
        print('   Payment Status: ${data['paymentStatus']}');
        print('   Has Shipping Details: ${data['shippingDetails'] != null}');
        print('   Has Order Items: ${data['orderItems'] != null}');
        
        if (data['shippingDetails'] != null) {
          final shipping = data['shippingDetails'];
          print('   Courier: ${shipping['courierName']}');
          print('   Tracking: ${shipping['trackingNumber']}');
          print('   Address: ${shipping['streetAddress']}');
        }
        
        if (data['orderItems'] != null) {
          final items = data['orderItems'] as List;
          print('   Order Items: ${items.length} items');
          for (int i = 0; i < items.length && i < 3; i++) {
            final item = items[i];
            print('     - ${item['itemName']} (${item['quantity']}x) - ₹${item['price']}');
          }
        }
      }
      
      print('🎉 Data enhancement test completed successfully!');
      
    } catch (e) {
      print('❌ Error in enhancement test: $e');
      rethrow;
    }
  }
}

