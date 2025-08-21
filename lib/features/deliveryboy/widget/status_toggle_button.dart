import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../provider/delivery_boy_provider.dart';

class StatusToggleButton extends ConsumerWidget {
  final String id;
  final bool isActive;

  const StatusToggleButton({super.key, required this.id, required this.isActive});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: isActive ? Colors.red : Colors.green,
      ),
      onPressed: () async {
        try {
          await ref.read(toggleDeliveryBoyAvailabilityProvider)(id, !isActive);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(isActive ? 'Made unavailable' : 'Made available'),
              backgroundColor: Colors.green,
            ),
          );
        } catch (e) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error updating status: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      child: Text(isActive ? 'Make Unavailable' : 'Make Available'),
    );
  }
}
