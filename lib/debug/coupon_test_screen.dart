import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../features/coupon/provider/coupon_provider.dart';
import 'simple_coupon_create.dart';

class CouponTestScreen extends ConsumerStatefulWidget {
  const CouponTestScreen({super.key});

  @override
  ConsumerState<CouponTestScreen> createState() => _CouponTestScreenState();
}

class _CouponTestScreenState extends ConsumerState<CouponTestScreen> {
  String _output = '';
  bool _isLoading = false;

  void _runCouponTest() async {
    setState(() {
      _isLoading = true;
      _output = 'Testing coupon system...\n';
    });

    try {
      // Test 1: Create sample coupons
      _addOutput('🧪 Creating sample coupons...');
      await SimpleCouponCreate.createSampleCoupons();
      
      // Test 2: Fetch all coupons
      _addOutput('📋 Fetching all coupons...');
      final coupons = await SimpleCouponCreate.getAllCoupons();
      _addOutput('✅ Found ${coupons.length} coupons in Firebase');
      
      // Test 3: Display coupon details
      for (final coupon in coupons) {
        _addOutput('  - ${coupon['code']}: ${coupon['title']} (${coupon['type']})');
      }
      
      _addOutput('🎉 Coupon test completed successfully!');
      
    } catch (e) {
      _addOutput('❌ Error in coupon test: $e');
    }

    setState(() {
      _isLoading = false;
    });
  }

  void _addOutput(String message) {
    setState(() {
      _output += '$message\n';
    });
  }

  void _createSingleTestCoupon() async {
    setState(() {
      _isLoading = true;
      _output = 'Creating single test coupon...\n';
    });

    try {
      final couponId = await SimpleCouponCreate.createCoupon(
        code: 'TEST${DateTime.now().millisecondsSinceEpoch}',
        title: 'Test Coupon',
        description: 'This is a test coupon created directly',
        type: 'percentage',
        value: 15.0,
        minimumOrderAmount: 200.0,
        usageLimit: 50,
      );

      if (couponId != null) {
        _addOutput('✅ Test coupon created with ID: $couponId');
      } else {
        _addOutput('❌ Failed to create test coupon');
      }

    } catch (e) {
      _addOutput('❌ Error creating test coupon: $e');
    }

    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final couponsAsync = ref.watch(couponsListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Coupon Test Screen'),
        backgroundColor: Colors.orange,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Coupon System Tests',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            
            // Test Buttons
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                ElevatedButton(
                  onPressed: _isLoading ? null : _runCouponTest,
                  child: const Text('Run Full Test'),
                ),
                ElevatedButton(
                  onPressed: _isLoading ? null : _createSingleTestCoupon,
                  child: const Text('Create Test Coupon'),
                ),
                ElevatedButton(
                  onPressed: () {
                    ref.invalidate(couponsListProvider);
                    ref.invalidate(couponStatsProvider);
                  },
                  child: const Text('Refresh Data'),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Provider Status
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Provider Status:',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    couponsAsync.when(
                      loading: () => const Text('🔄 Loading coupons...'),
                      error: (error, stack) => Text('❌ Error: $error'),
                      data: (coupons) => Text('✅ Loaded ${coupons.length} coupons from provider'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Output Console
            const Text(
              'Test Output:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black87,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey),
                ),
                child: SingleChildScrollView(
                  child: Text(
                    _output.isEmpty ? 'Click "Run Full Test" to start testing...' : _output,
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      color: Colors.green,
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