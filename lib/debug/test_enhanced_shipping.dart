import 'package:flutter/material.dart';
import 'create_enhanced_sample_orders.dart';

class TestEnhancedShipping extends StatelessWidget {
  const TestEnhancedShipping({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Test Enhanced Shipping'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Enhanced Shipping Details Test',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            const Text(
              'This will create sample orders with comprehensive shipping details including:\n\n'
              '• Full shipping addresses with landmarks\n'
              '• Tracking numbers and courier information\n'
              '• Special delivery instructions\n'
              '• Estimated delivery dates\n'
              '• Payment methods and status\n\n'
              'Click the button below to create test orders:',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 30),
            ElevatedButton.icon(
              onPressed: () async {
                try {
                  await EnhancedSampleOrdersCreator.createEnhancedSampleOrders();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('✅ Enhanced sample orders created successfully!'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('❌ Error: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              },
              icon: const Icon(Icons.add_shopping_cart),
              label: const Text('Create Enhanced Sample Orders'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                textStyle: const TextStyle(fontSize: 16),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'After creating the orders, go to "All Orders" → "COMPLETED" to see them with enhanced shipping details!',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}


