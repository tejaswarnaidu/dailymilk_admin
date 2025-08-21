import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:intl/intl.dart';
import '../model/order_model.dart';

class ShippingDetailsScreen extends StatelessWidget {
  final OrderModel order;

  const ShippingDetailsScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Shipping Details - ${order.orderId}'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () => _shareShippingDetails(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Order Summary Card
            _buildOrderSummaryCard(),
            const SizedBox(height: 16),
            
            // Shipping Information Card
            _buildShippingInfoCard(),
            const SizedBox(height: 16),
            
            // Tracking Timeline
            _buildTrackingTimeline(),
            const SizedBox(height: 16),
            
            // Delivery Address Card
            _buildDeliveryAddressCard(),
            const SizedBox(height: 16),
            
            // Action Buttons
            _buildActionButtons(context),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderSummaryCard() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.shopping_cart, color: Colors.blue[700]),
                const SizedBox(width: 8),
                Text(
                  'Order Summary',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[700],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildSummaryRow('Order ID', order.orderId),
            _buildSummaryRow('Order Date', _formatDate(order.orderDate)),
            _buildSummaryRow('Total Amount', order.formattedTotalAmount),
            _buildSummaryRow('Payment Status', order.paymentStatus.toUpperCase()),
            _buildSummaryRow('Payment Method', order.paymentMethod),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.green[50],
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.green[200]!),
              ),
              child: Text(
                'Status: ${order.shippingStatus.toUpperCase()}',
                style: TextStyle(
                  color: Colors.green[700],
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShippingInfoCard() {
    final shipping = order.shippingDetails;
    if (shipping == null) return const SizedBox.shrink();

    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.local_shipping, color: Colors.orange[700]),
                const SizedBox(width: 8),
                Text(
                  'Shipping Information',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.orange[700],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildShippingRow('Courier', shipping.courierName, Icons.local_shipping),
            _buildShippingRow('Tracking Number', shipping.trackingNumber, Icons.qr_code),
            _buildShippingRow('Delivery Partner', shipping.deliveryPartner, Icons.person),
            if (shipping.estimatedDeliveryDate != null)
              _buildShippingRow('Estimated Delivery', 
                _formatDate(shipping.estimatedDeliveryDate!), Icons.calendar_today),
            _buildShippingRow('Country', shipping.country, Icons.public),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue[200]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.blue[700], size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Your package is being handled by ${shipping.courierName} and will be delivered to your address.',
                      style: TextStyle(color: Colors.blue[700]),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrackingTimeline() {
    final shipping = order.shippingDetails;
    if (shipping == null) return const SizedBox.shrink();

    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.timeline, color: Colors.purple[700]),
                const SizedBox(width: 8),
                Text(
                  'Tracking Timeline',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.purple[700],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildTimelineStep(
              'Order Placed',
              _formatDate(order.orderDate),
              'Your order has been successfully placed',
              Icons.shopping_cart,
              Colors.green,
              isCompleted: true,
            ),
            _buildTimelineStep(
              'Order Confirmed',
              _formatDate(order.orderDate),
              'Order has been confirmed and is being processed',
              Icons.check_circle,
              Colors.blue,
              isCompleted: true,
            ),
            _buildTimelineStep(
              'In Transit',
              _formatDate(order.orderDate),
              'Package is on its way to you',
              Icons.local_shipping,
              Colors.orange,
              isCompleted: order.shippingStatus == 'completed',
            ),
            _buildTimelineStep(
              'Delivered',
              order.shippingStatus == 'completed' ? _formatDate(order.orderDate) : 'Pending',
              'Package has been delivered to your address',
              Icons.home,
              Colors.green,
              isCompleted: order.shippingStatus == 'completed',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeliveryAddressCard() {
    final shipping = order.shippingDetails;
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.location_on, color: Colors.red[700]),
                const SizedBox(width: 8),
                Text(
                  'Delivery Address',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.red[700],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    shipping?.fullName ?? order.customerName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    shipping?.streetAddress ?? order.customerAddress,
                    style: const TextStyle(fontSize: 14),
                  ),
                  if (shipping?.landmark != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Landmark: ${shipping!.landmark}',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Text(
                    '${shipping?.city ?? ''}, ${shipping?.state ?? ''} - ${shipping?.postalCode ?? ''}',
                    style: const TextStyle(fontSize: 14),
                  ),
                  Text(
                    shipping?.country ?? 'India',
                    style: const TextStyle(fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.phone, size: 16, color: Colors.grey[600]),
                      const SizedBox(width: 4),
                      Text(
                        shipping?.phoneNumber ?? order.phone,
                        style: const TextStyle(fontSize: 14),
                      ),
                    ],
                  ),
                  if (shipping?.emailAddress != null) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.email, size: 16, color: Colors.grey[600]),
                        const SizedBox(width: 4),
                        Text(
                          shipping!.emailAddress!,
                          style: const TextStyle(fontSize: 14),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Actions',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _trackPackage(),
                    icon: const Icon(Icons.track_changes),
                    label: const Text('Track Package'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _callCourier(),
                    icon: const Icon(Icons.phone),
                    label: const Text('Call Courier'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _generateInvoice(context),
                    icon: const Icon(Icons.receipt),
                    label: const Text('Download Invoice'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _generateShippingLabel(context),
                    icon: const Icon(Icons.local_shipping),
                    label: const Text('Shipping Label'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.purple,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShippingRow(String label, String? value, IconData icon) {
    if (value == null || value.isEmpty) return const SizedBox.shrink();
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineStep(
    String title,
    String date,
    String description,
    IconData icon,
    Color color,
    {required bool isCompleted}
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isCompleted ? color : Colors.grey[300],
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: isCompleted ? Colors.white : Colors.grey[600],
              size: 20,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isCompleted ? color : Colors.grey[600],
                  ),
                ),
                Text(
                  date,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[700],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'N/A';
    return DateFormat('dd/MM/yyyy HH:mm').format(date);
  }

  void _trackPackage() {
    final shipping = order.shippingDetails;
    if (shipping?.trackingNumber == null) {
      _showSnackBar('No tracking number available');
      return;
    }

    String? trackingUrl;
    final courier = shipping!.courierName?.toLowerCase();
    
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
      _launchUrl(trackingUrl);
    } else {
      _showSnackBar('Tracking URL not available for this courier');
    }
  }

  void _callCourier() {
    final shipping = order.shippingDetails;
    final phone = shipping?.phoneNumber ?? order.phone;
    if (phone != null) {
      _launchUrl('tel:$phone');
    } else {
      _showSnackBar('Phone number not available');
    }
  }

  void _generateInvoice(BuildContext context) {
    // This will be handled by the parent screen
    Navigator.pop(context, 'invoice');
  }

  void _generateShippingLabel(BuildContext context) {
    // This will be handled by the parent screen
    Navigator.pop(context, 'shipping_label');
  }

  void _shareShippingDetails(BuildContext context) {
    final shipping = order.shippingDetails;
    if (shipping == null) {
      _showSnackBar('Shipping details not available');
      return;
    }

    final shareText = '''
Daily Milk Delivery - Shipping Details

Order ID: ${order.orderId}
Customer: ${order.customerName}
Courier: ${shipping.courierName}
Tracking Number: ${shipping.trackingNumber}
Estimated Delivery: ${_formatDate(shipping.estimatedDeliveryDate)}

Delivery Address:
${shipping.fullName}
${shipping.streetAddress}
${shipping.city}, ${shipping.state} - ${shipping.postalCode}
${shipping.country}

Phone: ${shipping.phoneNumber}
''';

    // In a real app, you would use a share plugin here
    print('Share text: $shareText');
    _showSnackBar('Shipping details copied to clipboard');
  }

  void _launchUrl(String url) async {
    try {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        _showSnackBar('Could not open URL: $url');
      }
    } catch (e) {
      _showSnackBar('Error opening URL: $e');
    }
  }

  void _showSnackBar(String message) {
    // This would need to be handled by the parent screen
    print('SnackBar: $message');
  }
}
