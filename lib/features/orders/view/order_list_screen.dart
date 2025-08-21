import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../model/order_model.dart';
import '../provider/order_provider.dart';
import 'order_details_screen.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'dart:io';

class OrderListScreen extends ConsumerStatefulWidget {
  const OrderListScreen({super.key});

  @override
  ConsumerState<OrderListScreen> createState() => _OrderListScreenState();
}

class _OrderListScreenState extends ConsumerState<OrderListScreen> {
  String _searchQuery = '';
  String _selectedStatus = 'all';
  final TextEditingController _searchController = TextEditingController();

  final List<String> _statusOptions = [
    'all',
    'pending',
    'processing',
    'shipped',
    'delivered',
    'completed',
    'cancelled',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Orders'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              // Navigate to add order screen (to be implemented)
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Add Order feature coming soon!')),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Search and Filter Section
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey[50],
            child: Column(
              children: [
                // Search Bar
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search by customer name, phone, or order ID...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {
                                _searchQuery = '';
                              });
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                ),
                const SizedBox(height: 12),
                
                // Status Filter
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _statusOptions.map((status) {
                      final isSelected = _selectedStatus == status;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(
                            status == 'all' ? 'All Orders' : status.toUpperCase(),
                            style: TextStyle(
                              color: isSelected ? Colors.white : Colors.grey[700],
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            ),
                          ),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() {
                              _selectedStatus = status;
                            });
                          },
                          backgroundColor: Colors.white,
                          selectedColor: Colors.blue,
                          checkmarkColor: Colors.white,
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),

