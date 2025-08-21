import 'package:flutter/material.dart';

class ProfileButton extends StatelessWidget {
  final bool isSelected;
  final VoidCallback onTap;

  const ProfileButton({
    Key? key,
    this.isSelected = false,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? Colors.blue.shade700 : Colors.white;
    final bgColor = isSelected ? Colors.blue.shade100 : Colors.transparent;

    return Material(
      color: bgColor,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          child: Row(
            children: [
              Icon(Icons.person, color: color),
              const SizedBox(width: 12),
              Text(
                'My Profile',
                style: TextStyle(
                  color: color,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
