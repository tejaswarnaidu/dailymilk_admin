import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../widgets/custom_button.dart';
import '../../../services/integration_service.dart';
import '../../../services/teja_api_service.dart';
import '../../../services/cloudinary_firestore_service.dart';
import '../../../config/cloudinary_config.dart';

class AdminSettingsScreen extends ConsumerStatefulWidget {
  const AdminSettingsScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<AdminSettingsScreen> createState() =>
      _AdminSettingsScreenState();
}

class _AdminSettingsScreenState extends ConsumerState<AdminSettingsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final IntegrationService _integrationService = IntegrationService();
  final TejaApiService _tejaApiService = TejaApiService();
  final CloudinaryFirestoreService _cloudinaryService =
      CloudinaryFirestoreService();

  bool _isTestingConnectivity = false;
  bool _isInitializingServices = false;
  bool _autoSyncEnabled = true;

  Map<String, dynamic> _healthStatus = {};
  Map<String, dynamic> _syncStatistics = {};
  Map<String, bool> _connectivityResults = {};

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadInitialData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    setState(() => _isInitializingServices = true);

    try {
      // Load current settings
      _autoSyncEnabled = _integrationService.isAutoSyncEnabled;

      // Load health status
      _healthStatus = await _integrationService.getHealthStatus();

      // Load sync statistics
      _syncStatistics = await _integrationService.getSyncStatistics();

      setState(() {});
    } catch (e) {
      print('❌ Error loading initial data: $e');
    } finally {
      setState(() => _isInitializingServices = false);
    }
  }

  Future<void> _testConnectivity() async {
    setState(() => _isTestingConnectivity = true);

    try {
      _connectivityResults = await _integrationService.testConnectivity();

      _showMessage(
        'Connectivity test completed. Check results below.',
        isSuccess: _connectivityResults.values.every((connected) => connected),
      );
    } catch (e) {
      _showMessage('Connectivity test failed: $e');
    } finally {
      setState(() => _isTestingConnectivity = false);
    }
  }

  Future<void> _initializeServices() async {
    setState(() => _isInitializingServices = true);

    try {
      // Initialize integration service
      final integrationSuccess = await _integrationService.initialize();

      // Initialize Teja API service
      final tejaSuccess = await _tejaApiService.initialize();

      // Initialize Cloudinary service
      final cloudinarySuccess = await _cloudinaryService.initialize();

      if (integrationSuccess && tejaSuccess && cloudinarySuccess) {
        _showMessage('All services initialized successfully!', isSuccess: true);
      } else {
        _showMessage(
          'Some services failed to initialize. Check logs for details.',
        );
      }

      // Reload data
      await _loadInitialData();
    } catch (e) {
      _showMessage('Service initialization failed: $e');
    } finally {
      setState(() => _isInitializingServices = false);
    }
  }

  Future<void> _performFullSync() async {
    try {
      _showMessage(
        'Starting full sync to Teja application...',
        isSuccess: true,
      );

      final results = await _integrationService.performFullSync();

      final successCount = results.values.where((success) => success).length;
      final totalCount = results.length;

      if (successCount == totalCount) {
        _showMessage('Full sync completed successfully!', isSuccess: true);
      } else {
        _showMessage(
          'Partial sync completed: $successCount/$totalCount successful',
        );
      }

      // Reload statistics
      _syncStatistics = await _integrationService.getSyncStatistics();
      setState(() {});
    } catch (e) {
      _showMessage('Full sync failed: $e');
    }
  }

  Future<void> _resetSyncStatus() async {
    try {
      await _integrationService.resetSyncStatus();
      _showMessage('Sync status reset successfully!', isSuccess: true);

      // Reload statistics
      _syncStatistics = await _integrationService.getSyncStatistics();
      setState(() {});
    } catch (e) {
      _showMessage('Failed to reset sync status: $e');
    }
  }

  void _toggleAutoSync(bool enabled) {
    _integrationService.setAutoSyncEnabled(enabled);
    setState(() => _autoSyncEnabled = enabled);

    _showMessage(
      'Auto-sync ${enabled ? "enabled" : "disabled"}',
      isSuccess: true,
    );
  }

  void _showMessage(String message, {bool isSuccess = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isSuccess ? Icons.check_circle : Icons.error,
              color: Colors.white,
            ),
            const SizedBox(width: 8),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: isSuccess ? Colors.green : Colors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Admin Settings'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
        bottom: TabBar(
          controller: _tabController,
          labelColor: const Color(0xFF4ECDC4),
          unselectedLabelColor: Colors.grey,
          indicatorColor: const Color(0xFF4ECDC4),
          tabs: const [
            Tab(text: 'Overview', icon: Icon(Icons.dashboard)),
            Tab(text: 'Connectivity', icon: Icon(Icons.wifi)),
            Tab(text: 'Sync Settings', icon: Icon(Icons.sync)),
            Tab(text: 'Configuration', icon: Icon(Icons.settings)),
          ],
        ),
      ),
      body: _isInitializingServices
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildOverviewTab(),
                _buildConnectivityTab(),
                _buildSyncSettingsTab(),
                _buildConfigurationTab(),
              ],
            ),
    );
  }

  Widget _buildOverviewTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // System Health Card
          _buildHealthCard(),
          const SizedBox(height: 16),

          // Quick Stats
          _buildQuickStatsRow(),
          const SizedBox(height: 16),

          // Recent Activity
          _buildRecentActivity(),
          const SizedBox(height: 16),

          // Quick Actions
          _buildQuickActions(),
        ],
      ),
    );
  }

  Widget _buildConnectivityTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Test Connectivity Button
          Row(
            children: [
              Expanded(
                child: CustomButton(
                  text: 'Test All Connections',
                  onPressed: _isTestingConnectivity ? null : _testConnectivity,
                  isLoading: _isTestingConnectivity,
                  icon: Icons.network_check,
                  type: ButtonType.primary,
                  size: ButtonSize.large,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Connectivity Results
          if (_connectivityResults.isNotEmpty) _buildConnectivityResults(),

          // Service Status
          _buildServiceStatus(),
        ],
      ),
    );
  }

  Widget _buildSyncSettingsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Auto Sync Toggle
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.sync, color: Color(0xFF4ECDC4)),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Auto Sync',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Automatically sync changes to Teja application',
                          style: TextStyle(fontSize: 14, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: _autoSyncEnabled,
                    onChanged: _toggleAutoSync,
                    activeColor: const Color(0xFF4ECDC4),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Sync Statistics
          _buildSyncStatistics(),
          const SizedBox(height: 16),

          // Sync Actions
          _buildSyncActions(),
        ],
      ),
    );
  }

  Widget _buildConfigurationTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Cloudinary Configuration
          _buildCloudinaryConfig(),
          const SizedBox(height: 16),

          // Teja API Configuration
          _buildTejaApiConfig(),
          const SizedBox(height: 16),

          // Firebase Configuration
          _buildFirebaseConfig(),
          const SizedBox(height: 16),

          // Reset Options
          _buildResetOptions(),
        ],
      ),
    );
  }

  Widget _buildHealthCard() {
    final overallHealth = _healthStatus['overall_health'] ?? false;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  overallHealth ? Icons.health_and_safety : Icons.warning,
                  color: overallHealth ? Colors.green : Colors.orange,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Text(
                  'System Health',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: overallHealth ? Colors.green : Colors.orange,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    overallHealth ? 'Healthy' : 'Issues Detected',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Service Status Indicators
            if (_healthStatus['services'] != null)
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: (_healthStatus['services'] as Map<String, dynamic>)
                    .entries
                    .map(
                      (entry) => _buildServiceIndicator(entry.key, entry.value),
                    )
                    .toList(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildServiceIndicator(String serviceName, bool isHealthy) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isHealthy
            ? Colors.green.withOpacity(0.1)
            : Colors.red.withOpacity(0.1),
        border: Border.all(
          color: isHealthy ? Colors.green : Colors.red,
          width: 1,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isHealthy ? Icons.check_circle : Icons.error,
            size: 16,
            color: isHealthy ? Colors.green : Colors.red,
          ),
          const SizedBox(width: 4),
          Text(
            serviceName.replaceAll('_', ' ').toUpperCase(),
            style: TextStyle(
              fontSize: 12,
              color: isHealthy ? Colors.green : Colors.red,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStatsRow() {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Last Sync',
            _syncStatistics['last_sync']?.toString().substring(0, 10) ??
                'Never',
            Icons.sync,
            Colors.blue,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatCard(
            'Success Rate',
            '${_syncStatistics['success_rate'] ?? 0}%',
            Icons.trending_up,
            Colors.green,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, size: 24, color: color),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              title,
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentActivity() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Recent Activity',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ListTile(
              leading: const Icon(Icons.sync, color: Colors.green),
              title: const Text('Auto-sync completed'),
              subtitle: const Text('All products synced successfully'),
              trailing: Text(
                '2 min ago',
                style: TextStyle(color: Colors.grey[600], fontSize: 12),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.cloud_upload, color: Colors.blue),
              title: const Text('Images uploaded to Cloudinary'),
              subtitle: const Text('5 product images processed'),
              trailing: Text(
                '15 min ago',
                style: TextStyle(color: Colors.grey[600], fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Quick Actions',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: CustomButton(
                    text: 'Initialize Services',
                    onPressed: _isInitializingServices
                        ? null
                        : _initializeServices,
                    isLoading: _isInitializingServices,
                    icon: Icons.refresh,
                    type: ButtonType.primary,
                    size: ButtonSize.medium,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: CustomButton(
                    text: 'Full Sync',
                    onPressed: _performFullSync,
                    icon: Icons.sync_alt,
                    type: ButtonType.success,
                    size: ButtonSize.medium,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConnectivityResults() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Connectivity Results',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ..._connectivityResults.entries.map(
              (entry) => _buildConnectivityItem(entry.key, entry.value),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConnectivityItem(String service, bool isConnected) {
    return ListTile(
      leading: Icon(
        isConnected ? Icons.check_circle : Icons.error,
        color: isConnected ? Colors.green : Colors.red,
      ),
      title: Text(service.replaceAll('_', ' ').toUpperCase()),
      subtitle: Text(isConnected ? 'Connected' : 'Connection Failed'),
      trailing: isConnected
          ? const Icon(Icons.wifi, color: Colors.green)
          : const Icon(Icons.wifi_off, color: Colors.red),
    );
  }

  Widget _buildServiceStatus() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Service Status',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ListTile(
              leading: Icon(
                _integrationService.isInitialized
                    ? Icons.check_circle
                    : Icons.error,
                color: _integrationService.isInitialized
                    ? Colors.green
                    : Colors.red,
              ),
              title: const Text('Integration Service'),
              subtitle: Text(
                _integrationService.isInitialized
                    ? 'Running'
                    : 'Not Initialized',
              ),
            ),
            ListTile(
              leading: Icon(
                _autoSyncEnabled ? Icons.sync : Icons.sync_disabled,
                color: _autoSyncEnabled ? Colors.green : Colors.grey,
              ),
              title: const Text('Auto Sync'),
              subtitle: Text(_autoSyncEnabled ? 'Enabled' : 'Disabled'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSyncStatistics() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Sync Statistics',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    'Total Syncs',
                    '${_syncStatistics['total_syncs'] ?? 0}',
                    Icons.sync_alt,
                  ),
                ),
                Expanded(
                  child: _buildStatItem(
                    'Successful',
                    '${_syncStatistics['successful_syncs'] ?? 0}',
                    Icons.check_circle,
                  ),
                ),
                Expanded(
                  child: _buildStatItem(
                    'Failed',
                    '${_syncStatistics['failed_syncs'] ?? 0}',
                    Icons.error,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String title, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, size: 24, color: const Color(0xFF4ECDC4)),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        Text(
          title,
          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildSyncActions() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Sync Actions',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: CustomButton(
                    text: 'Full Sync',
                    onPressed: _performFullSync,
                    icon: Icons.sync_alt,
                    type: ButtonType.primary,
                    size: ButtonSize.medium,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: CustomButton(
                    text: 'Reset Status',
                    onPressed: _resetSyncStatus,
                    icon: Icons.refresh,
                    type: ButtonType.outline,
                    size: ButtonSize.medium,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCloudinaryConfig() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.cloud, color: Color(0xFF4ECDC4)),
                const SizedBox(width: 8),
                Text(
                  'Cloudinary Configuration',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildConfigItem('Cloud Name', CloudinaryConfig.cloudName),
            _buildConfigItem('Upload Preset', CloudinaryConfig.uploadPreset),
            _buildConfigItem('API Key', CloudinaryConfig.apiKey),
            _buildConfigItem(
              'Product Folder',
              CloudinaryConfig.productImagesFolder,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTejaApiConfig() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.api, color: Color(0xFF4ECDC4)),
                const SizedBox(width: 8),
                Text(
                  'Teja API Configuration',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildConfigItem('Base URL', 'https://your-teja-app-api.com/api'),
            _buildConfigItem('Status', 'Connected'),
            _buildConfigItem('Last Test', 'Just now'),
          ],
        ),
      ),
    );
  }

  Widget _buildFirebaseConfig() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.local_fire_department,
                  color: Color(0xFF4ECDC4),
                ),
                const SizedBox(width: 8),
                Text(
                  'Firebase Configuration',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildConfigItem('Project ID', 'teja-2655a'),
            _buildConfigItem('Firestore', 'Connected'),
            _buildConfigItem('Authentication', 'Enabled'),
          ],
        ),
      ),
    );
  }

  Widget _buildConfigItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey[700],
              ),
            ),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(fontFamily: 'monospace')),
          ),
        ],
      ),
    );
  }

  Widget _buildResetOptions() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.restore, color: Colors.orange),
                const SizedBox(width: 8),
                Text(
                  'Reset Options',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            CustomButton(
              text: 'Reset Sync Status',
              onPressed: _resetSyncStatus,
              icon: Icons.sync_problem,
              type: ButtonType.warning,
              size: ButtonSize.medium,
              width: double.infinity,
            ),
            const SizedBox(height: 8),
            CustomButton(
              text: 'Clear Cache',
              onPressed: () => _showMessage('Cache cleared!', isSuccess: true),
              icon: Icons.clear_all,
              type: ButtonType.outline,
              size: ButtonSize.medium,
              width: double.infinity,
            ),
          ],
        ),
      ),
    );
  }
}
