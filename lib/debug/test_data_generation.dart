import 'package:cloud_firestore/cloud_firestore.dart';
import 'create_real_sample_orders.dart';

class TestDataGeneration {
  static Future<void> testDataGeneration() async {
    print('🧪 Testing data generation...');
    
    try {
      // Generate sample data
      await RealSampleOrdersCreator.createRealisticOrders();
      await RealSampleOrdersCreator.createShippingData();
      
      // Verify data was created
      final firestore = FirebaseFirestore.instance;
      
      // Check completed orders
      final completedOrdersSnapshot = await firestore.collection('completed_orders').get();
      print('✅ Completed orders created: ${completedOrdersSnapshot.docs.length}');
      
      // Check shipping companies
      final shippingCompaniesSnapshot = await firestore.collection('shipping_companies').get();
      print('✅ Shipping companies created: ${shippingCompaniesSnapshot.docs.length}');
      
      // Show sample data
      if (completedOrdersSnapshot.docs.isNotEmpty) {
        final sampleDoc = completedOrdersSnapshot.docs.first;
        final data = sampleDoc.data();
        print('📋 Sample order data:');
        print('   Document ID: ${sampleDoc.id}');
        print('   Customer Name: ${data['customerName']}');
        print('   Total Amount: ${data['totalAmount']}');
        print('   Shipping Status: ${data['shippingStatus']}');
        print('   Has Shipping Details: ${data['shippingDetails'] != null}');
        
        if (data['shippingDetails'] != null) {
          final shipping = data['shippingDetails'];
          print('   Courier: ${shipping['courierName']}');
          print('   Tracking: ${shipping['trackingNumber']}');
        }
      }
      
      print('🎉 Data generation test completed successfully!');
      
    } catch (e) {
      print('❌ Error in data generation test: $e');
      rethrow;
    }
  }
  
  static Future<void> clearTestData() async {
    print('🧹 Clearing test data...');
    
    try {
      final firestore = FirebaseFirestore.instance;
      
      // Clear completed orders
      final completedOrdersSnapshot = await firestore.collection('completed_orders').get();
      for (final doc in completedOrdersSnapshot.docs) {
        await doc.reference.delete();
      }
      print('✅ Cleared ${completedOrdersSnapshot.docs.length} completed orders');
      
      // Clear shipping companies
      final shippingCompaniesSnapshot = await firestore.collection('shipping_companies').get();
      for (final doc in shippingCompaniesSnapshot.docs) {
        await doc.reference.delete();
      }
      print('✅ Cleared ${shippingCompaniesSnapshot.docs.length} shipping companies');
      
      print('🎉 Test data cleared successfully!');
      
    } catch (e) {
      print('❌ Error clearing test data: $e');
      rethrow;
    }
  }
}

