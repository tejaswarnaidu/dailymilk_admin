import 'dart:async';
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:http/http.dart' as http;
import '../features/product/model/enhanced_product_model.dart';
import '../config/cloudinary_config.dart';
import 'teja_api_service.dart';

class IntegrationService {
  static final IntegrationService _instance = IntegrationService._internal();
  factory IntegrationService() => _instance;
  IntegrationService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final TejaApiService _tejaApiService = TejaApiService();

  // Stream subscriptions for real-time updates
  StreamSubscription<QuerySnapshot>? _productsSubscription;
  StreamSubscription<QuerySnapshot>? _categoriesSubscription;
  StreamSubscription<QuerySnapshot>? _dealsSubscription;

  bool _isInitialized = false;
  bool _autoSyncEnabled = true;

  // Configuration
  static const String _tejaWebhookUrl =
      'https://your-teja-app.com/api/webhooks/admin-updates';
  static const Duration _syncDebounceDelay = Duration(seconds: 2);

  Timer? _syncTimer;
  final Set<String> _pendingSyncProducts = {};
  final Set<String> _pendingSyncCategories = {};

  /// Initialize the integration service
  Future<bool> initialize() async {
    if (_isInitialized) return true;

    try {
      print('🚀 Initializing Integration Service...');

      // Test Teja API connection
      final tejaConnected = await _tejaApiService.testTejaConnection();
      if (!tejaConnected) {
        print('⚠️ Teja API connection failed - continuing in offline mode');
      }

      // Setup real-time listeners
      _setupProductListener();
      _setupCategoryListener();
      _setupDealListener();

      // Mark as initialized
      _isInitialized = true;

      print('✅ Integration Service initialized successfully');
      print('🔄 Auto-sync: ${_autoSyncEnabled ? "Enabled" : "Disabled"}');
      print('🌐 Teja API: ${tejaConnected ? "Connected" : "Offline"}');

      return true;
    } catch (e) {
      print('❌ Failed to initialize Integration Service: $e');
      return false;
    }
  }

  /// Setup real-time product listener
  void _setupProductListener() {
    _productsSubscription = _firestore
        .collection('products')
        .snapshots()
        .listen(
          (snapshot) {
            for (final change in snapshot.docChanges) {
              _handleProductChange(change);
            }
          },
          onError: (error) {
            print('❌ Product listener error: $error');
          },
        );

    print('👂 Product listener setup complete');
  }

  /// Setup real-time category listener
  void _setupCategoryListener() {
    _categoriesSubscription = _firestore
        .collection('categories')
        .snapshots()
        .listen(
          (snapshot) {
            for (final change in snapshot.docChanges) {
              _handleCategoryChange(change);
            }
          },
          onError: (error) {
            print('❌ Category listener error: $error');
          },
        );

    print('👂 Category listener setup complete');
  }

  /// Setup real-time deal listener
  void _setupDealListener() {
    _dealsSubscription = _firestore
        .collection('products')
        .where('isDealOfTheDay', isEqualTo: true)
        .snapshots()
        .listen(
          (snapshot) {
            _handleDealsChange(snapshot);
          },
          onError: (error) {
            print('❌ Deal listener error: $error');
          },
        );

    print('👂 Deal listener setup complete');
  }

  /// Handle product changes
  void _handleProductChange(DocumentChange change) {
    final productId = change.doc.id;
    final productData = change.doc.data() as Map<String, dynamic>?;

    switch (change.type) {
      case DocumentChangeType.added:
        print('➕ Product added: $productId');
        _scheduleProductSync(productId, 'added', productData);
        break;
      case DocumentChangeType.modified:
        print('✏️ Product modified: $productId');
        _scheduleProductSync(productId, 'modified', productData);
        break;
      case DocumentChangeType.removed:
        print('🗑️ Product removed: $productId');
        _scheduleProductSync(productId, 'removed', null);
        break;
    }
  }

  /// Handle category changes
  void _handleCategoryChange(DocumentChange change) {
    final categoryId = change.doc.id;
    final categoryData = change.doc.data() as Map<String, dynamic>?;

    switch (change.type) {
      case DocumentChangeType.added:
        print('➕ Category added: $categoryId');
        _scheduleCategorySync(categoryId, 'added', categoryData);
        break;
      case DocumentChangeType.modified:
        print('✏️ Category modified: $categoryId');
        _scheduleCategorySync(categoryId, 'modified', categoryData);
        break;
      case DocumentChangeType.removed:
        print('🗑️ Category removed: $categoryId');
        _scheduleCategorySync(categoryId, 'removed', null);
        break;
    }
  }

