import 'package:flutter/material.dart';
import '../model/user_model.dart';
import 'user_action_buttons.dart';
import 'status_toggle_button.dart';

class UserTable extends StatelessWidget {
  final List<UserModel> users;

  const UserTable({super.key, required this.users});

  @override
  Widget build(BuildContext context) {
    return DataTable(
      columnSpacing: 12.0,
      columns: const [
        DataColumn(label: Text("#")),
        DataColumn(label: Text("Username")),   // Changed from Full Name
        DataColumn(label: Text("Mobile")),
        DataColumn(label: Text("UID")),        // Added UID for clarity
        // If you add isActive, you can keep Status column; else remove
        DataColumn(label: Text("Actions")),
      ],
      rows: users.asMap().entries.map((entry) {
        final index = entry.key;
        final user = entry.value;
        return DataRow(cells: [
          DataCell(Text('${index + 1}')),
          DataCell(Text(user.username)),        // use username here
          DataCell(Text(user.mobile)),
          DataCell(Text(user.uid)),             // show uid if useful
          // Remove this cell if you don't have isActive or status toggle
          // DataCell(StatusToggleButton(user: user)),
          DataCell(UserActionButtons(user: user)),
        ]);
      }).toList(),
    );
  }
}
