import 'package:flutter/material.dart';

class ListProductAttributesScreen extends StatelessWidget {
  const ListProductAttributesScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Dummy data
    final List<Map<String, dynamic>> attributes = [
      {
        "productTitle": "Amul Cow Milk",
        "productType": "500 ml",
        "price": "30",
        "subscriptionPrice": "28",
        "discount": "5",
        "subscriptionRequired": true,
        "inStock": true,
      },
      {
        "productTitle": "Amul Cow Milk",
        "productType": "1 Liter",
        "price": "60",
        "subscriptionPrice": "55",
        "discount": "10",
        "subscriptionRequired": false,
        "inStock": false,
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("List Product Attributes"),
        actions: [
          ElevatedButton.icon(
            icon: const Icon(Icons.add),
            label: const Text("Add Product Attributes"),
            onPressed: () {
              Navigator.pushNamed(context, '/add-product-attributes');
            },
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columnSpacing: 24,
            headingRowColor: MaterialStateProperty.all(Colors.grey.shade300),
            columns: const [
              DataColumn(label: Text("#")),
              DataColumn(label: Text("Product Title")),
              DataColumn(label: Text("Product Type")),
              DataColumn(label: Text("Price")),
              DataColumn(label: Text("S Price")),
              DataColumn(label: Text("Discount")),
              DataColumn(label: Text("Subscription Required")),
              DataColumn(label: Text("Stock Status")),
              DataColumn(label: Text("Action")),
            ],
            rows: List.generate(attributes.length, (index) {
              final attr = attributes[index];
              return DataRow(cells: [
                DataCell(Text("${index + 1}")),
                DataCell(Text(attr["productTitle"])),
                DataCell(Text(attr["productType"])),
                DataCell(Text(attr["price"])),
                DataCell(Text(attr["subscriptionPrice"])),
                DataCell(Text(attr["discount"])),
                DataCell(Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: attr["subscriptionRequired"] ? Colors.green : Colors.red,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    attr["subscriptionRequired"] ? "Yes" : "No",
                    style: const TextStyle(color: Colors.white),
                  ),
                )),
                DataCell(Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: attr["inStock"] ? Colors.green : Colors.red,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    attr["inStock"] ? "In Stock" : "Out of Stock",
                    style: const TextStyle(color: Colors.white),
                  ),
                )),
                DataCell(Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.teal),
                      onPressed: () {
                        // Navigate to edit
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () {
                        // Handle delete
                      },
                    ),
                  ],
                )),
              ]);
            }),
          ),
        ),
      ),
    );
  }
}
