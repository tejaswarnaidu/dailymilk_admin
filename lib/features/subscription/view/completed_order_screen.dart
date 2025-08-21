import 'package:flutter/material.dart';

class CompletedOrderScreen extends StatelessWidget {
  const CompletedOrderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Home > Complete Order')),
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
                DataColumn(label: Text("Order Date")),
                DataColumn(label: Text("Delivery Boy Name")),
                DataColumn(label: Text("Current Status")),
                DataColumn(label: Text("Preview Data")),
              ], rows: [
                DataRow(cells: [
                  const DataCell(Text("1")),
                  const DataCell(Text("1029")),
                  const DataCell(Text("19-05-2021")),
                  const DataCell(Text("Jhon Doe")),
                  const DataCell(Text("Completed")),
                  DataCell(
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
                      onPressed: () {},
                      child: const Text("Preview"),
                    ),
                  ),
                ]),
              ]),
            ),
          ),

          // Footer
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Showing 1 to 1 of 1 entries"),
                Text("Page 1"),
              ],
            ),
          )
        ],
      ),
    );
  }
}
