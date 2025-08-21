import 'package:flutter/material.dart';

class ListCountryCodeScreen extends StatelessWidget {
  const ListCountryCodeScreen({super.key});

  final List<Map<String, String>> countryCodes = const [
    {'code': '+91', 'status': 'Publish'},
    {'code': '+1', 'status': 'Unpublish'},
    {'code': '+44', 'status': 'Publish'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('List Country Code')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Controls row (Show entries dropdown + Search)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                DropdownButton<int>(
                  value: 10,
                  items: const [
                    DropdownMenuItem(value: 5, child: Text('Show 5 entries')),
                    DropdownMenuItem(value: 10, child: Text('Show 10 entries')),
                    DropdownMenuItem(value: 20, child: Text('Show 20 entries')),
                  ],
                  onChanged: (value) {
                    // Implement pagination logic if needed
                  },
                ),
                SizedBox(
                  width: 200,
                  child: TextField(
                    decoration: const InputDecoration(
                      labelText: 'Search',
                      prefixIcon: Icon(Icons.search),
                    ),
                    onChanged: (value) {
                      // Implement search logic if needed
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: SingleChildScrollView(
                child: DataTable(
                  columns: const [
                    DataColumn(label: Text('Sr No')),
                    DataColumn(label: Text('Country Code')),
                    DataColumn(label: Text('Status')),
                    DataColumn(label: Text('Action')),
                  ],
                  rows: List.generate(countryCodes.length, (index) {
                    final item = countryCodes[index];
                    return DataRow(cells: [
                      DataCell(Text('${index + 1}')),
                      DataCell(Text(item['code']!)),
                      DataCell(
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: item['status'] == 'Publish' ? Colors.green : Colors.grey,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            item['status']!,
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                      DataCell(
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.cyan),
                          onPressed: () {
                            // Navigate to edit page (not implemented here)
                          },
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
