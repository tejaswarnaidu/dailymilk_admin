import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:provider/provider.dart' as provider;

import '../../../services/cloudinary_service.dart';
import '../../../widgets/custom_button.dart';
import '../model/product_model.dart';
import '../provider/product_repository_provider.dart';
import '../../category/provider/category_provider.dart';
import '../../category/model/category_model.dart';
import '../../subcategory/provider/subcategory_provider.dart';
import '../../subcategory/model/subcategory_model.dart';

class AddProductScreen extends ConsumerStatefulWidget {
  final ProductModel? productToEdit;

  const AddProductScreen({super.key, this.productToEdit});

  @override
  ConsumerState<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends ConsumerState<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  Uint8List? _imageBytes;
  String? _imageName;

  // Dropdown selections
  String _selectedStatus = 'Available';
  String _selectedCategory = '';
  String _selectedSubcategory = '';
  String _selectedCategoryId =
      ''; // Track category ID for subcategory filtering

  // Cities available to select
  final List<String> _allCities = [
    'New York',
    'Los Angeles',
    'Chicago',
    'Houston',
    'Phoenix',
  ];
  final List<String> _selectedCities = [];

  Future<void> _pickImage() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: false,
      );

      if (result != null && result.files.single.bytes != null) {
        setState(() {
          _imageBytes = result.files.single.bytes!;
          _imageName = result.files.single.name;
        });
      } else {
        print('⚠️ No image selected or file has no bytes');
      }
    } catch (e) {
      print('❌ Error picking image: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error picking image: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      // Show loading indicator
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Adding product...')));
      }

      final repo = ref.read(productRepositoryProvider);

      final product = ProductModel(
        id: DateTime.now().millisecondsSinceEpoch
            .toString(), // Generate unique ID
        name: _nameController.text.trim(),
        price: double.tryParse(_priceController.text.trim()) ?? 0.0,
        description: _descriptionController.text.trim(),
        productStatus: _selectedStatus,
        cities: _selectedCities,
        category: _selectedCategory,
        subcategory: _selectedSubcategory,
        imageUrl: '', // Will be set by repository method
      );

      // Use the new method that handles Cloudinary upload
      await repo.addProductWithImage(product, _imageBytes);

      if (!mounted) return;
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white),
              SizedBox(width: 8),
              Text('✅ Product added successfully with Cloudinary image!'),
            ],
          ),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error, color: Colors.white),
              const SizedBox(width: 8),
              Expanded(child: Text('❌ Error adding product: $e')),
            ],
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          widget.productToEdit != null ? 'Edit Product' : 'Add Product',
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      spreadRadius: 0,
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFF4ECDC4).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.add_shopping_cart,
                            color: Color(0xFF4ECDC4),
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.productToEdit != null
                                  ? 'Edit Product'
                                  : 'Add New Product',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF2D3748),
                              ),
                            ),
                            Text(
                              widget.productToEdit != null
                                  ? 'Update product information'
                                  : 'Fill in the details below to add a new product',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (val) => val == null || val.isEmpty
                    ? 'Please enter product name'
                    : null,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _priceController,
                decoration: const InputDecoration(labelText: 'Price'),
                keyboardType: TextInputType.number,
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Please enter price';
                  if (double.tryParse(val) == null)
                    return 'Please enter a valid number';
                  return null;
                },
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Description'),
                maxLines: 3,
              ),
              const SizedBox(height: 16),

              // Status dropdown
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Status'),
                value: _selectedStatus,
                items: const [
                  DropdownMenuItem(
                    value: 'Available',
                    child: Text('Available'),
                  ),
                  DropdownMenuItem(
                    value: 'Unavailable',
                    child: Text('Unavailable'),
                  ),
                ],
                onChanged: (val) =>
                    setState(() => _selectedStatus = val ?? 'Available'),
              ),

              const SizedBox(height: 16),

              // Category dropdown - Dynamic from Firestore
              StreamBuilder<List<CategoryModel>>(
                stream: provider.Provider.of<CategoryProvider>(
                  context,
                  listen: false,
                ).categoriesStream,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return DropdownButtonFormField<String>(
                      decoration: const InputDecoration(labelText: 'Category'),
                      items: const [
                        DropdownMenuItem(
                          value: 'Loading...',
                          child: Text('Loading categories...'),
                        ),
                      ],
                      onChanged: null,
                    );
                  }

                  final categories = snapshot.data ?? [];
                  final publishedCategories = categories
                      .where((cat) => cat.status == 'Publish')
                      .toList();

                  if (publishedCategories.isEmpty) {
                    return DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        labelText: 'Category',
                        helperText:
                            'No categories available. Please add categories first.',
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'No categories',
                          child: Text('No categories available'),
                        ),
                      ],
                      onChanged: null,
                    );
                  }

                  // Initialize selected category if empty or invalid
                  if (publishedCategories.isNotEmpty &&
                      (_selectedCategory.isEmpty ||
                          !publishedCategories.any(
                            (cat) => cat.name == _selectedCategory,
                          ))) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (mounted) {
                        setState(() {
                          _selectedCategory = publishedCategories.first.name;
                          _selectedCategoryId = publishedCategories.first.id;
                        });
                      }
                    });
                  }

                  return DropdownButtonFormField<String>(
                    decoration: const InputDecoration(
                      labelText: 'Product Category',
                    ),
                    value:
                        publishedCategories.any(
                          (cat) => cat.name == _selectedCategory,
                        )
                        ? _selectedCategory
                        : null,
                    items: publishedCategories.map((category) {
                      return DropdownMenuItem(
                        value: category.name,
                        child: Text(category.name),
                      );
                    }).toList(),
                    onChanged: (val) {
                      setState(() {
                        _selectedCategory =
                            val ?? publishedCategories.first.name;
                        _selectedCategoryId = publishedCategories
                            .firstWhere((cat) => cat.name == _selectedCategory)
                            .id;
                        _selectedSubcategory =
                            ''; // Reset subcategory when category changes
                      });
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please select a category';
                      }
                      return null;
                    },
                  );
                },
              ),

              const SizedBox(height: 16),

              // Subcategory dropdown - Show ALL subcategories
              StreamBuilder<List<SubcategoryModel>>(
                stream: provider.Provider.of<SubcategoryProvider>(
                  context,
                  listen: false,
                ).subcategoriesStream,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        labelText: 'Subcategory',
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'Loading...',
                          child: Text('Loading subcategories...'),
                        ),
                      ],
                      onChanged: null,
                    );
                  }

                  final subcategories = snapshot.data ?? [];
                  final publishedSubcategories = subcategories
                      .where((sub) => sub.status == 'Publish')
                      .toList();

                  if (publishedSubcategories.isEmpty) {
                    return DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        labelText: 'Subcategory',
                        helperText:
                            'No subcategories available. Please add subcategories first.',
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'No subcategories',
                          child: Text('No subcategories available'),
                        ),
                      ],
                      onChanged: null,
                    );
                  }

                  // Initialize selected subcategory if empty or invalid
                  if (publishedSubcategories.isNotEmpty &&
                      (_selectedSubcategory.isEmpty ||
                          !publishedSubcategories.any(
                            (sub) => sub.name == _selectedSubcategory,
                          ))) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (mounted) {
                        setState(() {
                          _selectedSubcategory =
                              publishedSubcategories.first.name;
                        });
                      }
                    });
                  }

                  return DropdownButtonFormField<String>(
                    decoration: const InputDecoration(
                      labelText: 'Product Subcategory',
                    ),
                    value:
                        publishedSubcategories.any(
                          (sub) => sub.name == _selectedSubcategory,
                        )
                        ? _selectedSubcategory
                        : null,
                    items: publishedSubcategories.map((subcategory) {
                      return DropdownMenuItem(
                        value: subcategory.name,
                        child: Text(
                          '${subcategory.name} (${subcategory.categoryName})',
                        ), // Show category name for context
                      );
                    }).toList(),
                    onChanged: (val) => setState(
                      () => _selectedSubcategory =
                          val ?? publishedSubcategories.first.name,
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please select a subcategory';
                      }
                      return null;
                    },
                  );
                },
              ),

              const SizedBox(height: 16),

              // Cities multi-select chips
              Text(
                'Select Cities',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Wrap(
                spacing: 8,
                children: _allCities.map((city) {
                  final isSelected = _selectedCities.contains(city);
                  return FilterChip(
                    label: Text(city),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _selectedCities.add(city);
                        } else {
                          _selectedCities.remove(city);
                        }
                      });
                    },
                  );
                }).toList(),
              ),

              const SizedBox(height: 16),

              ElevatedButton(
                onPressed: _pickImage,
                child: const Text('Pick Image'),
              ),

              const SizedBox(height: 10),

              // Image preview
              if (_imageBytes != null)
                Container(
                  height: 150,
                  width: 150,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.memory(
                      _imageBytes!,
                      height: 150,
                      width: 150,
                      fit: BoxFit.cover,
                    ),
                  ),
                )
              else
                Container(
                  height: 150,
                  width: 150,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(8),
                    color: Colors.grey[200],
                  ),
                  child: const Icon(Icons.image, size: 50, color: Colors.grey),
                ),

              if (_imageName != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    'Selected: $_imageName',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                ),

              const SizedBox(height: 32),
              Row(
                children: [
                  Expanded(
                    child: CancelButton(
                      onPressed: () => Navigator.of(context).pop(),
                      size: ButtonSize.large,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 2,
                    child: SaveButton(
                      onPressed: _submit,
                      isLoading: false,
                      size: ButtonSize.large,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
