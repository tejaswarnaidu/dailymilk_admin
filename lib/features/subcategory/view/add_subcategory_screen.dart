import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../model/subcategory_model.dart';
import '../provider/subcategory_provider.dart';
import '../../category/provider/category_provider.dart';
import '../../category/model/category_model.dart';

class AddSubcategoryScreen extends StatefulWidget {
  final SubcategoryModel? subcategoryToEdit;

  const AddSubcategoryScreen({super.key, this.subcategoryToEdit});

  @override
  State<AddSubcategoryScreen> createState() => _AddSubcategoryScreenState();
}

class _AddSubcategoryScreenState extends State<AddSubcategoryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  
  String? selectedCategoryId;
  String? selectedCategoryName;
  String? status = 'Publish';
  Uint8List? pickedImageBytes;
  String? imageUrl;

  @override
  void initState() {
    super.initState();
    if (widget.subcategoryToEdit != null) {
      _nameController.text = widget.subcategoryToEdit!.name;
      selectedCategoryId = widget.subcategoryToEdit!.categoryId;
      selectedCategoryName = widget.subcategoryToEdit!.categoryName;
      status = widget.subcategoryToEdit!.status;
      imageUrl = widget.subcategoryToEdit!.imageUrl;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> pickImage() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: false,
      );

      if (result != null && result.files.single.bytes != null) {
        setState(() {
          pickedImageBytes = result.files.single.bytes!;
          imageUrl = null;
        });
        print('📸 Image picked: ${pickedImageBytes?.length} bytes');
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

  void onSubmit() async {
    print('🚀 Subcategory form submission started...');
    print('📝 Form validation: ${_formKey.currentState!.validate()}');
    print('🏷️ Category selected: $selectedCategoryId ($selectedCategoryName)');
    print('🖼️ Image selected: ${pickedImageBytes != null}');

    if (_formKey.currentState!.validate()) {
      if (selectedCategoryId == null || selectedCategoryName == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a category')),
        );
        return;
      }

      final subcategoryProvider = Provider.of<SubcategoryProvider>(context, listen: false);
      bool success = false;

      if (widget.subcategoryToEdit == null) {
        print('➕ Adding new subcategory: ${_nameController.text.trim()}');
        success = await subcategoryProvider.addSubcategory(
          name: _nameController.text.trim(),
          categoryId: selectedCategoryId!,
          categoryName: selectedCategoryName!,
          status: status!,
          imageBytes: pickedImageBytes,
        );
      } else {
        print('✏️ Updating existing subcategory: ${widget.subcategoryToEdit!.id}');
        success = await subcategoryProvider.updateSubcategory(
          id: widget.subcategoryToEdit!.id,
          name: _nameController.text.trim(),
          categoryId: selectedCategoryId!,
          categoryName: selectedCategoryName!,
          status: status!,
          existingImageUrl: imageUrl,
          newImageBytes: pickedImageBytes,
        );
      }

      print('📊 Operation result: $success');
      if (subcategoryProvider.error != null) {
        print('❌ Provider error: ${subcategoryProvider.error}');
      }

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.subcategoryToEdit == null ? 'Subcategory added successfully!' : 'Subcategory updated successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(subcategoryProvider.error ?? 'An error occurred'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } else {
      print('❌ Form validation failed');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.subcategoryToEdit == null ? 'Add Subcategory' : 'Edit Subcategory'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Card(
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Breadcrumb
                    Row(
                      children: [
                        TextButton(
                          onPressed: () => Navigator.pushReplacementNamed(context, '/home'),
                          child: const Text('Home', style: TextStyle(color: Colors.grey)),
                        ),
                        const Icon(Icons.chevron_right, color: Colors.grey, size: 16),
                        const SizedBox(width: 8),
                        Text(
                          widget.subcategoryToEdit == null ? 'Add Subcategory' : 'Edit Subcategory',
                          style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),

                    // Select Category
                    const Text(
                      'Select Category',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.grey),
                    ),
                    const SizedBox(height: 8),
                    StreamBuilder<List<CategoryModel>>(
                      stream: Provider.of<CategoryProvider>(context, listen: false).categoriesStream,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return DropdownButtonFormField<String>(
                            decoration: const InputDecoration(
                              hintText: 'Loading categories...',
                              border: OutlineInputBorder(),
                              contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                            ),
                            items: const [],
                            onChanged: null,
                          );
                        }

                        final categories = snapshot.data ?? [];
                        final publishedCategories = categories.where((cat) => cat.status == 'Publish').toList();

                        if (publishedCategories.isEmpty) {
                          return DropdownButtonFormField<String>(
                            decoration: const InputDecoration(
                              hintText: 'No categories available',
                              border: OutlineInputBorder(),
                              contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                              helperText: 'Please add categories first from Category Management',
                            ),
                            items: const [],
                            onChanged: null,
                          );
                        }

                        // Set initial value if editing and category exists
                        if (widget.subcategoryToEdit != null && selectedCategoryId != null) {
                          final categoryExists = publishedCategories.any((cat) => cat.id == selectedCategoryId);
                          if (!categoryExists) {
                            selectedCategoryId = null;
                            selectedCategoryName = null;
                          }
                        }

                        return DropdownButtonFormField<String>(
                          decoration: const InputDecoration(
                            hintText: 'Select Category',
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                          ),
                          value: selectedCategoryId,
                          items: publishedCategories.map((category) {
                            return DropdownMenuItem(
                              value: category.id,
                              child: Text(category.name),
                            );
                          }).toList(),
                          onChanged: (val) {
                            setState(() {
                              selectedCategoryId = val;
                              selectedCategoryName = publishedCategories.firstWhere((cat) => cat.id == val).name;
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
                    const SizedBox(height: 24),

                    // Subcategory Name
                    const Text(
                      'Subcategory Name',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.grey),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        hintText: 'Enter Subcategory Name',
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter subcategory name';
                        }
                        if (value.trim().length < 2) {
                          return 'Subcategory name must be at least 2 characters';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),

                    // Subcategory Image
                    const Text(
                      'Subcategory Image',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.grey),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        children: [
                          if (pickedImageBytes != null) ...[
                            Image.memory(
                              pickedImageBytes!,
                              height: 100,
                              width: 100,
                              fit: BoxFit.cover,
                            ),
                            const SizedBox(height: 16),
                          ] else if (imageUrl != null && imageUrl!.isNotEmpty) ...[
                            Image.network(
                              imageUrl!,
                              height: 100,
                              width: 100,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  height: 100,
                                  width: 100,
                                  color: Colors.grey[200],
                                  child: const Icon(Icons.error),
                                );
                              },
                            ),
                            const SizedBox(height: 16),
                          ],
                          Row(
                            children: [
                              ElevatedButton(
                                onPressed: pickImage,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.grey[100],
                                  foregroundColor: Colors.black87,
                                  elevation: 0,
                                ),
                                child: const Text('Choose File'),
                              ),
                              const SizedBox(width: 16),
                              Text(
                                pickedImageBytes != null 
                                    ? 'Image selected'
                                    : (imageUrl != null && imageUrl!.isNotEmpty)
                                        ? 'Current image'
                                        : 'No file chosen',
                                style: TextStyle(color: Colors.grey[600]),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Subcategory Status
                    const Text(
                      'Subcategory Status',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.grey),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        hintText: 'Select Status',
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      ),
                      value: status,
                      items: const [
                        DropdownMenuItem(value: 'Publish', child: Text('Publish')),
                        DropdownMenuItem(value: 'Unpublish', child: Text('Unpublish')),
                      ],
                      onChanged: (val) => setState(() => status = val),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please select status';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 32),

                    // Submit Button
                    Consumer<SubcategoryProvider>(
                      builder: (context, provider, _) {
                        return SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: provider.isLoading ? null : onSubmit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF4ECDC4),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: provider.isLoading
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
                                      Text('Processing...'),
                                    ],
                                  )
                                : Text(
                                    widget.subcategoryToEdit == null ? 'Add Subcategory' : 'Update Subcategory',
                                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                                  ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
