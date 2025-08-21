import 'package:flutter/material.dart';
import 'package:dailymilk_admin/features/timeslot/view/add_timeslot_screen.dart';

class ListTimeslotScreen extends StatelessWidget {
  const ListTimeslotScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final timeslots = [
      {'min': '08:00 AM', 'max': '10:00 AM'},
      {'min': '10:00 AM', 'max': '12:00 PM'},
      {'min': '12:00 PM', 'max': '02:00 PM'},
      {'min': '04:00 PM', 'max': '06:00 PM'},
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('List Timeslot')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                const Text("Home > List Timeslot"),
                const Spacer(),
                ElevatedButton.icon(
                  onPressed: () {
                    // Navigate to AddTimeslotScreen
                  },
                  icon: const Icon(Icons.add),
                  label: const Text('Add Timeslot'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.lightBlue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: DataTable(
                columns: const [
                  DataColumn(label: Text('Sr No.')),
                  DataColumn(label: Text('Timeslot Min Time')),
                  DataColumn(label: Text('Timeslot Max Time')),
                  DataColumn(label: Text('Action')),
                ],
                rows: List.generate(timeslots.length, (index) {
                  final slot = timeslots[index];
                  return DataRow(cells: [
                    DataCell(Text('${index + 1}')),
                    DataCell(Text(slot['min']!)),
                    DataCell(Text(slot['max']!)),
                    DataCell(Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.teal),
                          onPressed: () {
                            // Handle Edit
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () {
                            // Handle Delete
                          },
                        ),
                      ],
                    )),
                  ]);
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
