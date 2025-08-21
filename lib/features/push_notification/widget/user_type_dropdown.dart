// lib/features/push_notification/widget/user_type_dropdown.dart

import 'package:flutter/material.dart';

class UserTypeDropdown extends StatelessWidget {
  final String selectedUserType;
  final void Function(String?) onChanged;

  const UserTypeDropdown({
    Key? key,
    required this.selectedUserType,
    required this.onChanged,
  }) : super(key: key);

  final List<String> userTypes = const [
    'All Users',
    'Active Subscribers',
    'Inactive Users',
    'Location: City A',
    'Location: City B',
  ];

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      decoration: const InputDecoration(
        labelText: 'Send To User Type',
      ),
      value: selectedUserType,
      onChanged: onChanged,
      items: userTypes.map((type) {
        return DropdownMenuItem<String>(
          value: type,
          child: Text(type),
        );
      }).toList(),
    );
  }
}
