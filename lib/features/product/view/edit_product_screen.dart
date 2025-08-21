import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../model/product_model.dart';
import '../provider/product_repository_provider.dart';

class EditProductScreen extends ConsumerStatefulWidget {
  final ProductModel product;

  const EditProductScreen({super.key, required this.product});

  @override
  ConsumerState<EditProductScreen> createState() => _EditProductScreenState();
}

class _EditProductScreenState extends ConsumerState<EditProductScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _priceController;
  late TextEditingController _descriptionController;

  String _selectedStatus = 'Available';
  String _selectedCategory = 'Dairy';
  String _selectedSubcategory = 'Milk';

  // Cities available for selection
  final List<String> _allCities = ['New York', 'Los Angeles', 'Chicago', 'Houston', 'Phoenix'];
  late List<String> _selectedCities;

  Uint8List? _imageBytes;
  String? _imageName;
  String? _imageUrl;

  @override
  void initState() {
    super.initState();

    // Initialize controllers with product data
    _nameController = TextEditingController(text: widget.product.name);
    _priceController = TextEditingController(text: widget.product.price.toString());
    _descriptionController = TextEditingController(text: widget.product.description);

    _selectedStatus = widget.product.productStatus;
    _selectedCategory = widget.product.category;
    _selectedSubcategory = widget.product.subcategory;

    _selectedCities = List<String>.from(widget.product.cities);

    _imageUrl = widget.product.imageUrl;
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;

    final bytes = await picked.readAsBytes();
    setState(() {
      _imageBytes = bytes;
      _imageName = picked.name;
      _imageUrl = null; // Clear old URL preview when new image selected
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    try {
      // Show loading indicator
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Updating product...')),
        );
      }

      final repo = ref.read(productRepositoryProvider);

      final updatedProduct = ProductModel(
        id: widget.product.id,
        name: _nameController.text.trim(),
        price: double.tryParse(_priceController.text.trim()) ?? 0.0,
        description: _descriptionController.text.trim(),
        productStatus: _selectedStatus,
        cities: _selectedCities,
        category: _selectedCategory,
        subcategory: _selectedSubcategory,
        imageUrl: _imageUrl ?? '', // This will be updated in the repository if new image is provided
      );

      // Use the new method that handles Cloudinary upload
      await repo.updateProductWithImage(updatedProduct, _imageBytes);

      if (!mounted) return;
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Product updated successfully with Cloudinary image!'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.of(context).pop();

    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Error updating product: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Product')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (val) => val == null || val.isEmpty ? 'Please enter product name' : null,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _priceController,
                decoration: const InputDecoration(labelText: 'Price'),
                keyboardType: TextInputType.number,
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Please enter price';
                  if (double.tryParse(val) == null) return 'Please enter a valid number';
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

              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Status'),
                value: _selectedStatus,
                items: const [
                  DropdownMenuItem(value: 'Available', child: Text('Available')),
                  DropdownMenuItem(value: 'Unavailable', child: Text('Unavailable')),
                ],
                onChanged: (val) => setState(() => _selectedStatus = val ?? 'Available'),
              ),

              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Category'),
                value: _selectedCategory,
                items: const [
                  DropdownMenuItem(value: 'Dairy', child: Text('Dairy')),
                  DropdownMenuItem(value: 'Bakery', child: Text('Bakery')),
                  DropdownMenuItem(value: 'Beverages', child: Text('Beverages')),
                  DropdownMenuItem(value: 'Snacks', child: Text('Snacks')),
                ],
                onChanged: (val) => setState(() => _selectedCategory = val ?? 'Dairy'),
              ),

              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Subcategory'),
                value: _selectedSubcategory,
                items: const [
                  DropdownMenuItem(value: 'Milk', child: Text('Milk')),
                  DropdownMenuItem(value: 'Cheese', child: Text('Cheese')),
                  DropdownMenuItem(value: 'Bread', child: Text('Bread')),
                  DropdownMenuItem(value: 'Juice', child: Text('Juice')),
                ],
                onChanged: (val) => setState(() => _selectedSubcategory = val ?? 'Milk'),
              ),

              const SizedBox(height: 16),

              Text('Select Cities', style: Theme.of(context).textTheme.titleMedium),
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
                child: const Text('Change Image'),
              ),

              const SizedBox(height: 10),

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
              else if (_imageUrl != null && _imageUrl!.isNotEmpty)
                Container(
                  height: 150,
                  width: 150,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      _imageUrl!,
                      height: 150,
                      width: 150,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return const Center(child: CircularProgressIndicator());
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return const Center(
                          child: Icon(Icons.error, color: Colors.red),
                        );
                      },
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
                  child: const Icon(
                    Icons.image,
                    size: 50,
                    color: Colors.grey,
                  ),
                ),

              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: _submit,
                child: const Text('Update Product'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
