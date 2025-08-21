import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../model/order_model.dart';
import '../provider/order_provider.dart';
import 'shipping_details_screen.dart';
import '../../../debug/create_real_sample_orders.dart';
import '../../../debug/enhance_real_data.dart';
import 'shipping_details_screen.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:intl/intl.dart';

class CompletedOrderScreen extends ConsumerStatefulWidget {
  const CompletedOrderScreen({super.key});

  @override
  ConsumerState<CompletedOrderScreen> createState() => _CompletedOrderScreenState();
}

class _CompletedOrderScreenState extends ConsumerState<CompletedOrderScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  int _selectedRowsPerPage = 10;
  int _currentPage = 0;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<OrderModel> _filterOrders(List<OrderModel> orders) {
    if (_searchQuery.isEmpty) return orders;
    
    return orders.where((order) {
      final query = _searchQuery.toLowerCase();
      return order.customerName.toLowerCase().contains(query) ||
             order.orderId.toLowerCase().contains(query) ||
             order.phone.toLowerCase().contains(query) ||
             (order.shippingDetails?.trackingNumber?.toLowerCase().contains(query) ?? false);
    }).toList();
  }

  List<OrderModel> _paginateOrders(List<OrderModel> orders) {
    final startIndex = _currentPage * _selectedRowsPerPage;
    final endIndex = startIndex + _selectedRowsPerPage;
    return orders.sublist(
      startIndex,
      endIndex > orders.length ? orders.length : endIndex,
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
                    pw.SizedBox(height: 4),
                    pw.Text(
                      'Real Firestore Data - Professional Invoice',
                      style: pw.TextStyle(
                        fontSize: 12,
                        color: PdfColors.grey600,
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
                    pw.Text(order.customerAddress),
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
              
              // Shipping Information (if available)
              if (order.shippingDetails != null) ...[
                pw.SizedBox(height: 20),
                pw.Container(
                  padding: const pw.EdgeInsets.all(12),
                  decoration: pw.BoxDecoration(
                    color: PdfColors.orange50,
                    borderRadius: pw.BorderRadius.circular(4),
                    border: pw.Border.all(color: PdfColors.orange200),
                  ),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(
                        'Shipping Information:',
                        style: pw.TextStyle(
                          fontSize: 14,
                          fontWeight: pw.FontWeight.bold,
                          color: PdfColors.orange800,
                        ),
                      ),
                      pw.SizedBox(height: 8),
                      pw.Text('Courier: ${order.shippingDetails!.courierName}'),
                      pw.Text('Tracking: ${order.shippingDetails!.trackingNumber}'),
                      pw.Text('Status: ${order.shippingStatus.toUpperCase()}'),
                    ],
                  ),
                ),
              ],
              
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
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('✅ Invoice saved successfully!\nPath: ${file.path}'),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: 'OK',
          textColor: Colors.white,
          onPressed: () {},
        ),
      ),
    );
    
    print('✅ Invoice PDF saved to: ${file.path}');
  }

  Future<void> _generateShippingLabel(OrderModel order) async {
    final pdf = pw.Document();
    
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4.copyWith(
          width: PdfPageFormat.a4.width * 0.5,
          height: PdfPageFormat.a4.height * 0.3,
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
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      'Daily Milk Delivery',
                      style: pw.TextStyle(
                        fontSize: 16,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.Text(
                      'Order #${order.orderId}',
                      style: pw.TextStyle(
                        fontSize: 12,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                pw.SizedBox(height: 12),
                pw.Text(
                  'SHIP TO:',
                  style: pw.TextStyle(
                    fontSize: 10,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  order.customerName,
                  style: pw.TextStyle(
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  order.customerAddress,
                  style: const pw.TextStyle(fontSize: 12),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  'Phone: ${order.phone}',
                  style: const pw.TextStyle(fontSize: 10),
                ),
                pw.SizedBox(height: 8),
                if (order.shippingDetails?.trackingNumber != null) ...[
                  pw.Text(
                    'Tracking: ${order.shippingDetails!.trackingNumber}',
                    style: pw.TextStyle(
                      fontSize: 10,
                      fontWeight: pw.FontWeight.bold,
                    ),
                  ),
                  pw.SizedBox(height: 4),
                ],
                pw.Spacer(),
                pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      'Items: ${order.orderItems.length}',
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                    pw.Text(
                      'Total: ${order.formattedTotalAmount}',
                      style: pw.TextStyle(
                        fontSize: 12,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ],
                ),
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
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('✅ Shipping label saved successfully!\nPath: ${file.path}'),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: 'OK',
          textColor: Colors.white,
          onPressed: () {},
        ),
      ),
    );
    
    print('✅ Shipping label PDF saved to: ${file.path}');
  }

  Future<void> _trackPackage(OrderModel order) async {
    if (order.shippingDetails?.trackingNumber == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No tracking number available for this order'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Try to open tracking URL based on courier
    String? trackingUrl;
    final courier = order.shippingDetails!.courierName?.toLowerCase();
    
    if (courier?.contains('dtdc') == true) {
      trackingUrl = 'https://www.dtdc.com/tracking';
    } else if (courier?.contains('blue dart') == true) {
      trackingUrl = 'https://www.bluedart.com/tracking';
    } else if (courier?.contains('fedex') == true) {
      trackingUrl = 'https://www.fedex.com/tracking';
    } else if (courier?.contains('delhivery') == true) {
      trackingUrl = 'https://www.delhivery.com/track';
    } else if (courier?.contains('amazon') == true) {
      trackingUrl = 'https://www.amazon.in/track';
    } else if (courier?.contains('dhl') == true) {
      trackingUrl = 'https://www.dhl.com/tracking';
    } else if (courier?.contains('ecom') == true) {
      trackingUrl = 'https://www.ecomexpress.in/tracking';
    }

    if (trackingUrl != null) {
      try {
        final uri = Uri.parse(trackingUrl);
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Could not open tracking: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } else {
      // Show tracking info in dialog
      _showTrackingInfo(order);
    }
  }

  void _showTrackingInfo(OrderModel order) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tracking Information'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTrackingRow('Order ID', order.orderId),
            _buildTrackingRow('Tracking Number', order.shippingDetails?.trackingNumber ?? 'N/A'),
            _buildTrackingRow('Courier', order.shippingDetails?.courierName ?? 'N/A'),
            _buildTrackingRow('Estimated Delivery', 
              order.shippingDetails?.estimatedDeliveryDate != null 
                ? DateFormat('dd/MM/yyyy').format(order.shippingDetails!.estimatedDeliveryDate!)
                : 'N/A'),
            _buildTrackingRow('Status', order.shippingStatus.toUpperCase()),
          ],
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

  Widget _buildTrackingRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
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

  @override
  Widget build(BuildContext context) {
    final ordersAsync = ref.watch(ordersStreamProvider);

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Completed Orders'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Header Section
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Breadcrumb
                Row(
                  children: [
                    Icon(Icons.home, size: 16, color: Colors.grey[600]),
                    const SizedBox(width: 8),
                    Text(
                      'Home > Completed Orders',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                
                // Controls Row
                Row(
                  children: [
                    // Show entries dropdown
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey[300]!),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<int>(
                          value: _selectedRowsPerPage,
                          items: [5, 10, 25, 50].map((value) {
                            return DropdownMenuItem(
                              value: value,
                              child: Text('Show $value entries'),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              _selectedRowsPerPage = value!;
                              _currentPage = 0;
                            });
                          },
                        ),
                      ),
                    ),
                    
                    const SizedBox(width: 16),
                    
                    // Enhance Real Data Button
                    ElevatedButton.icon(
                      onPressed: () => _enhanceRealData(),
                      icon: const Icon(Icons.auto_fix_high, size: 16),
                      label: const Text('Enhance Real Data'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      ),
                    ),
                    
                    const SizedBox(width: 8),
                    
                    // Refresh Button
                    ElevatedButton.icon(
                      onPressed: () => ref.refresh(ordersStreamProvider),
                      icon: const Icon(Icons.refresh, size: 16),
                      label: const Text('Refresh'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      ),
                    ),
                    
                    const Spacer(),
                    
                    // Search field
                    SizedBox(
                      width: 250,
                      child: TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          labelText: 'Search orders...',
                          prefixIcon: const Icon(Icons.search),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                        ),
                        onChanged: (value) {
                          setState(() {
                            _searchQuery = value;
                            _currentPage = 0;
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Orders Table
          Expanded(
            child: Container(
              margin: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: ordersAsync.when(
                data: (orders) {
                  // Filter completed orders only
                  final completedOrders = orders.where((order) =>
                    order.shippingStatus.toLowerCase().contains('completed') ||
                    order.shippingStatus.toLowerCase().contains('delivered')
                  ).toList();
                  
                  final filteredOrders = _filterOrders(completedOrders);
                  final paginatedOrders = _paginateOrders(filteredOrders);
                  final totalPages = (filteredOrders.length / _selectedRowsPerPage).ceil();

                  // Debug info
                  print('🎯 Debug Info:');
                  print('📊 Total orders from Firestore: ${orders.length}');
                  print('✅ Completed orders: ${completedOrders.length}');
                  print('🔍 Filtered orders: ${filteredOrders.length}');
                  print('📄 Paginated orders: ${paginatedOrders.length}');
                  
                  if (completedOrders.isNotEmpty) {
                    print('📋 Sample order data:');
                    print('   Order ID: ${completedOrders.first.orderId}');
                    print('   Customer: ${completedOrders.first.customerName}');
                    print('   Amount: ${completedOrders.first.formattedTotalAmount}');
                    print('   Status: ${completedOrders.first.shippingStatus}');
                    if (completedOrders.first.shippingDetails != null) {
                      print('   Courier: ${completedOrders.first.shippingDetails!.courierName}');
                      print('   Tracking: ${completedOrders.first.shippingDetails!.trackingNumber}');
                    }
                  }

                  if (completedOrders.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.inbox, size: 64, color: Colors.grey),
                          const SizedBox(height: 16),
                          const Text(
                            'No completed orders found',
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.grey,
                            ),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: () => _enhanceRealData(),
                            icon: const Icon(Icons.auto_fix_high),
                            label: const Text('Enhance Real Data'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Click the button above to enhance your existing real orders\nwith detailed shipping information, tracking numbers, and invoice data.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return Column(
                    children: [
                      // Success Message
                      if (completedOrders.isNotEmpty)
                        Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.green[50],
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.green[200]!),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.check_circle, color: Colors.green[600], size: 20),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  '✅ Real Firestore data loaded: ${completedOrders.length} completed orders with enhanced shipping details and invoices',
                                  style: TextStyle(
                                    color: Colors.green[700],
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      
                      // Table Header
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.grey[50],
                          borderRadius: const BorderRadius.only(
                            topLeft: Radius.circular(12),
                            topRight: Radius.circular(12),
                          ),
                        ),
                        child: Row(
                          children: [
                            const SizedBox(width: 50, child: Text('#', style: TextStyle(fontWeight: FontWeight.bold))),
                            const SizedBox(width: 120, child: Text('Order ID', style: TextStyle(fontWeight: FontWeight.bold))),
                            const SizedBox(width: 150, child: Text('Customer', style: TextStyle(fontWeight: FontWeight.bold))),
                            const SizedBox(width: 120, child: Text('Phone', style: TextStyle(fontWeight: FontWeight.bold))),
                            const SizedBox(width: 100, child: Text('Date', style: TextStyle(fontWeight: FontWeight.bold))),
                            const SizedBox(width: 100, child: Text('Amount', style: TextStyle(fontWeight: FontWeight.bold))),
                            const SizedBox(width: 100, child: Text('Status', style: TextStyle(fontWeight: FontWeight.bold))),
                            const Expanded(child: Text('Actions', style: TextStyle(fontWeight: FontWeight.bold))),
                          ],
                        ),
                      ),
                      
                      // Table Body
                      Expanded(
                        child: ListView.builder(
                          itemCount: paginatedOrders.length,
                          itemBuilder: (context, index) {
                            final order = paginatedOrders[index];
                            final globalIndex = _currentPage * _selectedRowsPerPage + index + 1;
                            
                            return Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                border: Border(
                                  bottom: BorderSide(color: Colors.grey[200]!),
                                ),
                              ),
                              child: Row(
                                children: [
                                  SizedBox(width: 50, child: Text('$globalIndex')),
                                  SizedBox(
                                    width: 120,
                                    child: Text(
                                      order.orderId,
                                      style: const TextStyle(fontWeight: FontWeight.w500),
                                    ),
                                  ),
                                  SizedBox(
                                    width: 150,
                                    child: Text(
                                      order.customerName,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  SizedBox(width: 120, child: Text(order.phone)),
                                  SizedBox(width: 100, child: Text(order.formattedOrderDate)),
                                  SizedBox(
                                    width: 100,
                                    child: Text(
                                      order.formattedTotalAmount,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.green,
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    width: 100,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: Colors.green[100],
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        order.shippingStatus.toUpperCase(),
                                        style: TextStyle(
                                          color: Colors.green[800],
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Wrap(
                                      spacing: 8,
                                      children: [
                                        // Download Invoice Button
                                        ElevatedButton.icon(
                                          onPressed: () => _generateInvoice(order),
                                          icon: const Icon(Icons.receipt, size: 16),
                                          label: const Text('Invoice'),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.blue,
                                            foregroundColor: Colors.white,
                                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                            textStyle: const TextStyle(fontSize: 12),
                                          ),
                                        ),
                                        
                                        // Shipping Label Button
                                        ElevatedButton.icon(
                                          onPressed: () => _generateShippingLabel(order),
                                          icon: const Icon(Icons.local_shipping, size: 16),
                                          label: const Text('Ship'),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.orange,
                                            foregroundColor: Colors.white,
                                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                            textStyle: const TextStyle(fontSize: 12),
                                          ),
                                        ),
                                        
                                        // Track Package Button
                                        if (order.shippingDetails?.trackingNumber != null)
                                          ElevatedButton.icon(
                                            onPressed: () => _trackPackage(order),
                                            icon: const Icon(Icons.track_changes, size: 16),
                                            label: const Text('Track'),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.purple,
                                              foregroundColor: Colors.white,
                                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                              textStyle: const TextStyle(fontSize: 12),
                                            ),
                                          ),
                                        
                                        // View Details Button
                                        IconButton(
                                          onPressed: () => _showOrderDetails(context, order),
                                          icon: const Icon(Icons.visibility),
                                          style: IconButton.styleFrom(
                                            backgroundColor: Colors.grey[100],
                                          ),
                                        ),
                                        
                                        // Shipping Details Button
                                        if (order.shippingDetails != null)
                                          IconButton(
                                            onPressed: () => _showShippingDetails(context, order),
                                            icon: const Icon(Icons.local_shipping),
                                            style: IconButton.styleFrom(
                                              backgroundColor: Colors.orange[100],
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                      
                      // Pagination Footer
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.grey[50],
                          borderRadius: const BorderRadius.only(
                            bottomLeft: Radius.circular(12),
                            bottomRight: Radius.circular(12),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Showing ${_currentPage * _selectedRowsPerPage + 1} to ${(_currentPage + 1) * _selectedRowsPerPage > filteredOrders.length ? filteredOrders.length : (_currentPage + 1) * _selectedRowsPerPage} of ${filteredOrders.length} entries',
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                            Row(
                              children: [
                                IconButton(
                                  onPressed: _currentPage > 0
                                    ? () => setState(() => _currentPage--)
                                    : null,
                                  icon: const Icon(Icons.chevron_left),
                                ),
                                Text('Page ${_currentPage + 1} of ${totalPages > 0 ? totalPages : 1}'),
                                IconButton(
                                  onPressed: _currentPage < totalPages - 1
                                    ? () => setState(() => _currentPage++)
                                    : null,
                                  icon: const Icon(Icons.chevron_right),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stack) => Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error, color: Colors.red, size: 48),
                      const SizedBox(height: 16),
                      Text(
                        'Error loading orders: $error',
                        style: const TextStyle(color: Colors.red),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => ref.refresh(ordersStreamProvider),
                        child: const Text('Retry'),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => _enhanceRealData(),
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                        child: const Text('Enhance Real Data'),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'If no data is showing, click "Enhance Real Data" to add shipping details and invoice information to your existing orders.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showOrderDetails(BuildContext context, OrderModel order) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Order Details - ${order.orderId}'),
        content: SizedBox(
          width: 500,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDetailRow('Customer', order.customerName),
              _buildDetailRow('Phone', order.phone),
              _buildDetailRow('Email', order.customerEmail),
              _buildDetailRow('Address', order.customerAddress),
              _buildDetailRow('Date', order.formattedOrderDate),
              _buildDetailRow('Status', order.shippingStatus),
              _buildDetailRow('Payment', order.paymentStatus),
              _buildDetailRow('Total', order.formattedTotalAmount),
              
              if (order.shippingDetails != null) ...[
                const SizedBox(height: 16),
                const Text('Shipping Details:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 8),
                _buildDetailRow('Courier', order.shippingDetails!.courierName ?? 'N/A'),
                _buildDetailRow('Tracking', order.shippingDetails!.trackingNumber ?? 'N/A'),
                if (order.shippingDetails!.estimatedDeliveryDate != null)
                  _buildDetailRow('Est. Delivery', 
                    DateFormat('dd/MM/yyyy').format(order.shippingDetails!.estimatedDeliveryDate!)),
              ],
              
              const SizedBox(height: 16),
              const Text('Items:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 8),
              ...order.orderItems.map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text('${item.itemName} (${item.quantity}x)'),
                    ),
                    Text('₹${item.totalPrice.toStringAsFixed(2)}'),
                  ],
                ),
              )),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _generateInvoice(order);
            },
            child: const Text('Download Invoice'),
          ),
          if (order.shippingDetails?.trackingNumber != null)
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _trackPackage(order);
              },
              child: const Text('Track Package'),
            ),
        ],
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
            width: 100,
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

  void _showShippingDetails(BuildContext context, OrderModel order) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ShippingDetailsScreen(order: order),
      ),
    ).then((result) {
      if (result == 'invoice') {
        _generateInvoice(order);
      } else if (result == 'shipping_label') {
        _generateShippingLabel(order);
      }
    });
  }

  Future<void> _enhanceRealData() async {
    try {
      await EnhanceRealData.enhanceAllData();
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Real data enhanced successfully! Refresh to see shipping details and invoices.'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 3),
        ),
      );
      
      // Refresh the data
      ref.refresh(ordersStreamProvider);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Error enhancing real data: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
