import 'package:flutter/material.dart';

class PendingOrderScreen extends StatelessWidget {
  const PendingOrderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Home > Subscription Pending Order')),
      body: Column(
        children: [
          // Controls
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text("Show 10 entries"),
                SizedBox(width: 150, child: TextField(decoration: InputDecoration(labelText: "Search"))),
              ],
            ),
          ),

          // Data Table
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(columns: const [
                DataColumn(label: Text("#")),
                DataColumn(label: Text("Order Id")),
                DataColumn(label: Text("Delivery Boy Name")),
                DataColumn(label: Text("Current Status")),
                DataColumn(label: Text("Preview Data")),
                DataColumn(label: Text("Order Assign?")),
                DataColumn(label: Text("Action")),
              ], rows: [
                DataRow(cells: [
                  const DataCell(Text("1")),
                  const DataCell(Text("1029")),
                  const DataCell(Text("")),
                  const DataCell(Text("Pending")),
                  DataCell(
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
                      onPressed: () {},
                      child: const Text("Preview"),
                    ),
                  ),
                  DataCell(
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                      onPressed: () {},
                      child: const Text("Assign Delivery Boy"),
                    ),
                  ),
                  DataCell(Row(
                    children: [
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                        onPressed: () {},
                        child: const Text("Accept"),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                        onPressed: () {},
                        child: const Text("Reject"),
                      ),
                    ],
                  )),
                ]),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}
