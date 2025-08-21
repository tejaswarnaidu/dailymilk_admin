import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../provider/order_provider.dart';
import '../model/normal_order_model.dart';
import 'debug_orders_screen.dart';

class PendingNormalOrderScreen extends ConsumerWidget {
  const PendingNormalOrderScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsyncValue = ref.watch(pendingOrderListProvider);
    final orderActions = ref.read(orderActionsProvider);

    // Add debug button
    print('🔄 Building PendingNormalOrderScreen...');

    return Scaffold(
      appBar: AppBar(title: const Text('Pending Order')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                const Text('Home > Pending Order', style: TextStyle(fontSize: 16)),
                const Spacer(),
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DebugOrdersScreen(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                  child: const Text('Debug Data'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ordersAsyncValue.when(
                data: (orders) {
                  print('✅ Orders data received: ${orders.length} orders');
                  for (var order in orders) {
                    print('📦 Order: ${order.id} - ${order.email} - ${order.status}');
                  }

                  if (orders.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.inbox_outlined, size: 64, color: Colors.grey),
                          const SizedBox(height: 16),
                          const Text(
                            'No orders found in Firestore',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Check the Debug Data to see raw Firestore content',
                            style: TextStyle(fontSize: 14, color: Colors.grey),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: () {
                              ref.invalidate(pendingOrderListProvider);
                            },
                            icon: const Icon(Icons.refresh),
                            label: const Text('Refresh'),
                          ),
                        ],
                      ),
                    );
                  }
                  
                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      columns: const [
                        DataColumn(label: Text('#')),
                        DataColumn(label: Text('Order Id')),
                        DataColumn(label: Text('Order Date')),
                        DataColumn(label: Text('Customer Email')),
                        DataColumn(label: Text('Delivery Address')),
                        DataColumn(label: Text('Delivery Boy Name')),
                        DataColumn(label: Text('Current Status')),
                        DataColumn(label: Text('Preview Data')),
                        DataColumn(label: Text('Order Assign?')),
                        DataColumn(label: Text('Action')),
                      ],
                      rows: List.generate(orders.length, (index) {
                        final order = orders[index];
                        return DataRow(
                          cells: [
                            DataCell(Text('${index + 1}')),
                            DataCell(Text(order.orderId.isNotEmpty ? order.orderId : order.id)),
                            DataCell(Text(
                              order.orderDate != null 
                                ? DateFormat('dd-MM-yyyy').format(order.orderDate!)
                                : 'N/A'
                            )),
                            DataCell(Text(order.email)),
                            DataCell(SizedBox(
                              width: 150,
                              child: Text(
                                order.deliveryAddress,
                                overflow: TextOverflow.ellipsis,
                              ),
                            )),
                            DataCell(Text(order.deliveryBoyName ?? '')),
                            DataCell(Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: order.status == 'Pending' ? Colors.orange : Colors.green,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                order.status,
                                style: const TextStyle(color: Colors.white),
                              ),
                            )),
                            DataCell(
                              ElevatedButton(
                                onPressed: () {
                                  _showOrderPreview(context, order);
                                },
                                child: const Text('Preview'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.teal,
                                ),
                              ),
                            ),
                            DataCell(
                              ElevatedButton(
                                onPressed: () {
                                  _showAssignDeliveryBoyDialog(context, order, orderActions);
                                },
                                child: const Text('Assign Delivery Boy'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blue,
                                ),
                              ),
                            ),
                            DataCell(Row(
                              children: [
                                ElevatedButton(
                                  onPressed: () async {
                                    await orderActions.acceptOrder(order.id);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Order accepted successfully')),
                                    );
                                  },
                                  child: const Text('Accept'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                ElevatedButton(
                                  onPressed: () async {
                                    await orderActions.rejectOrder(order.id);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Order rejected successfully')),
                                    );
                                  },
                                  child: const Text('Reject'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red,
                                  ),
                                ),
                              ],
                            )),
                          ],
                        );
                      }),
                    ),
                  );
                },
                loading: () {
                  print('⏳ Loading orders...');
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text('Loading orders from Firestore...'),
                      ],
                    ),
                  );
                },
                error: (error, stackTrace) {
                  print('❌ Error loading orders: $error');
                  print('📊 StackTrace: $stackTrace');
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error, color: Colors.red, size: 64),
                        const SizedBox(height: 16),
                        const Text(
                          'Failed to load orders',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 20),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.red[50],
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.red[200]!),
                          ),
                          child: Text(
                            'Error: $error',
                            style: const TextStyle(color: Colors.red),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ElevatedButton.icon(
                              onPressed: () {
                                ref.invalidate(pendingOrderListProvider);
                              },
                              icon: const Icon(Icons.refresh),
                              label: const Text('Retry'),
                            ),
                            const SizedBox(width: 16),
                            ElevatedButton.icon(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const DebugOrdersScreen(),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                              icon: const Icon(Icons.bug_report),
                              label: const Text('Debug'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showOrderPreview(BuildContext context, NormalOrder order) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Order Preview - ${order.id}'),
        content: SizedBox(
          width: 400,
          child:           Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Order ID: ${order.orderId.isNotEmpty ? order.orderId : order.id}'),
              const SizedBox(height: 8),
              Text('Customer: ${order.username.isNotEmpty ? order.username : order.email}'),
              const SizedBox(height: 8),
              Text('Email: ${order.email}'),
              const SizedBox(height: 8),
              Text('Phone: ${order.phone}'),
              const SizedBox(height: 8),
              Text('Delivery Address: ${order.deliveryAddress}'),
              const SizedBox(height: 8),
              Text('Total Amount: ₹${order.totalAmount.toStringAsFixed(2)}'),
              const SizedBox(height: 8),
              Text('Status: ${order.status}'),
              const SizedBox(height: 8),
              Text('Order Date: ${order.orderDate != null ? DateFormat('dd-MM-yyyy HH:mm').format(order.orderDate!) : 'N/A'}'),
              const SizedBox(height: 8),
              Text('Delivery Boy: ${order.deliveryBoyName ?? 'Not assigned'}'),
              if (order.notes.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text('Notes: ${order.notes}'),
              ],
              const SizedBox(height: 16),
              const Text('Items:', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              if (order.items.isNotEmpty)
                ...order.items.map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text('• ${item.name.isNotEmpty ? item.name : item.category} - ₹${item.price} x ${item.quantity}'),
                ))
              else
                const Text('No items found'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showAssignDeliveryBoyDialog(
    BuildContext context, 
    NormalOrder order, 
    OrderActions orderActions
  ) {
    final controller = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Assign Delivery Boy - Order ${order.id}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                labelText: 'Delivery Boy Name',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (controller.text.trim().isNotEmpty) {
                await orderActions.assignDeliveryBoy(
                  order.id, 
                  controller.text.trim()
                );
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Delivery boy assigned successfully'),
                  ),
                );
              }
            },
            child: const Text('Assign'),
          ),
        ],
      ),
    );
  }
}
