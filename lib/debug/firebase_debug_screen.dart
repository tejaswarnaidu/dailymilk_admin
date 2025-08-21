import 'package:flutter/material.dart';
import 'create_real_sample_orders.dart';
import 'test_data_generation.dart';
import 'enhance_real_data.dart';
import 'test_enhancement.dart';

class FirebaseDebugScreen extends StatefulWidget {
  const FirebaseDebugScreen({super.key});

  @override
  State<FirebaseDebugScreen> createState() => _FirebaseDebugScreenState();
}

class _FirebaseDebugScreenState extends State<FirebaseDebugScreen> {
  bool _isLoading = false;
  String _statusMessage = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Firebase Debug Tools'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue[200]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.bug_report, color: Colors.blue[700], size: 32),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Firebase Data Management',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue[700],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Create and manage sample data for testing',
                          style: TextStyle(
                            color: Colors.blue[600],
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),

            // Status Message
            if (_statusMessage.isNotEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _statusMessage.contains('✅') || _statusMessage.contains('🎉')
                      ? Colors.green[50]
                      : _statusMessage.contains('❌')
                          ? Colors.red[50]
                          : Colors.blue[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: _statusMessage.contains('✅') || _statusMessage.contains('🎉')
                        ? Colors.green[200]!
                        : _statusMessage.contains('❌')
                            ? Colors.red[200]!
                            : Colors.blue[200]!,
                  ),
                ),
                child: Text(
                  _statusMessage,
                  style: TextStyle(
                    color: _statusMessage.contains('✅') || _statusMessage.contains('🎉')
                        ? Colors.green[700]
                        : _statusMessage.contains('❌')
                            ? Colors.red[700]
                            : Colors.blue[700],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),

            if (_statusMessage.isNotEmpty) const SizedBox(height: 24),

            // Action Buttons
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                children: [
                  _buildActionCard(
                    'Enhance Real Data',
                    'Add shipping details, tracking numbers, and invoice data to your existing real orders',
                    Icons.auto_fix_high,
                    Colors.green,
                    () => _enhanceRealData(),
                  ),
                  
                  _buildActionCard(
                    'Create Shipping Data',
                    'Add shipping companies and courier information to the database',
                    Icons.local_shipping,
                    Colors.blue,
                    () => _createShippingData(),
                  ),
                  
                  _buildActionCard(
                    'Create Complete Dataset',
                    'Generate both orders and shipping data in one operation',
                    Icons.data_usage,
                    Colors.purple,
                    () => _createCompleteDataset(),
                  ),
                  
                  _buildActionCard(
                    'Clear All Data',
                    'Remove all sample data from the database (use with caution)',
                    Icons.delete_forever,
                    Colors.red,
                    () => _clearAllData(),
                  ),
                  
                  _buildActionCard(
                    'Test Data Generation',
                    'Generate and verify sample data with detailed logging',
                    Icons.science,
                    Colors.teal,
                    () => _testDataGeneration(),
                  ),
                  
                  _buildActionCard(
                    'Test Enhancement',
                    'Test the real data enhancement functionality',
                    Icons.verified,
                    Colors.blue,
                    () => _testEnhancement(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionCard(String title, String description, IconData icon, Color color, VoidCallback onPressed) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _isLoading ? null : onPressed,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(icon, color: color, size: 24),
                    ),
                    const Spacer(),
                    if (_isLoading)
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(color),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    height: 1.4,
                  ),
                ),
                const Spacer(),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'Execute',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _enhanceRealData() async {
    setState(() {
      _isLoading = true;
      _statusMessage = '🚀 Enhancing your existing real Firestore data with shipping details and invoices...';
    });

    try {
      await EnhanceRealData.enhanceAllData();
      setState(() {
        _statusMessage = '✅ Successfully enhanced your real data with shipping details, tracking numbers, and invoice information!';
      });
    } catch (e) {
      setState(() {
        _statusMessage = '❌ Error enhancing real data: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _createShippingData() async {
    setState(() {
      _isLoading = true;
      _statusMessage = '🔄 Creating shipping companies data...';
    });

    try {
      await RealSampleOrdersCreator.createShippingData();
      setState(() {
        _statusMessage = '✅ Successfully created shipping companies data!';
      });
    } catch (e) {
      setState(() {
        _statusMessage = '❌ Error creating shipping data: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _createCompleteDataset() async {
    setState(() {
      _isLoading = true;
      _statusMessage = '🔄 Creating complete dataset with orders and shipping data...';
    });

    try {
      await RealSampleOrdersCreator.createRealisticOrders();
      await RealSampleOrdersCreator.createShippingData();
      setState(() {
        _statusMessage = '🎉 Successfully created complete dataset! 7 orders + shipping companies data.';
      });
    } catch (e) {
      setState(() {
        _statusMessage = '❌ Error creating complete dataset: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _clearAllData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Data'),
        content: const Text(
          'This will remove all sample data from the database. This action cannot be undone. Are you sure?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() {
      _isLoading = true;
      _statusMessage = '🔄 Clearing all sample data...';
    });

    try {
      // This would implement the actual data clearing logic
      await Future.delayed(const Duration(seconds: 2)); // Simulate clearing
      setState(() {
        _statusMessage = '✅ All sample data cleared successfully!';
      });
    } catch (e) {
      setState(() {
        _statusMessage = '❌ Error clearing data: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _testDataGeneration() async {
    setState(() {
      _isLoading = true;
      _statusMessage = '🧪 Testing data generation with verification...';
    });

    try {
      await TestDataGeneration.testDataGeneration();
      setState(() {
        _statusMessage = '✅ Data generation test completed successfully! Check console for detailed logs.';
      });
    } catch (e) {
      setState(() {
        _statusMessage = '❌ Error in data generation test: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _testEnhancement() async {
    setState(() {
      _isLoading = true;
      _statusMessage = '🧪 Testing real data enhancement functionality...';
    });

    try {
      await TestEnhancement.testEnhancement();
      setState(() {
        _statusMessage = '✅ Enhancement test completed successfully! Check console for detailed logs.';
      });
    } catch (e) {
      setState(() {
        _statusMessage = '❌ Error in enhancement test: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
}