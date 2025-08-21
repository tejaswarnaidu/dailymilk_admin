import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../model/subcategory_model.dart';
import '../provider/subcategory_provider.dart';
import '../view/add_subcategory_screen.dart';

class ListSubcategoryScreen extends StatefulWidget {
  const ListSubcategoryScreen({super.key});

  @override
  State<ListSubcategoryScreen> createState() => _ListSubcategoryScreenState();
}

class _ListSubcategoryScreenState extends State<ListSubcategoryScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  int _entriesPerPage = 10;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _navigateToAddSubcategory([SubcategoryModel? subcategory]) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddSubcategoryScreen(subcategoryToEdit: subcategory),
      ),
    );
    if (result == true) {
      // Refresh handled automatically by StreamBuilder
      print('✅ Returning from Add/Edit Subcategory screen - data will refresh automatically');
    }
  }

  void _deleteSubcategory(SubcategoryModel subcategory) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Subcategory'),
        content: Text('Are you sure you want to delete "${subcategory.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final provider = Provider.of<SubcategoryProvider>(context, listen: false);
              final success = await provider.deleteSubcategory(subcategory.id);
              if (success) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Subcategory deleted successfully'), backgroundColor: Colors.green),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(provider.error ?? 'Failed to delete subcategory'), backgroundColor: Colors.red),
                );
              }
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _toggleStatus(SubcategoryModel subcategory) async {
    final provider = Provider.of<SubcategoryProvider>(context, listen: false);
    final newStatus = subcategory.status == 'Publish' ? 'Unpublish' : 'Publish';
    final success = await provider.toggleSubcategoryStatus(subcategory.id, newStatus);
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Subcategory status updated to $newStatus'), backgroundColor: Colors.green),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(provider.error ?? 'Failed to update status'), backgroundColor: Colors.red),
      );
    }
  }

  List<SubcategoryModel> _filterSubcategories(List<SubcategoryModel> subcategories) {
    if (_searchQuery.isEmpty) return subcategories;
    return subcategories.where((subcategory) {
      return subcategory.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
             subcategory.categoryName.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Subcategory Management'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with breadcrumb and add button
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'DailyMilk',
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        TextButton(
                          onPressed: () => Navigator.pushReplacementNamed(context, '/home'),
                          child: const Text('Home', style: TextStyle(color: Colors.grey)),
                        ),
                        const Icon(Icons.chevron_right, color: Colors.grey, size: 16),
                        const SizedBox(width: 8),
                        const Text(
                          'List Subcategory',
                          style: TextStyle(color: Colors.black, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ],
                ),
                ElevatedButton.icon(
                  onPressed: () => _navigateToAddSubcategory(),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Add Subcategory'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4ECDC4),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Controls row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Entries per page
                Row(
                  children: [
                    const Text('Show'),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<int>(
                          value: _entriesPerPage,
                          items: [10, 25, 50, 100].map((int value) {
                            return DropdownMenuItem<int>(
                              value: value,
                              child: Text(value.toString()),
                            );
                          }).toList(),
                          onChanged: (val) => setState(() => _entriesPerPage = val!),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text('entries'),
                  ],
                ),
                // Search
                Row(
                  children: [
                    const Text('Search:'),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 200,
                      child: TextField(
                        controller: _searchController,
                        decoration: const InputDecoration(
                          hintText: 'Search subcategories...',
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          isDense: true,
                        ),
                        onChanged: (value) => setState(() => _searchQuery = value),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Data table
            Expanded(
              child: StreamBuilder<List<SubcategoryModel>>(
                stream: Provider.of<SubcategoryProvider>(context, listen: false).subcategoriesStream,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.error, size: 64, color: Colors.red),
                          const SizedBox(height: 16),
                          Text('Error: ${snapshot.error}'),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () => setState(() {}), // Trigger rebuild
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    );
                  }

                  final allSubcategories = snapshot.data ?? [];
                  final filteredSubcategories = _filterSubcategories(allSubcategories);

                  if (filteredSubcategories.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.folder_open, size: 64, color: Colors.grey),
                          const SizedBox(height: 16),
                          Text(
                            _searchQuery.isNotEmpty 
                                ? 'No subcategories found matching "$_searchQuery"'
                                : 'No subcategories available',
                            style: const TextStyle(fontSize: 16, color: Colors.grey),
                          ),
                          const SizedBox(height: 16),
                          if (_searchQuery.isEmpty)
                            ElevatedButton.icon(
                              onPressed: () => _navigateToAddSubcategory(),
                              icon: const Icon(Icons.add),
                              label: const Text('Add First Subcategory'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF4ECDC4),
                                foregroundColor: Colors.white,
                              ),
                            ),
                        ],
                      ),
                    );
                  }

                  return Card(
                    elevation: 2,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        headingRowColor: MaterialStateProperty.all(Colors.grey[50]),
                        columns: const [
                          DataColumn(label: Text('Sr No.', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('Category Name', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('Subcategory Name', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('Subcategory Status', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('Action', style: TextStyle(fontWeight: FontWeight.bold))),
                        ],
                        rows: filteredSubcategories.take(_entriesPerPage).toList().asMap().entries.map((entry) {
                          final index = entry.key;
                          final subcategory = entry.value;
                          return DataRow(
                            cells: [
                              DataCell(Text((index + 1).toString())),
                              DataCell(Text(subcategory.categoryName)),
                              DataCell(Text(subcategory.name)),
                              DataCell(
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: subcategory.status == 'Publish' ? Colors.green : Colors.orange,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    subcategory.status,
                                    style: const TextStyle(color: Colors.white, fontSize: 12),
                                  ),
                                ),
                              ),
                              DataCell(
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      onPressed: () => _navigateToAddSubcategory(subcategory),
                                      icon: const Icon(Icons.edit, color: Color(0xFF17A2B8)),
                                      tooltip: 'Edit Subcategory',
                                    ),
                                    IconButton(
                                      onPressed: () => _deleteSubcategory(subcategory),
                                      icon: const Icon(Icons.delete, color: Colors.red),
                                      tooltip: 'Delete Subcategory',
                                    ),
                                    Switch(
                                      value: subcategory.status == 'Publish',
                                      onChanged: (_) => _toggleStatus(subcategory),
                                      activeColor: Colors.green,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
