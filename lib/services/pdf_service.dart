import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:firebase_storage/firebase_storage.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import '../features/orders/model/order_model.dart';

class PdfService {
  static final FirebaseStorage _storage = FirebaseStorage.instance;

  // Generate shipping details PDF for web
  static Future<void> generateAndOpenShippingDetailsPdf(OrderModel order) async {
    try {
      final pdf = pw.Document();

      pdf.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(32),
          build: (pw.Context context) {
            return [
              // Header
              pw.Container(
                padding: const pw.EdgeInsets.only(bottom: 20),
                decoration: const pw.BoxDecoration(
                  border: pw.Border(
                    bottom: pw.BorderSide(width: 2, color: PdfColors.blue),
                  ),
                ),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'Daily Milk Delivery',
                          style: pw.TextStyle(
                            fontSize: 24,
                            fontWeight: pw.FontWeight.bold,
                            color: PdfColors.blue,
                          ),
                        ),
                        pw.Text(
                          'Shipping Details',
                          style: pw.TextStyle(
                            fontSize: 16,
                            color: PdfColors.grey700,
                          ),
                        ),
                      ],
                    ),
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.end,
                      children: [
                        pw.Text(
                          'Order ID: ${order.orderId}',
                          style: pw.TextStyle(
                            fontSize: 12,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        pw.Text(
                          'Date: ${order.formattedOrderDate}',
                          style: const pw.TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              pw.SizedBox(height: 20),

              // Customer Information
              pw.Container(
                padding: const pw.EdgeInsets.all(16),
                decoration: pw.BoxDecoration(
                  color: PdfColors.grey100,
                  borderRadius: pw.BorderRadius.circular(8),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'Customer Information',
                      style: pw.TextStyle(
                        fontSize: 16,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.blue,
                      ),
                    ),
                    pw.SizedBox(height: 12),
                    pw.Row(
                      children: [
                        pw.Expanded(
                          child: pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Text('Name:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                              pw.Text(order.customerName),
                              pw.SizedBox(height: 8),
                              pw.Text('Phone:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                              pw.Text(order.phone),
                            ],
                          ),
                        ),
                        pw.Expanded(
                          child: pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Text('Address:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                              pw.Text(order.customerAddress),
                              pw.SizedBox(height: 8),
                              pw.Text('Status:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                              pw.Container(
                                padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: pw.BoxDecoration(
                                  color: _getStatusColor(order.shippingStatus),
                                  borderRadius: pw.BorderRadius.circular(4),
                                ),
                                child: pw.Text(
                                  order.shippingStatus.toUpperCase(),
                                  style: const pw.TextStyle(
                                    color: PdfColors.white,
                                    fontSize: 10,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              pw.SizedBox(height: 20),

              // Order Items
              pw.Text(
                'Order Items',
                style: pw.TextStyle(
                  fontSize: 16,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.blue,
                ),
              ),
              pw.SizedBox(height: 12),

              pw.Table(
                border: pw.TableBorder.all(color: PdfColors.grey300),
                columnWidths: {
                  0: const pw.FlexColumnWidth(3),
                  1: const pw.FlexColumnWidth(1),
                  2: const pw.FlexColumnWidth(1.5),
                  3: const pw.FlexColumnWidth(1.5),
                },
                children: [
                  // Header
                  pw.TableRow(
                    decoration: const pw.BoxDecoration(color: PdfColors.grey200),
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text('Item Name', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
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
                  // Items
                  ...order.orderItems.map((item) => pw.TableRow(
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text(item.itemName),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text(item.quantity.toString()),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text('Rs.${item.price.toStringAsFixed(2)}'),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8),
                        child: pw.Text('Rs.${item.totalPrice.toStringAsFixed(2)}'),
                      ),
                    ],
                  )),
                ],
              ),

              pw.SizedBox(height: 20),

              // Total
              pw.Container(
                alignment: pw.Alignment.centerRight,
                child: pw.Container(
                  padding: const pw.EdgeInsets.all(16),
                  decoration: pw.BoxDecoration(
                    color: PdfColors.blue,
                    borderRadius: pw.BorderRadius.circular(8),
                  ),
                  child: pw.Text(
                    'Total Amount: Rs.${order.totalAmount.toStringAsFixed(2)}',
                    style: pw.TextStyle(
                      fontSize: 18,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.white,
                    ),
                  ),
                ),
              ),

              pw.SizedBox(height: 30),

              // Footer
              pw.Container(
                padding: const pw.EdgeInsets.only(top: 20),
                decoration: const pw.BoxDecoration(
                  border: pw.Border(
                    top: pw.BorderSide(width: 1, color: PdfColors.grey300),
                  ),
                ),
                child: pw.Center(
                  child: pw.Text(
                    'Thank you for choosing Daily Milk Delivery!',
                    style: pw.TextStyle(
                      fontSize: 14,
                      fontStyle: pw.FontStyle.italic,
                      color: PdfColors.grey600,
                    ),
                  ),
                ),
              ),
            ];
          },
        ),
      );

      // Generate PDF bytes
      final bytes = await pdf.save();
      
      // Save to temporary directory
      final directory = await getTemporaryDirectory();
      final file = File('${directory.path}/shipping_details_${order.orderId}.pdf');
      await file.writeAsBytes(bytes);
      
      print('✅ PDF saved to: ${file.path}');
      print('📄 Shipping details PDF generated successfully for order: ${order.orderId}');

    } catch (e) {
      print('Error generating shipping details PDF: $e');
      rethrow;
    }
  }

  // Download invoice from Firebase Storage for mobile
  static Future<void> downloadInvoice(String invoiceUrl, String orderId) async {
    try {
      final ref = _storage.refFromURL(invoiceUrl);
      final bytes = await ref.getData();

      if (bytes != null) {
        // Save to temporary directory
        final directory = await getTemporaryDirectory();
        final file = File('${directory.path}/invoice_$orderId.pdf');
        await file.writeAsBytes(bytes);
        
        print('✅ Invoice PDF saved to: ${file.path}');
        print('📄 Invoice downloaded successfully for order: $orderId');
      }
    } catch (e) {
      print('Error downloading invoice: $e');
      rethrow;
    }
  }

  // Print PDF (simplified version)
  static Future<void> printShippingDetails(OrderModel order) async {
    try {
      final bytes = await _generateShippingPdfBytes(order);
      final directory = await getTemporaryDirectory();
      final file = File('${directory.path}/print_shipping_details_${order.orderId}.pdf');
      await file.writeAsBytes(bytes);
      
      print('✅ Print PDF saved to: ${file.path}');
      print('📄 Print PDF generated successfully for order: ${order.orderId}');
    } catch (e) {
      print('Error printing PDF: $e');
      rethrow;
    }
  }

  // Share PDF (simplified version)
  static Future<void> shareShippingDetails(OrderModel order) async {
    try {
      final bytes = await _generateShippingPdfBytes(order);
      final directory = await getTemporaryDirectory();
      final file = File('${directory.path}/share_shipping_details_${order.orderId}.pdf');
      await file.writeAsBytes(bytes);
      
      print('✅ Share PDF saved to: ${file.path}');
      print('📄 Share PDF generated successfully for order: ${order.orderId}');
    } catch (e) {
      print('Error sharing PDF: $e');
      rethrow;
    }
  }

  static Future<Uint8List> _generateShippingPdfBytes(OrderModel order) async {
    final pdf = pw.Document();
    pdf.addPage(
      pw.Page(
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'Daily Milk Delivery - Shipping Details',
                style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
              ),
              pw.SizedBox(height: 20),
              pw.Text('Order ID: ${order.orderId}'),
              pw.Text('Customer: ${order.customerName}'),
              pw.Text('Phone: ${order.phone}'),
              pw.Text('Address: ${order.customerAddress}'),
              pw.Text('Status: ${order.shippingStatus}'),
              pw.SizedBox(height: 20),
              pw.Text('Order Items:', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              ...order.orderItems.map((item) => pw.Text('${item.itemName} x${item.quantity} - Rs.${item.totalPrice.toStringAsFixed(2)}')),
              pw.SizedBox(height: 20),
              pw.Text(
                'Total: Rs.${order.totalAmount.toStringAsFixed(2)}',
                style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
              ),
            ],
          );
        },
      ),
    );
    return pdf.save();
  }

  static PdfColor _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return PdfColors.orange;
      case 'processing':
        return PdfColors.blue;
      case 'shipped':
        return PdfColors.purple;
      case 'delivered':
      case 'completed':
        return PdfColors.green;
      case 'cancelled':
        return PdfColors.red;
      default:
        return PdfColors.grey;
    }
  }
}
