import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../model/category_model.dart';
import '../provider/category_provider.dart';
import 'add_category_screen.dart';

class ListCategoryScreen extends StatefulWidget {
  const ListCategoryScreen({Key? key}) : super(key: key);

  @override
  State<ListCategoryScreen> createState() => _ListCategoryScreenState();
}

class _ListCategoryScreenState extends State<ListCategoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<CategoryModel> filteredCategories = [];
  int _entriesPerPage = 10;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_filterCategories);
  }

  void _filterCategories() {
    setState(() {
      // Filtering will be handled in the build method based on the stream
    });
  }

  List<CategoryModel> _getFilteredCategories(List<CategoryModel> categories) {
    final query = _searchController.text.toLowerCase();
    if (query.isEmpty) {
      return categories;
    }
    return categories.where((cat) {
      return cat.name.toLowerCase().contains(query) ||
          cat.status.toLowerCase().contains(query);
    }).toList();
  }

  void onDelete(String id, String name) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Delete'),
        content: Text('Are you sure you want to delete "$name"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false), 
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true), 
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final categoryProvider = Provider.of<CategoryProvider>(context, listen: false);
      final success = await categoryProvider.deleteCategory(id);
      
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Category deleted successfully'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(categoryProvider.error ?? 'Failed to delete category'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void onEdit(CategoryModel category) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AddCategoryScreen(categoryToEdit: category),
      ),
    );

    if (result == true) {
      // Category was updated, no need to manually refresh as we're using StreamBuilder
    }
  }

  void onAddNew() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const AddCategoryScreen()),
    );

    if (result == true) {
      // Category was added, no need to manually refresh as we're using StreamBuilder
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Categories'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Card(
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header with breadcrumb and Add button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Home',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                          Icon(Icons.chevron_right, color: Colors.grey[600], size: 16),
                          Text(
                            'List Category',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ],
                      ),
                      ElevatedButton.icon(
                        onPressed: onAddNew,
                        icon: const Icon(Icons.add),
                        label: const Text('Add Category'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF4ECDC4),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  
                  // Controls row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Show entries dropdown
                      Row(
                        children: [
                          const Text('Show'),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey[300]!),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: DropdownButton<int>(
                              value: _entriesPerPage,
                              underline: Container(),
                              items: [10, 25, 50, 100].map((value) {
                                return DropdownMenuItem<int>(
                                  value: value,
                                  child: Text(value.toString()),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  _entriesPerPage = value!;
                                });
                              },
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Text('entries'),
                        ],
                      ),
                      
                      // Search field
                      SizedBox(
                        width: 250,
                        child: TextField(
                          controller: _searchController,
                          decoration: InputDecoration(
                            hintText: 'Search...',
                            prefixIcon: const Icon(Icons.search),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(4),
                            ),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  
                  // Data table
                  Expanded(
                    child: StreamBuilder<List<CategoryModel>>(
                      stream: Provider.of<CategoryProvider>(context, listen: false).categoriesStream,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const Center(child: CircularProgressIndicator());
                        }
                        
                        if (snapshot.hasError) {
                          return Center(
                            child: Text('Error: ${snapshot.error}'),
                          );
                        }
                        
                        final categories = snapshot.data ?? [];
                        final filtered = _getFilteredCategories(categories);
                        
                        if (filtered.isEmpty) {
                          return const Center(
                            child: Text('No categories found'),
                          );
                        }
                        
                        return SingleChildScrollView(
                          child: Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey[300]!),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: DataTable(
                              headingRowColor: WidgetStateProperty.all(Colors.grey[100]),
                              columns: const [
                                DataColumn(
                                  label: Text(
                                    'Sr No',
                                    style: TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                ),
                                DataColumn(
                                  label: Text(
                                    'Category Name',
                                    style: TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                ),
                                DataColumn(
                                  label: Text(
                                    'Category Status',
                                    style: TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                ),
                                DataColumn(
                                  label: Text(
                                    'Action',
                                    style: TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ],
                              rows: filtered.take(_entriesPerPage).toList().asMap().entries.map((entry) {
                                final index = entry.key;
                                final category = entry.value;
                                return DataRow(
                                  cells: [
                                    DataCell(Text('${index + 1}')),
                                    DataCell(Text(category.name)),
                                    DataCell(
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: category.status == 'Publish' 
                                              ? Colors.green 
                                              : Colors.red,
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: Text(
                                          category.status,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ),
                                    DataCell(
                                      Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: BoxDecoration(
                                          color: Colors.blue,
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: IconButton(
                                          icon: const Icon(Icons.edit, color: Colors.white, size: 16),
                                          onPressed: () => onEdit(category),
                                          padding: EdgeInsets.zero,
                                          constraints: const BoxConstraints(
                                            minWidth: 32,
                                            minHeight: 32,
                                          ),
                                        ),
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
                  
                  // Footer with pagination info
                  const SizedBox(height: 16),
                  StreamBuilder<List<CategoryModel>>(
                    stream: Provider.of<CategoryProvider>(context, listen: false).categoriesStream,
                    builder: (context, snapshot) {
                      final categories = snapshot.data ?? [];
                      final filtered = _getFilteredCategories(categories);
                      final showing = filtered.length > _entriesPerPage ? _entriesPerPage : filtered.length;
                      
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Showing 1 to $showing of ${filtered.length} entries',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                          Row(
                            children: [
                              TextButton(
                                onPressed: null, // Implement pagination if needed
                                child: Text('Previous', style: TextStyle(color: Colors.grey[600])),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF4ECDC4),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Text(
                                  '1',
                                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                ),
                              ),
                              TextButton(
                                onPressed: null, // Implement pagination if needed
                                child: Text('Next', style: TextStyle(color: Colors.grey[600])),
                              ),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
