import 'package:flutter/material.dart';

class PaymentListScreen extends StatelessWidget {
  const PaymentListScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final paymentMethods = [
      {
        'name': 'Razorpay',
        'subtitle': 'Card, UPI, Net banking, Wallet(PhonePe, Amazon Pay)',
        'image': 'assets/images/razorpay.png',
        'status': true,
        'wallet': true,
      },
      {
        'name': 'Cash On Delivery',
        'subtitle': 'Pay at delivery',
        'image': 'assets/images/cod.png',
        'status': true,
        'wallet': false,
      },
      {
        'name': 'Paypal',
        'subtitle': 'International cards and PayPal balance',
        'image': 'assets/images/paypal.png',
        'status': false,
        'wallet': false,
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('List Payment List'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Home > List Payment List',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: const [
                    DataColumn(label: Text('Sr No.')),
                    DataColumn(label: Text('Payment Gateway Name')),
                    DataColumn(label: Text('Subtitle')),
                    DataColumn(label: Text('Image')),
                    DataColumn(label: Text('Status')),
                    DataColumn(label: Text('Show on Wallet?')),
                    DataColumn(label: Text('Action')),
                  ],
                  rows: List<DataRow>.generate(
                    paymentMethods.length,
                        (index) {
                      final method = paymentMethods[index];
                      return DataRow(
                        cells: [
                          DataCell(Text((index + 1).toString())),
                          DataCell(Text(method['name'] as String)),
                          DataCell(Text(method['subtitle'] as String)),
                          DataCell(Image.asset(
                            method['image'] as String,
                            width: 40,
                            height: 40,
                          )),
                          DataCell(
                            Chip(
                              label: Text((method['status'] as bool) ? 'Publish' : 'Unpublish'),
                              backgroundColor: (method['status'] as bool)
                                  ? Colors.green[100]
                                  : Colors.red[100],
                              labelStyle: TextStyle(
                                color: (method['status'] as bool) ? Colors.green : Colors.red,
                              ),
                            ),
                          ),
                          DataCell(
                            Chip(
                              label: Text((method['wallet'] as bool) ? 'Yes' : 'No'),
                              backgroundColor: (method['wallet'] as bool)
                                  ? Colors.green[100]
                                  : Colors.red[100],
                              labelStyle: TextStyle(
                                color: (method['wallet'] as bool) ? Colors.green : Colors.red,
                              ),
                            ),
                          ),
                          DataCell(
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.cyan),
                              onPressed: () {
                                // TODO: Navigate to edit screen or show dialog
                              },
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
