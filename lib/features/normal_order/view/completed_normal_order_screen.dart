import 'package:flutter/material.dart';

class CompletedNormalOrderScreen extends StatelessWidget {
  const CompletedNormalOrderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final completedOrders = [
      {
        'orderId': '1701',
        'orderDate': '20-07-2025',
        'deliveryBoy': 'John Doe',
        'status': 'Completed',
      },
      // Add more completed orders here
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Completed Order')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: const [
                Text('Home > Completed Order', style: TextStyle(fontSize: 16)),
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: const [
                    DataColumn(label: Text('#')),
                    DataColumn(label: Text('Order Id')),
                    DataColumn(label: Text('Order Date')),
                    DataColumn(label: Text('Delivery Boy Name')),
                    DataColumn(label: Text('Current Status')),
                    DataColumn(label: Text('Preview Data')),
                  ],
                  rows: List.generate(completedOrders.length, (index) {
                    final order = completedOrders[index];
                    return DataRow(cells: [
                      DataCell(Text('${index + 1}')),
                      DataCell(Text(order['orderId']!)),
                      DataCell(Text(order['orderDate']!)),
                      DataCell(Text(order['deliveryBoy']!)),
                      DataCell(Text(order['status']!)),
                      DataCell(
                        ElevatedButton(
                          onPressed: () {
                            // Show detailed preview of completed order
                          },
                          child: const Text('Preview'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.teal,
                          ),
                        ),
                      ),
                    ]);
                  }),
                ),
              ),
            ),
            const SizedBox(height: 10),
            // Footer with entry info and pagination (dummy text for now)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text('Showing 1 to 1 of 1 entries'),
                // You can replace this with real pagination widget if needed
                Text('Page 1'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
