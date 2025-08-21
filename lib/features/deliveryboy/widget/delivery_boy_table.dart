import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../provider/delivery_boy_provider.dart';
import 'status_toggle_button.dart';

class DeliveryBoyTable extends ConsumerWidget {
  const DeliveryBoyTable({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final deliveryBoysAsync = ref.watch(deliveryBoyListProvider);
    
    return deliveryBoysAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(child: Text('Error: $error')),
      data: (deliveryBoys) {
        if (deliveryBoys.isEmpty) {
          return const Center(
            child: Text('No delivery boys found'),
          );
        }
        
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: const [
              DataColumn(label: Text('#')),
              DataColumn(label: Text('Name')),
              DataColumn(label: Text('Mobile')),
              DataColumn(label: Text('Email')),
              DataColumn(label: Text('City')),
              DataColumn(label: Text('Address')),
              DataColumn(label: Text('Commission')),
              DataColumn(label: Text('Status')),
              DataColumn(label: Text('Availability')),
              DataColumn(label: Text('Total Deliveries')),
              DataColumn(label: Text('Rating')),
              DataColumn(label: Text('Action')),
            ],
            rows: List.generate(deliveryBoys.length, (index) {
              final boy = deliveryBoys[index];
              return DataRow(cells: [
                DataCell(Text('${index + 1}')),
                DataCell(Text(boy.name)),
                DataCell(Text(boy.mobile)),
                DataCell(Text(boy.email)),
                DataCell(Text(boy.city ?? 'Not specified')),
                DataCell(
                  SizedBox(
                    width: 150,
                    child: Text(
                      boy.address,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 2,
                    ),
                  ),
                ),
                DataCell(Text('${boy.commission.toStringAsFixed(2)}%')),
                DataCell(
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: boy.status == 'active' ? Colors.green : Colors.orange,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      boy.status.toUpperCase(),
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ),
                ),
                DataCell(
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: boy.isAvailable ? Colors.blue : Colors.red,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      boy.isAvailable ? 'Available' : 'Unavailable',
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ),
                ),
                DataCell(Text('${boy.stats.totalDeliveries}')),
                DataCell(
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 16),
                      const SizedBox(width: 4),
                      Text(boy.stats.rating.toStringAsFixed(1)),
                    ],
                  ),
                ),
                DataCell(StatusToggleButton(id: boy.id, isActive: boy.isAvailable)),
              ]);
            }),
          ),
        );
      },
    );
  }
}