  /// Handle deals changes
  void _handleDealsChange(QuerySnapshot snapshot) {
    final dealProducts = snapshot.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      data['id'] = doc.id;
      return EnhancedProductModel.fromMap(data);
    }).toList();

    print('🔥 Deal products updated: ${dealProducts.length} active deals');

    if (_autoSyncEnabled) {
      _syncDealsToTeja(dealProducts);
    }
  }

  /// Schedule product sync with debouncing
  void _scheduleProductSync(
    String productId,
    String action,
    Map<String, dynamic>? data,
  ) {
    if (!_autoSyncEnabled) return;

    _pendingSyncProducts.add(productId);

    // Cancel existing timer
    _syncTimer?.cancel();

    // Schedule new sync after debounce delay
    _syncTimer = Timer(_syncDebounceDelay, () {
      _performPendingSyncs();
    });
  }

  /// Schedule category sync with debouncing
  void _scheduleCategorySync(
    String categoryId,
    String action,
    Map<String, dynamic>? data,
  ) {
    if (!_autoSyncEnabled) return;

    _pendingSyncCategories.add(categoryId);

    // Cancel existing timer
    _syncTimer?.cancel();

    // Schedule new sync after debounce delay
    _syncTimer = Timer(_syncDebounceDelay, () {
      _performPendingSyncs();
    });
  }

  /// Perform all pending syncs
  Future<void> _performPendingSyncs() async {
    if (_pendingSyncProducts.isEmpty && _pendingSyncCategories.isEmpty) {
      return;
    }

    print('🔄 Performing pending syncs...');

    // Sync products
    if (_pendingSyncProducts.isNotEmpty) {
      await _syncPendingProducts();
    }

    // Sync categories
    if (_pendingSyncCategories.isNotEmpty) {
      await _syncPendingCategories();
    }

    // Clear pending lists
    _pendingSyncProducts.clear();
    _pendingSyncCategories.clear();

    print('✅ Pending syncs completed');
  }

  /// Sync pending products
  Future<void> _syncPendingProducts() async {
    try {
      final productIds = _pendingSyncProducts.toList();
      print('📤 Syncing ${productIds.length} products to Teja...');

      for (final productId in productIds) {
        try {
          // Get latest product data
          final doc = await _firestore
              .collection('products')
              .doc(productId)
              .get();

          if (doc.exists) {
            final data = doc.data()!;
            data['id'] = doc.id;
            final product = EnhancedProductModel.fromMap(data);

            await _tejaApiService.syncProductToTeja(product);
          } else {
            // Product was deleted
            await _tejaApiService.removeProductFromTeja(productId);
          }
        } catch (e) {
          print('❌ Failed to sync product $productId: $e');
        }
      }
    } catch (e) {
      print('❌ Error syncing pending products: $e');
    }
  }

  /// Sync pending categories
  Future<void> _syncPendingCategories() async {
    try {
      print('📤 Syncing categories to Teja...');
      await _tejaApiService.syncCategoriesToTeja();
    } catch (e) {
      print('❌ Error syncing categories: $e');
    }
  }

  /// Sync deals to Teja
  Future<void> _syncDealsToTeja(List<EnhancedProductModel> deals) async {
    try {
      print('🔥 Syncing ${deals.length} deals to Teja...');
      await _tejaApiService.syncDealsToTeja();
    } catch (e) {
      print('❌ Error syncing deals: $e');
    }
  }

  /// Send webhook notification to Teja application
  Future<void> _sendWebhookNotification(Map<String, dynamic> payload) async {
    try {
      final response = await http
          .post(
            Uri.parse(_tejaWebhookUrl),
            headers: {
              'Content-Type': 'application/json',
              'X-Webhook-Source': 'DailyMilk-Admin',
              'X-Timestamp': DateTime.now().toIso8601String(),
            },
            body: jsonEncode(payload),
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        print('✅ Webhook notification sent successfully');
      } else {
        print('⚠️ Webhook notification failed: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Webhook notification error: $e');
    }
  }

  /// Manual full sync
  Future<Map<String, bool>> performFullSync() async {
    print('🚀 Starting manual full sync...');

    final results = await _tejaApiService.performCompleteSync();

    // Log sync results
    await _logSyncResults(results, 'manual_full_sync');

    return results;
  }

  /// Enable/disable auto-sync
  void setAutoSyncEnabled(bool enabled) {
    _autoSyncEnabled = enabled;
    print('🔄 Auto-sync ${enabled ? "enabled" : "disabled"}');
  }

  /// Get auto-sync status
  bool get isAutoSyncEnabled => _autoSyncEnabled;

  /// Get initialization status
  bool get isInitialized => _isInitialized;

  /// Get sync statistics
  Future<Map<String, dynamic>> getSyncStatistics() async {
    try {
      // Get recent sync logs
      final logsSnapshot = await _firestore
          .collection('sync_logs')
          .orderBy('timestamp', descending: true)
          .limit(10)
          .get();

      final logs = logsSnapshot.docs.map((doc) => doc.data()).toList();

      // Calculate statistics
      int totalSyncs = logs.length;
      int successfulSyncs = logs
          .where((log) => log['success_count'] > 0)
          .length;
      int failedSyncs = logs.where((log) => log['failure_count'] > 0).length;

      final lastSync = logs.isNotEmpty ? logs.first['timestamp'] : null;

      return {
        'total_syncs': totalSyncs,
        'successful_syncs': successfulSyncs,
        'failed_syncs': failedSyncs,
        'success_rate': totalSyncs > 0
            ? (successfulSyncs / totalSyncs * 100).round()
            : 0,
        'last_sync': lastSync,
        'auto_sync_enabled': _autoSyncEnabled,
        'is_initialized': _isInitialized,
      };
    } catch (e) {
      print('❌ Error getting sync statistics: $e');
      return {
        'error': e.toString(),
        'auto_sync_enabled': _autoSyncEnabled,
        'is_initialized': _isInitialized,
      };
    }
  }

  /// Log sync results
  Future<void> _logSyncResults(
    Map<String, dynamic> results,
    String syncType,
  ) async {
    try {
      await _firestore.collection('sync_logs').add({
        'timestamp': FieldValue.serverTimestamp(),
        'sync_type': syncType,
        'results': results,
        'auto_sync_enabled': _autoSyncEnabled,
      });
    } catch (e) {
      print('⚠️ Could not log sync results: $e');
    }
  }

  /// Force sync specific product
  Future<bool> forceSyncProduct(String productId) async {
    try {
      print('🔄 Force syncing product: $productId');

      final doc = await _firestore.collection('products').doc(productId).get();

      if (!doc.exists) {
        print('❌ Product not found: $productId');
        return false;
      }

      final data = doc.data()!;
      data['id'] = doc.id;
      final product = EnhancedProductModel.fromMap(data);

      return await _tejaApiService.syncProductToTeja(product);
    } catch (e) {
      print('❌ Error force syncing product: $e');
      return false;
    }
  }

  /// Force sync deals
  Future<bool> forceSyncDeals() async {
    try {
      print('🔄 Force syncing deals...');
      return await _tejaApiService.syncDealsToTeja();
    } catch (e) {
      print('❌ Error force syncing deals: $e');
      return false;
    }
  }

  /// Test integration connectivity
  Future<Map<String, bool>> testConnectivity() async {
    final results = <String, bool>{};

    // Test Firestore
    try {
      await _firestore.collection('test').limit(1).get();
      results['firestore'] = true;
      print('✅ Firestore connectivity: OK');
    } catch (e) {
      results['firestore'] = false;
      print('❌ Firestore connectivity: FAILED - $e');
    }

    // Test Teja API
    results['teja_api'] = await _tejaApiService.testTejaConnection();

    // Test Cloudinary
    try {
      // Simple connectivity test
      final response = await http
          .get(
            Uri.parse(
              'https://res.cloudinary.com/${CloudinaryConfig.cloudName}/image/list.json',
            ),
          )
          .timeout(const Duration(seconds: 5));

      results['cloudinary'] = response.statusCode < 500;
      print(
        '✅ Cloudinary connectivity: ${(results['cloudinary'] == true) ? "OK" : "FAILED"}',
      );
    } catch (e) {
      results['cloudinary'] = false;
      print('❌ Cloudinary connectivity: FAILED - $e');
    }

    return results;
  }

  /// Cleanup and dispose
  void dispose() {
    print('🧹 Disposing Integration Service...');

    _syncTimer?.cancel();
    _productsSubscription?.cancel();
    _categoriesSubscription?.cancel();
    _dealsSubscription?.cancel();

    _pendingSyncProducts.clear();
    _pendingSyncCategories.clear();

    _isInitialized = false;

    print('✅ Integration Service disposed');
  }

  /// Get connection health status
  Future<Map<String, dynamic>> getHealthStatus() async {
    final connectivity = await testConnectivity();
    final statistics = await getSyncStatistics();

    final overallHealth = connectivity.values.every((connected) => connected == true);

    return {
      'overall_health': overallHealth,
      'connectivity': connectivity,
      'statistics': statistics,
      'services': {
        'integration_service': _isInitialized,
        'auto_sync': _autoSyncEnabled,
        'teja_api': connectivity['teja_api'] ?? false,
        'firestore': connectivity['firestore'] ?? false,
        'cloudinary': connectivity['cloudinary'] ?? false,
      },
      'timestamp': DateTime.now().toIso8601String(),
    };
  }

  /// Reset sync status for all products
  Future<void> resetSyncStatus() async {
    try {
      print('🔄 Resetting sync status for all products...');

      final batch = _firestore.batch();
      final snapshot = await _firestore.collection('products').get();

      for (final doc in snapshot.docs) {
        batch.update(doc.reference, {
          'sync_status': null,
          'last_sync_attempt': null,
          'sync_error': null,
        });
      }

      await batch.commit();
      print('✅ Sync status reset for ${snapshot.docs.length} products');
    } catch (e) {
      print('❌ Error resetting sync status: $e');
    }
  }
}
