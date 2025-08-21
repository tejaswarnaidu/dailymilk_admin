import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../features/category/provider/category_provider.dart';
import '../features/subcategory/provider/subcategory_provider.dart';
import '../features/category/model/category_model.dart';

class BulkDataImportScreen extends StatefulWidget {
  const BulkDataImportScreen({super.key});

  @override
  State<BulkDataImportScreen> createState() => _BulkDataImportScreenState();
}

class _BulkDataImportScreenState extends State<BulkDataImportScreen> {
  bool _isImporting = false;
  List<String> _importLogs = [];
  String? _currentTask;

  // Define the data structure
  final Map<String, List<String>> _categoriesAndSubcategories = {
    'Dairy Products': ['Paneer', 'Cheese'],
    'Daily Needs': ['Eggs', 'Mineral water', 'Buns & Pav'],
    'Fresh Fruits': ['Exotics', 'Fruits'],
    'Fresh Vegetables': ['Exotic Vegetables', 'Vegetables'], // Adding missing subcategories
  };

  void _addLog(String message) {
    setState(() {
      _importLogs.add(message);
    });
    print(message);
  }

  void _setCurrentTask(String task) {
    setState(() {
      _currentTask = task;
    });
  }

  Future<void> _startBulkImport() async {
    setState(() {
      _isImporting = true;
      _importLogs.clear();
      _currentTask = null;
    });

    try {
      final categoryProvider = Provider.of<CategoryProvider>(context, listen: false);
      final subcategoryProvider = Provider.of<SubcategoryProvider>(context, listen: false);

      _addLog('🚀 Starting bulk import...');
      _addLog('📊 Categories to add: ${_categoriesAndSubcategories.keys.length}');

      // Get existing categories to avoid duplicates
      final existingCategories = <String, String>{}; // name -> id mapping
      
      await for (final categories in categoryProvider.categoriesStream.take(1)) {
        for (final category in categories) {
          existingCategories[category.name] = category.id;
        }
        break;
      }

      _addLog('📋 Found ${existingCategories.length} existing categories');

      // Add categories and subcategories
      for (final entry in _categoriesAndSubcategories.entries) {
        final categoryName = entry.key;
        final subcategoryNames = entry.value;

        _setCurrentTask('Adding category: $categoryName');
        _addLog('');
        _addLog('📂 Processing category: $categoryName');

        String? categoryId;
        if (existingCategories.containsKey(categoryName)) {
          categoryId = existingCategories[categoryName]!;
          _addLog('✅ Category "$categoryName" already exists (ID: $categoryId)');
        } else {
          _addLog('➕ Adding new category: $categoryName');
          final success = await categoryProvider.addCategory(
            name: categoryName,
            status: 'Publish',
            imageBytes: null, // No image for bulk import
          );

          if (success) {
            // Get the newly created category ID
            await for (final categories in categoryProvider.categoriesStream.take(1)) {
              final newCategory = categories.firstWhere(
                (cat) => cat.name == categoryName,
                orElse: () => CategoryModel(id: '', name: '', status: ''),
              );
              if (newCategory.id.isNotEmpty) {
                categoryId = newCategory.id;
                existingCategories[categoryName] = categoryId;
                _addLog('✅ Category "$categoryName" added successfully (ID: $categoryId)');
                break;
              }
            }
          } else {
            _addLog('❌ Failed to add category: $categoryName');
            continue;
          }
        }

        // Only add subcategories if we have a valid category ID
        if (categoryId != null && categoryId.isNotEmpty) {
          // Add subcategories
          for (final subcategoryName in subcategoryNames) {
            _setCurrentTask('Adding subcategory: $subcategoryName');
            _addLog('  📂 Adding subcategory: $subcategoryName');

            final success = await subcategoryProvider.addSubcategory(
              name: subcategoryName,
              categoryId: categoryId,
              categoryName: categoryName,
              status: 'Publish',
              imageBytes: null, // No image for bulk import
            );

            if (success) {
              _addLog('  ✅ Subcategory "$subcategoryName" added successfully');
            } else {
              _addLog('  ❌ Failed to add subcategory: $subcategoryName');
            }

            // Small delay to avoid overwhelming Firestore
            await Future.delayed(const Duration(milliseconds: 500));
          }
        } else {
          _addLog('⚠️ Skipping subcategories for "$categoryName" - no valid category ID');
        }
      }

      _addLog('');
      _addLog('🎉 Bulk import completed!');
      _setCurrentTask('Import completed successfully!');

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Bulk import completed successfully!'),
          backgroundColor: Colors.green,
        ),
      );

    } catch (e) {
      _addLog('❌ Bulk import failed: $e');
      _setCurrentTask('Import failed');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Import failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isImporting = false;
        _currentTask = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bulk Data Import'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            const Text(
              'Add Categories & Subcategories',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2D3748),
              ),
            ),
            const SizedBox(height: 16),
            
            // Data Preview
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue[200]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '📋 Data to be imported:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  ..._categoriesAndSubcategories.entries.map((entry) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text('• ${entry.key}: ${entry.value.join(', ')}'),
                  )),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Import Button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _isImporting ? null : _startBulkImport,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4ECDC4),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: _isImporting
                    ? const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          ),
                          SizedBox(width: 12),
                          Text('Importing...'),
                        ],
                      )
                    : const Text(
                        'Start Import',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 16),

            // Current Task
            if (_currentTask != null) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange[200]!),
                ),
                child: Row(
                  children: [
                    const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.orange),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _currentTask!,
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Import Logs
            if (_importLogs.isNotEmpty) ...[
              const Text(
                'Import Logs:',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: ListView.builder(
                    itemCount: _importLogs.length,
                    itemBuilder: (context, index) {
                      final log = _importLogs[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          log,
                          style: TextStyle(
                            fontSize: 12,
                            fontFamily: 'monospace',
                            color: log.startsWith('❌') ? Colors.red : 
                                   log.startsWith('✅') ? Colors.green :
                                   log.startsWith('🎉') ? Colors.blue :
                                   Colors.black87,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}