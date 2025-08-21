import 'package:flutter/material.dart';
import 'firebase_data_checker.dart';

class FirebaseTestScreen extends StatefulWidget {
  const FirebaseTestScreen({super.key});

  @override
  State<FirebaseTestScreen> createState() => _FirebaseTestScreenState();
}

class _FirebaseTestScreenState extends State<FirebaseTestScreen> {
  String _output = '';
  bool _isLoading = false;

  void _runCheck() async {
    setState(() {
      _isLoading = true;
      _output = 'Running Firebase data check...\n';
    });

    try {
      // Capture print output
      final stats = await FirebaseDataChecker.getQuickStats();
      
      setState(() {
        _output = 'Firebase Collections Status:\n\n';
        stats.forEach((collection, count) {
          _output += '$collection: $count documents\n';
        });
        
        _output += '\n--- Summary ---\n';
        _output += 'Total Cities: ${stats['cities'] ?? 0}\n';
        _output += 'Total Banners: ${stats['banners'] ?? 0}\n';
        _output += 'Total Categories: ${stats['categories'] ?? 0}\n';
        _output += 'Total Subcategories: ${stats['subcategories'] ?? 0}\n';
        _output += 'Total Delivery Boys: ${stats['agent_users'] ?? 0}\n';
        _output += 'Total Collections: ${stats['collections'] ?? 0}\n';
        _output += 'Total Coupons: ${stats['coupons'] ?? 0}\n';
        _output += 'Total Products: ${stats['products'] ?? 0}\n';
        _output += 'Total Deliveries: ${stats['deliveries'] ?? 0}\n';
        _output += 'Total Users: ${stats['users'] ?? 0}\n';
        _output += 'Total Orders: ${stats['orders'] ?? 0}\n';
        _output += 'Total Subscription Orders: ${stats['subscription_orders'] ?? 0}\n';
      });
    } catch (e) {
      setState(() {
        _output = 'Error: $e';
      });
    }

    setState(() {
      _isLoading = false;
    });
  }

  void _checkDeliveryBoys() async {
    setState(() {
      _isLoading = true;
      _output = 'Checking delivery boys...\n';
    });

    try {
      await FirebaseDataChecker.checkDeliveryBoys();
      setState(() {
        _output += 'Check complete! See console for details.';
      });
    } catch (e) {
      setState(() {
        _output = 'Error: $e';
      });
    }

    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Firebase Data Test'),
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                ElevatedButton(
                  onPressed: _isLoading ? null : _runCheck,
                  child: const Text('Check All Collections'),
                ),
                const SizedBox(width: 16),
                ElevatedButton(
                  onPressed: _isLoading ? null : _checkDeliveryBoys,
                  child: const Text('Check Delivery Boys'),
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (_isLoading)
              const CircularProgressIndicator()
            else
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: SingleChildScrollView(
                    child: Text(
                      _output.isEmpty ? 'Click a button to run tests' : _output,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
} 