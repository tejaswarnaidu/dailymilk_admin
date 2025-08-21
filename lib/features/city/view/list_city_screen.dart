import 'package:flutter/material.dart';

class ListCityScreen extends StatelessWidget {
  const ListCityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dummyCities = [
      {'name': 'Surat', 'charge': 10.0, 'status': 'Published'},
      {'name': 'Agra', 'charge': 15.0, 'status': 'Published'},
      {'name': 'Chennai', 'charge': 8.0, 'status': 'Published'},
      {'name': 'Mumbai', 'charge': 12.0, 'status': 'Published'},
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('List City')),
      body: SingleChildScrollView(
        child: DataTable(
          columns: const [
            DataColumn(label: Text('Sr No')),
            DataColumn(label: Text('City Name')),
            DataColumn(label: Text('Charge')),
            DataColumn(label: Text('Status')),
            DataColumn(label: Text('Action')),
          ],
          rows: dummyCities.asMap().entries.map((entry) {
            final index = entry.key;
            final city = entry.value;
            return DataRow(cells: [
              DataCell(Text('${index + 1}')),
              DataCell(Text(city['name'].toString())),
              DataCell(Text(city['charge'].toString())),
              DataCell(Text(city['status'].toString())),
              DataCell(IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () {
                  // Navigate to edit
                },
              )),
            ]);
          }).toList(),
        ),
      ),
    );
  }
}
