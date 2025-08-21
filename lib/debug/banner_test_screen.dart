import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../features/banner/provider/banner_provider.dart';
import '../services/teja_banner_service.dart';
import 'test_banner_save.dart';

class BannerTestScreen extends ConsumerStatefulWidget {
  const BannerTestScreen({super.key});

  @override
  ConsumerState<BannerTestScreen> createState() => _BannerTestScreenState();
}

class _BannerTestScreenState extends ConsumerState<BannerTestScreen> {
  String _output = '';
  bool _isLoading = false;

  void _runBannerTest() async {
    setState(() {
      _isLoading = true;
      _output = 'Running banner system test...\n';
    });

    try {
      final tejaBannerService = ref.read(tejaBannerServiceProvider);
      
      _addOutput('1. Testing Teja Banner Service connection...');
      final connectionTest = await tejaBannerService.testConnection();
      _addOutput('   Connection test: ${connectionTest ? 'SUCCESS' : 'FAILED (Mock mode)'}');
      
      _addOutput('\n2. Testing banner repository...');
      final bannerRepository = ref.read(bannerRepositoryProvider);
      final stats = await bannerRepository.getBannerStats();
      _addOutput('   Banner statistics:');
      stats.forEach((key, value) {
        _addOutput('     $key: $value');
      });
      
      _addOutput('\n3. Testing banner data fetch...');
      final bannersForTeja = await tejaBannerService.getAllBanners();
      _addOutput('   Banners for Teja app: ${bannersForTeja['success'] ? 'SUCCESS' : 'FAILED'}');
      _addOutput('   Total banners: ${bannersForTeja['count']}');
      
      if (bannersForTeja['banners'] != null) {
        final banners = bannersForTeja['banners'] as List;
        for (int i = 0; i < banners.length && i < 3; i++) {
          final banner = banners[i];
          _addOutput('   Banner ${i + 1}: ${banner['title']} (${banner['category']})');
        }
      }
      
      _addOutput('\n4. Testing promotional banners...');
      final promotionalBanners = await tejaBannerService.getPromotionalBanners();
      _addOutput('   Promotional banners: ${promotionalBanners['success'] ? 'SUCCESS' : 'FAILED'}');
      _addOutput('   Count: ${promotionalBanners['count']}');
      
      _addOutput('\n✅ Banner system test completed successfully!');
      
    } catch (e) {
      _addOutput('\n❌ Error during banner test: $e');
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

  void _testBannerCreation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Test Banner Creation'),
        content: const Text(
          'To test banner creation:\n\n'
          '1. Go to "List Banner" screen\n'
          '2. Click "Add Banner" button\n'
          '3. Fill in the form with test data\n'
          '4. Upload a test image\n'
          '5. Save the banner\n\n'
          'The banner should be saved to Firebase and synced to Teja app.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _testSyncToTeja() async {
    setState(() {
      _isLoading = true;
      _output = 'Testing sync to Teja app...\n';
    });

    try {
      final syncAllBanners = ref.read(syncAllBannersToTejaProvider);
      final success = await syncAllBanners();
      
      _addOutput(success 
          ? '✅ Sync to Teja app: SUCCESS' 
          : '❌ Sync to Teja app: FAILED');
      
    } catch (e) {
      _addOutput('❌ Error syncing to Teja app: $e');
    }

    setState(() {
      _isLoading = false;
    });
  }

  void _testDirectSave() async {
    setState(() {
      _isLoading = true;
      _output = 'Testing direct banner save to Firebase...\n';
    });

    try {
      await TestBannerSave.testDirectSave();
      _addOutput('✅ Direct save test completed - check Firebase console');
      
    } catch (e) {
      _addOutput('❌ Error in direct save test: $e');
    }

    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bannersAsync = ref.watch(bannersListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Banner System Test'),
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Test buttons
            Wrap(
              spacing: 8,
              children: [
                ElevatedButton(
                  onPressed: _isLoading ? null : _runBannerTest,
                  child: const Text('Run System Test'),
                ),
                ElevatedButton(
                  onPressed: _isLoading ? null : _testBannerCreation,
                  child: const Text('Test Creation Guide'),
                ),
                ElevatedButton(
                  onPressed: _isLoading ? null : _testSyncToTeja,
                  child: const Text('Test Sync to Teja'),
                ),
                                 ElevatedButton(
                   onPressed: () {
                     ref.invalidate(bannersListProvider);
                     ref.invalidate(bannerStatsProvider);
                   },
                   child: const Text('Refresh Data'),
                 ),
                 ElevatedButton(
                   onPressed: _isLoading ? null : _testDirectSave,
                   child: const Text('Test Direct Save'),
                 ),
              ],
            ),
            const SizedBox(height: 16),

            // Real-time banner count
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Live Banner Count',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    bannersAsync.when(
                      loading: () => const Text('Loading...'),
                      error: (error, stack) => Text('Error: $error'),
                      data: (banners) => Text(
                        'Total banners in Firebase: ${banners.length}',
                        style: const TextStyle(fontSize: 18, color: Colors.green),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Output console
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
                    color: Colors.grey[50],
                  ),
                  child: SingleChildScrollView(
                    child: Text(
                      _output.isEmpty ? 'Click a test button to run tests' : _output,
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