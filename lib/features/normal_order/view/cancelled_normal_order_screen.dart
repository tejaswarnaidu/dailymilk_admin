import 'package:flutter/material.dart';

class CancelledNormalOrderScreen extends StatelessWidget {
  const CancelledNormalOrderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cancelledOrders = [
      {
        'orderId': '1700',
        'orderDate': '19-07-2025',
        'deliveryBoy': '',
        'status': 'Cancelled',
      },
      // Add more cancelled orders here
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Cancelled Order')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: const [
                Text('Home > Cancelled Order', style: TextStyle(fontSize: 16)),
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
                  rows: List.generate(cancelledOrders.length, (index) {
                    final order = cancelledOrders[index];
                    return DataRow(cells: [
                      DataCell(Text('${index + 1}')),
                      DataCell(Text(order['orderId']!)),
                      DataCell(Text(order['orderDate']!)),
                      DataCell(Text(order['deliveryBoy']!)),
                      DataCell(Text(order['status']!)),
                      DataCell(
                        ElevatedButton(
                          onPressed: () {
                            // Show detailed preview of cancelled order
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
          ],
        ),
      ),
    );
  }
}