          // Orders List
          Expanded(
            child: _buildOrdersList(),
          ),
        ],
      ),
    );
  }

  Widget _buildOrdersList() {
    // Determine which provider to use based on search and filter
    AsyncValue<List<OrderModel>> ordersAsync;

    if (_searchQuery.isNotEmpty) {
      ordersAsync = ref.watch(searchOrdersStreamProvider(_searchQuery));
    } else if (_selectedStatus != 'all') {
      ordersAsync = ref.watch(ordersByStatusStreamProvider(_selectedStatus));
    } else {
      ordersAsync = ref.watch(ordersStreamProvider);
    }

    return ordersAsync.when(
      data: (orders) {
        print('🎯 UI received ${orders.length} orders, selectedStatus: $_selectedStatus, searchQuery: "$_searchQuery"');
        
        // Additional filtering if we have both search and status filter
        List<OrderModel> filteredOrders = orders;
        if (_searchQuery.isNotEmpty && _selectedStatus != 'all') {
          filteredOrders = orders
              .where((order) => order.shippingStatus == _selectedStatus)
              .toList();
        }

        print('🎯 After filtering: ${filteredOrders.length} orders');
        for (final order in filteredOrders.take(3)) {
          print('📝 Order: ${order.orderId} - ${order.customerName} - Status: ${order.shippingStatus}');
        }

        if (filteredOrders.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.shopping_cart_outlined,
                  size: 64,
                  color: Colors.grey[400],
                ),
                const SizedBox(height: 16),
                Text(
                  _searchQuery.isNotEmpty || _selectedStatus != 'all'
                      ? 'No orders found matching your criteria'
                      : 'No orders yet',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                  ),
                ),
                if (_searchQuery.isNotEmpty || _selectedStatus != 'all') ...[
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () {
                      _searchController.clear();
                      setState(() {
                        _searchQuery = '';
                        _selectedStatus = 'all';
                      });
                    },
                    child: const Text('Clear filters'),
                  ),
                ],
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(ordersStreamProvider);
            ref.invalidate(searchOrdersStreamProvider);
            ref.invalidate(ordersByStatusStreamProvider);
          },
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: filteredOrders.length,
            itemBuilder: (context, index) {
              final order = filteredOrders[index];
              return _buildOrderCard(order);
            },
          ),
        );
      },
      loading: () => const Center(
        child: CircularProgressIndicator(),
      ),
      error: (error, stackTrace) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red[400],
            ),
            const SizedBox(height: 16),
            Text(
              'Error loading orders',
              style: TextStyle(
                fontSize: 16,
                color: Colors.red[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error.toString(),
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                ref.invalidate(ordersStreamProvider);
                ref.invalidate(searchOrdersStreamProvider);
                ref.invalidate(ordersByStatusStreamProvider);
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderCard(OrderModel order) {
    final isCompleted = order.shippingStatus.toLowerCase().contains('completed') ||
        order.shippingStatus.toLowerCase().contains('delivered');

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: InkWell(
        onTap: () {
          if (isCompleted) {
            _showCompletedOrderActions(order);
          } else {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => OrderDetailsScreen(orderId: order.orderId),
              ),
            );
          }
        },
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          order.customerName,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Order #${order.orderId.substring(0, 8).toUpperCase()}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _getStatusColor(order.shippingStatus),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      order.shippingStatus.toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Order Details
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.phone, size: 16, color: Colors.grey[600]),
                            const SizedBox(width: 4),
                            Text(
                              order.phone,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                                                 Row(
                           children: [
                             Icon(Icons.location_on, size: 16, color: Colors.grey[600]),
                             const SizedBox(width: 4),
                             Expanded(
                               child: Text(
                                 order.deliveryAddress,
                                 style: TextStyle(
                                   fontSize: 12,
                                   color: Colors.grey[600],
                                 ),
                                 maxLines: 1,
                                 overflow: TextOverflow.ellipsis,
                               ),
                             ),
                           ],
                         ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        order.formattedTotalAmount,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        order.formattedOrderDate,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Order Items Summary
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  children: [
                    Icon(Icons.shopping_bag, size: 16, color: Colors.grey[600]),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${order.orderItems.length} item${order.orderItems.length != 1 ? 's' : ''}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[700],
                        ),
                      ),
                    ),
                                         // Invoice indicator for completed orders
                     if (order.shippingStatus.toLowerCase().contains('completed') || 
                         order.shippingStatus.toLowerCase().contains('delivered')) ...[
                       Icon(Icons.receipt, size: 16, color: Colors.blue[600]),
                       const SizedBox(width: 4),
                       Text(
                         'Invoice',
                         style: TextStyle(
                           fontSize: 12,
                           color: Colors.blue[600],
                         ),
                       ),
                     ],
                  ],
                ),
              ),

              // Action buttons for completed orders
              if (isCompleted) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _generateInvoice(order),
                        icon: const Icon(Icons.receipt, size: 16),
                        label: const Text('Invoice'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          textStyle: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _generateShippingLabel(order),
                        icon: const Icon(Icons.local_shipping, size: 16),
                        label: const Text('Shipping'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          textStyle: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: () => _showOrderDetails(order),
                      icon: const Icon(Icons.visibility, size: 18),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.grey[100],
                        padding: const EdgeInsets.all(8),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'processing':
        return Colors.blue;
      case 'shipped':
        return Colors.purple;
      case 'delivered':
      case 'completed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  void _showCompletedOrderActions(OrderModel order) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Order Actions - ${order.orderId}',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            
            ListTile(
              leading: const Icon(Icons.receipt, color: Colors.blue),
              title: const Text('Download Invoice'),
              subtitle: const Text('Generate and download PDF invoice'),
              onTap: () {
                Navigator.pop(context);
                _generateInvoice(order);
              },
            ),
            
            ListTile(
              leading: const Icon(Icons.local_shipping, color: Colors.orange),
              title: const Text('Generate Shipping Label'),
              subtitle: const Text('Create shipping label for delivery'),
              onTap: () {
                Navigator.pop(context);
                _generateShippingLabel(order);
              },
            ),
            
            ListTile(
              leading: const Icon(Icons.visibility, color: Colors.grey),
              title: const Text('View Full Details'),
              subtitle: const Text('See complete order information'),
              onTap: () {
                Navigator.pop(context);
                _showOrderDetails(order);
              },
            ),
            
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Future<void> _generateInvoice(OrderModel order) async {
    final pdf = pw.Document();
    
    pdf.addPage(
      pw.Page(
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header
              pw.Container(
                padding: const pw.EdgeInsets.all(16),
                decoration: pw.BoxDecoration(
                  color: PdfColors.blue50,
                  borderRadius: pw.BorderRadius.circular(8),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'Daily Milk Delivery',
                      style: pw.TextStyle(
                        fontSize: 24,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.blue800,
                      ),
                    ),
                    pw.SizedBox(height: 8),
                    pw.Text(
                      'INVOICE',
                      style: pw.TextStyle(
                        fontSize: 18,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 20),
              
              // Order Details
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text('Invoice #: ${order.orderId}'),
                      pw.Text('Date: ${order.formattedOrderDate}'),
                      pw.Text('Status: ${order.shippingStatus.toUpperCase()}'),
                    ],
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text('Customer: ${order.customerName}'),
                      pw.Text('Phone: ${order.phone}'),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 20),
              
                             // Customer Address
               pw.Container(
                 padding: const pw.EdgeInsets.all(12),
                 decoration: pw.BoxDecoration(
                   border: pw.Border.all(color: PdfColors.grey300),
                   borderRadius: pw.BorderRadius.circular(4),
                 ),
                 child: pw.Column(
                   crossAxisAlignment: pw.CrossAxisAlignment.start,
                   children: [
                     pw.Text(
                       'Delivery Address:',
                       style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                     ),
                     pw.SizedBox(height: 4),
                     pw.Text(order.deliveryAddress),
                     if (order.shippingDetails?.landmark != null) ...[
                       pw.SizedBox(height: 2),
                       pw.Text('Landmark: ${order.shippingDetails!.landmark}'),
                     ],
                     if (order.specialInstructions != null) ...[
                       pw.SizedBox(height: 4),
                       pw.Container(
                         padding: const pw.EdgeInsets.all(8),
                         decoration: pw.BoxDecoration(
                           color: PdfColors.orange50,
                           borderRadius: pw.BorderRadius.circular(4),
                         ),
                         child: pw.Text(
                           'Special Instructions: ${order.specialInstructions}',
                           style: const pw.TextStyle(fontSize: 10),
                         ),
                       ),
                     ],
                   ],
                 ),
               ),
              pw.SizedBox(height: 20),
              
              // Items Table
              pw.Table(
                border: pw.TableBorder.all(color: PdfColors.grey300),
                children: [
                  pw.TableRow(
                    decoration: const pw.BoxDecoration(color: PdfColors.grey100),
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text('Item', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text('Qty', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text('Price', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text('Total', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                      ),
                    ],
                  ),
                  ...order.orderItems.map((item) => pw.TableRow(
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text(item.itemName),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text('${item.quantity}'),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text('₹${item.price.toStringAsFixed(2)}'),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text('₹${item.totalPrice.toStringAsFixed(2)}'),
                      ),
                    ],
                  )),
                ],
              ),
              pw.SizedBox(height: 20),
              
                             // Delivery Information
               if (order.trackingNumber != null || order.courierName != null || order.estimatedDeliveryDate != null) ...[
                 pw.SizedBox(height: 20),
                 pw.Container(
                   padding: const pw.EdgeInsets.all(12),
                   decoration: pw.BoxDecoration(
                     color: PdfColors.blue50,
                     borderRadius: pw.BorderRadius.circular(4),
                   ),
                   child: pw.Column(
                     crossAxisAlignment: pw.CrossAxisAlignment.start,
                     children: [
                       pw.Text(
                         'Delivery Information:',
                         style: pw.TextStyle(
                           fontWeight: pw.FontWeight.bold,
                           color: PdfColors.blue800,
                         ),
                       ),
                       pw.SizedBox(height: 8),
                       if (order.trackingNumber != null)
                         pw.Text('Tracking Number: ${order.trackingNumber}'),
                       if (order.courierName != null)
                         pw.Text('Courier: ${order.courierName}'),
                       if (order.estimatedDeliveryDate != null)
                         pw.Text('Estimated Delivery: ${order.formattedEstimatedDeliveryDate}'),
                     ],
                   ),
                 ),
               ],
               
               // Total
               pw.Align(
                 alignment: pw.Alignment.centerRight,
                 child: pw.Container(
                   padding: const pw.EdgeInsets.all(12),
                   decoration: pw.BoxDecoration(
                     color: PdfColors.green50,
                     borderRadius: pw.BorderRadius.circular(4),
                   ),
                   child: pw.Text(
                     'Total Amount: ${order.formattedTotalAmount}',
                     style: pw.TextStyle(
                       fontSize: 18,
                       fontWeight: pw.FontWeight.bold,
                       color: PdfColors.green800,
                     ),
                   ),
                 ),
               ),
              
              pw.Spacer(),
              
              // Footer
              pw.Center(
                child: pw.Text(
                  'Thank you for choosing Daily Milk Delivery!',
                  style: pw.TextStyle(
                    fontSize: 12,
                    color: PdfColors.grey600,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );

    final bytes = await pdf.save();
    final directory = await getTemporaryDirectory();
    final file = File('${directory.path}/invoice_${order.orderId}.pdf');
    await file.writeAsBytes(bytes);
    print('✅ Invoice PDF saved to: ${file.path}');
  }

  Future<void> _generateShippingLabel(OrderModel order) async {
    final pdf = pw.Document();
    
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4.copyWith(
          width: PdfPageFormat.a4.width * 0.6,
          height: PdfPageFormat.a4.height * 0.4,
        ),
        build: (pw.Context context) {
          return pw.Container(
            padding: const pw.EdgeInsets.all(16),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(width: 2),
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                // Header
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'Daily Milk Delivery',
                          style: pw.TextStyle(
                            fontSize: 18,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.blue800,
                          ),
                        ),
                        pw.Text(
                          'SHIPPING LABEL',
                          style: pw.TextStyle(
                            fontSize: 12,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.grey600,
                          ),
                        ),
                      ],
                    ),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text(
                          'Order #${order.orderId.substring(0, 8).toUpperCase()}',
                          style: pw.TextStyle(
                            fontSize: 14,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        pw.Text(
                          'Date: ${order.formattedOrderDate}',
                          style: const pw.TextStyle(fontSize: 10),
                        ),
                      ],
                    ),
                  ],
                ),
                pw.SizedBox(height: 16),
                
                // Shipping Address
                pw.Container(
                  padding: const pw.EdgeInsets.all(12),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: PdfColors.grey300),
                    borderRadius: pw.BorderRadius.circular(4),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'SHIP TO:',
                        style: pw.TextStyle(
                          fontSize: 12,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.blue800,
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text(
                        order.shippingDetails?.fullName ?? order.customerName,
                        style: pw.TextStyle(
                          fontSize: 16,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        order.shippingDetails?.streetAddress ?? order.customerAddress,
                        style: const pw.TextStyle(fontSize: 12),
                      ),
                      if (order.shippingDetails?.landmark != null) ...[
                        pw.SizedBox(height: 2),
                        pw.Text(
                          'Near ${order.shippingDetails!.landmark}',
                          style: const pw.TextStyle(fontSize: 11),
                        ),
                      ],
                      pw.SizedBox(height: 2),
                      pw.Text(
                        '${order.shippingDetails?.city ?? 'City'}, ${order.shippingDetails?.state ?? 'State'} - ${order.shippingDetails?.postalCode ?? 'PIN'}',
                        style: const pw.TextStyle(fontSize: 12),
                      ),
                      pw.SizedBox(height: 4),
                      pw.Text(
                        'Phone: ${order.shippingDetails?.phoneNumber ?? order.phone}',
                        style: const pw.TextStyle(fontSize: 11),
                      ),
                      if (order.shippingDetails?.alternatePhone != null) ...[
                        pw.Text(
                          'Alt: ${order.shippingDetails!.alternatePhone}',
                          style: const pw.TextStyle(fontSize: 11),
                        ),
                      ],
                    ],
                  ),
                ),
                pw.SizedBox(height: 12),
                
                // Delivery Information
                pw.Row(
                  children: [
                    pw.Expanded(
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(
                            'Items: ${order.orderItems.length}',
                            style: const pw.TextStyle(fontSize: 11),
                          ),
                          if (order.trackingNumber != null) ...[
                            pw.SizedBox(height: 2),
                            pw.Text(
                              'Tracking: ${order.trackingNumber}',
                              style: const pw.TextStyle(fontSize: 10),
                            ),
                          ],
                          if (order.courierName != null) ...[
                            pw.SizedBox(height: 2),
                            pw.Text(
                              'Courier: ${order.courierName}',
                              style: const pw.TextStyle(fontSize: 10),
                            ),
                          ],
                        ],
                      ),
                    ),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text(
                          'Total: ${order.formattedTotalAmount}',
                          style: pw.TextStyle(
                            fontSize: 14,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.green800,
                          ),
                        ),
                        pw.Text(
                          'Payment: ${order.paymentStatus}',
                          style: const pw.TextStyle(fontSize: 10),
                        ),
                      ],
                    ),
                  ],
                ),
                
                // Special Instructions
                if (order.specialInstructions != null) ...[
                  pw.SizedBox(height: 8),
                  pw.Container(
                    padding: const pw.EdgeInsets.all(8),
                    decoration: pw.BoxDecoration(
                      color: PdfColors.orange50,
                      borderRadius: pw.BorderRadius.circular(4),
                    ),
                    child: pw.Text(
                      'Special Instructions: ${order.specialInstructions}',
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );

    final bytes = await pdf.save();
    final directory = await getTemporaryDirectory();
    final file = File('${directory.path}/shipping_label_${order.orderId}.pdf');
    await file.writeAsBytes(bytes);
    print('✅ Shipping label PDF saved to: ${file.path}');
  }

  void _showOrderDetails(OrderModel order) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Order Details - ${order.orderId}'),
        content: SizedBox(
          width: 500,
          height: 600,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Basic Order Info
                _buildSectionTitle('📋 Order Information'),
                _buildDetailRow('Order ID', order.orderId),
                _buildDetailRow('Order Date', order.formattedOrderDate),
                _buildDetailRow('Status', order.shippingStatus.toUpperCase()),
                _buildDetailRow('Payment Status', order.paymentStatus),
                _buildDetailRow('Payment Method', order.paymentMethod),
                _buildDetailRow('Total Amount', order.formattedTotalAmount),
                
                const SizedBox(height: 16),
                
                // Customer Information
                _buildSectionTitle('👤 Customer Information'),
                _buildDetailRow('Name', order.customerName),
                _buildDetailRow('Email', order.customerEmail),
                _buildDetailRow('Phone', order.deliveryPhone),
                
                const SizedBox(height: 16),
                
                // Shipping Details
                _buildSectionTitle('🚚 Shipping Details'),
                if (order.shippingDetails != null) ...[
                  _buildDetailRow('Full Name', order.shippingDetails!.fullName),
                  if (order.shippingDetails!.emailAddress != null)
                    _buildDetailRow('Email', order.shippingDetails!.emailAddress!),
                  _buildDetailRow('Phone', order.shippingDetails!.phoneNumber),
                  if (order.shippingDetails!.alternatePhone != null)
                    _buildDetailRow('Alt Phone', order.shippingDetails!.alternatePhone!),
                  _buildDetailRow('Address', order.shippingDetails!.streetAddress),
                  if (order.shippingDetails!.landmark != null)
                    _buildDetailRow('Landmark', order.shippingDetails!.landmark!),
                  _buildDetailRow('City', order.shippingDetails!.city),
                  _buildDetailRow('State', order.shippingDetails!.state),
                  _buildDetailRow('Postal Code', order.shippingDetails!.postalCode),
                  _buildDetailRow('Country', order.shippingDetails!.country),
                ] else ...[
                  _buildDetailRow('Address', order.customerAddress),
                ],
                
                const SizedBox(height: 16),
                
                // Delivery Information
                _buildSectionTitle('📦 Delivery Information'),
                if (order.estimatedDeliveryDate != null)
                  _buildDetailRow('Est. Delivery', order.formattedEstimatedDeliveryDate),
                if (order.trackingNumber != null)
                  _buildDetailRow('Tracking #', order.trackingNumber!),
                if (order.courierName != null)
                  _buildDetailRow('Courier', order.courierName!),
                if (order.specialInstructions != null)
                  _buildDetailRow('Instructions', order.specialInstructions!),
                
                const SizedBox(height: 16),
                
                // Order Items
                _buildSectionTitle('🛒 Order Items'),
                ...order.orderItems.map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.itemName,
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              Text(
                                'Qty: ${item.quantity} × ₹${item.price.toStringAsFixed(2)}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '₹${item.totalPrice.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                      ],
                    ),
                  ),
                )),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              _generateInvoice(order);
            },
            icon: const Icon(Icons.receipt),
            label: const Text('Download Invoice'),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.blue,
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}


