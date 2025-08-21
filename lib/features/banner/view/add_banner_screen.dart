import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../model/banner_model.dart';
import '../provider/banner_provider.dart';
import '../../../debug/simple_banner_create.dart';
import '../../../debug/get_categories.dart';
import '../../../debug/direct_categories.dart';

class AddBannerScreen extends ConsumerStatefulWidget {
  final BannerModel? bannerToEdit;

  const AddBannerScreen({super.key, this.bannerToEdit});

  @override
  ConsumerState<AddBannerScreen> createState() => _AddBannerScreenState();
}

class _AddBannerScreenState extends ConsumerState<AddBannerScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _actionValueController = TextEditingController();
  final _priorityController = TextEditingController(text: '0');

  String? _selectedCategory;
  String _selectedType = 'promotional';
  String? _selectedActionType;
  bool _isActive = true;
  DateTime? _startDate;
  DateTime? _endDate;

  Uint8List? _pickedImageBytes;
  String? _imageFileName;
  String? _existingImageUrl;
  bool _isLoading = false;
  List<String> _categories = [];
  bool _loadingCategories = false;

  final List<String> _bannerTypes = [
    'promotional',
    'category',
    'product',
    'seasonal',
    'announcement'
  ];

  final List<String> _actionTypes = [
    'navigate',
    'external_link',
    'product_detail',
    'category_view',
    'search'
  ];

  @override
  void initState() {
    super.initState();
    _loadCategories();
    if (widget.bannerToEdit != null) {
      _loadBannerData();
    }
  }

  Future<void> _loadCategories() async {
    setState(() => _loadingCategories = true);
    try {
      print('🔄 Loading categories for banner form...');
      final categories = await DirectCategories.getAnyCategories();
      
      if (categories.isNotEmpty) {
        setState(() {
          _categories = categories;
          _loadingCategories = false;
        });
        print('✅ Loaded ${categories.length} categories for banner form');
      } else {
        print('⚠️ No categories found, using fallback');
        setState(() {
          _categories = [
            'Milk',
            'Dairy Products',
            'Fruits',
            'Vegetables',
            'Beverages',
            'Snacks',
            'Organic',
            'Seasonal',
            'General'
          ];
          _loadingCategories = false;
        });
      }
    } catch (e) {
      print('❌ Error loading categories: $e');
      setState(() {
        _categories = [
          'Milk',
          'Dairy Products',
          'Fruits',
          'Vegetables',
          'Beverages',
          'Snacks',
          'Organic',
          'Seasonal',
          'General'
        ];
        _loadingCategories = false;
      });
    }
  }

  void _loadBannerData() {
    final banner = widget.bannerToEdit!;
    _titleController.text = banner.title;
    _descriptionController.text = banner.description;
    _selectedCategory = banner.category;
    _selectedType = banner.type;
    _selectedActionType = banner.actionType;
    _actionValueController.text = banner.actionValue ?? '';
    _priorityController.text = banner.priority.toString();
    _isActive = banner.isActive;
    _startDate = banner.startDate;
    _endDate = banner.endDate;
    _existingImageUrl = banner.imageUrl;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _actionValueController.dispose();
    _priorityController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: false,
      );

      if (result != null && result.files.single.bytes != null) {
        setState(() {
          _pickedImageBytes = result.files.single.bytes!;
          _imageFileName = result.files.single.name;
          _existingImageUrl = null; // Clear existing image when new one is picked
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

  Future<void> _selectDate(BuildContext context, bool isStartDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isStartDate 
          ? (_startDate ?? DateTime.now())
          : (_endDate ?? DateTime.now().add(const Duration(days: 30))),
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (picked != null) {
      setState(() {
        if (isStartDate) {
          _startDate = picked;
        } else {
          _endDate = picked;
        }
      });
    }
  }

  Future<void> _onSubmit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_pickedImageBytes == null && _existingImageUrl == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select an image for the banner'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final isEditing = widget.bannerToEdit != null;
      final priority = int.tryParse(_priorityController.text) ?? 0;

      if (isEditing) {
        // Update existing banner
        final updateBannerWithImage = ref.read(updateBannerWithImageProvider);
        await updateBannerWithImage(
          bannerId: widget.bannerToEdit!.id,
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          category: _selectedCategory!,
          imageBytes: _pickedImageBytes,
          fileName: _imageFileName,
          existingImageUrl: _existingImageUrl,
          type: _selectedType,
          actionType: _selectedActionType,
          actionValue: _actionValueController.text.trim().isEmpty 
              ? null 
              : _actionValueController.text.trim(),
          priority: priority,
          isActive: _isActive,
          startDate: _startDate,
          endDate: _endDate,
        );

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Banner updated successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        // Create new banner using simple approach
        final bannerId = await SimpleBannerCreate.createBanner(
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          category: _selectedCategory!,
          imageBytes: _pickedImageBytes!,
          fileName: _imageFileName!,
          type: _selectedType,
        );

        if (bannerId != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Banner created successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          throw Exception('Failed to create banner');
        }
      }

      Navigator.pop(context);
    } catch (e) {
      print('❌ Error saving banner: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error saving banner: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.bannerToEdit != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Banner' : 'Add Banner'),
        backgroundColor: Colors.blue,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title field
                      TextFormField(
                        controller: _titleController,
                        decoration: const InputDecoration(
                          labelText: 'Banner Title *',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter banner title';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Description field
                      TextFormField(
                        controller: _descriptionController,
                        decoration: const InputDecoration(
                          labelText: 'Description',
                          border: OutlineInputBorder(),
                        ),
                        maxLines: 3,
                      ),
                      const SizedBox(height: 16),

                      // Category dropdown
                      DropdownButtonFormField<String>(
                        decoration: const InputDecoration(
                          labelText: 'Category *',
                          border: OutlineInputBorder(),
                        ),
                        value: _selectedCategory,
                        items: _categories.map((category) {
                          return DropdownMenuItem(
                            value: category,
                            child: Text(category),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedCategory = value;
                          });
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please select a category';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Banner type dropdown
                      DropdownButtonFormField<String>(
                        decoration: const InputDecoration(
                          labelText: 'Banner Type',
                          border: OutlineInputBorder(),
                        ),
                        value: _selectedType,
                        items: _bannerTypes.map((type) {
                          return DropdownMenuItem(
                            value: type,
                            child: Text(type.toUpperCase()),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedType = value!;
                          });
                        },
                      ),
                      const SizedBox(height: 16),

                      // Action type dropdown
                      DropdownButtonFormField<String>(
                        decoration: const InputDecoration(
                          labelText: 'Action Type (Optional)',
                          border: OutlineInputBorder(),
                        ),
                        value: _selectedActionType,
                        items: [
                          const DropdownMenuItem(value: null, child: Text('None')),
                          ..._actionTypes.map((type) {
                            return DropdownMenuItem(
                              value: type,
                              child: Text(type.replaceAll('_', ' ').toUpperCase()),
                            );
                          }),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _selectedActionType = value;
                          });
                        },
                      ),
                      const SizedBox(height: 16),

                      // Action value field (if action type is selected)
                      if (_selectedActionType != null)
                        TextFormField(
                          controller: _actionValueController,
                          decoration: InputDecoration(
                            labelText: 'Action Value (${_selectedActionType?.replaceAll('_', ' ')})',
                            border: const OutlineInputBorder(),
                            hintText: _getActionValueHint(),
                          ),
                        ),
                      if (_selectedActionType != null) const SizedBox(height: 16),

                      // Priority field
                      TextFormField(
                        controller: _priorityController,
                        decoration: const InputDecoration(
                          labelText: 'Priority (0 = highest)',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value != null && value.isNotEmpty) {
                            if (int.tryParse(value) == null) {
                              return 'Please enter a valid number';
                            }
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Image upload section
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Banner Image *',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              ElevatedButton.icon(
                                onPressed: _pickImage,
                                icon: const Icon(Icons.upload_file),
                                label: const Text('Upload Image'),
                              ),
                              const SizedBox(height: 16),
                              if (_pickedImageBytes != null)
                                Column(
                                  children: [
                                    Image.memory(
                                      _pickedImageBytes!,
                                      height: 200,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                    ),
                                    const SizedBox(height: 8),
                                    Text('Selected: $_imageFileName'),
                                  ],
                                )
                              else if (_existingImageUrl != null)
                                Column(
                                  children: [
                                    Image.network(
                                      _existingImageUrl!,
                                      height: 200,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => Container(
                                        height: 200,
                                        color: Colors.grey[300],
                                        child: const Center(
                                          child: Text('Could not load image'),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    const Text('Current image'),
                                  ],
                                ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Date range section
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Schedule (Optional)',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  Expanded(
                                    child: ListTile(
                                      title: const Text('Start Date'),
                                      subtitle: Text(_startDate?.toString().substring(0, 10) ?? 'Not set'),
                                      trailing: const Icon(Icons.calendar_today),
                                      onTap: () => _selectDate(context, true),
                                    ),
                                  ),
                                  Expanded(
                                    child: ListTile(
                                      title: const Text('End Date'),
                                      subtitle: Text(_endDate?.toString().substring(0, 10) ?? 'Not set'),
                                      trailing: const Icon(Icons.calendar_today),
                                      onTap: () => _selectDate(context, false),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Active status
                      SwitchListTile(
                        title: const Text('Active'),
                        subtitle: const Text('Banner will be visible in Teja app'),
                        value: _isActive,
                        onChanged: (value) {
                          setState(() {
                            _isActive = value;
                          });
                        },
                      ),
                      const SizedBox(height: 32),

                      // Submit button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _onSubmit,
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: Text(
                            isEditing ? 'Update Banner' : 'Create Banner',
                            style: const TextStyle(fontSize: 16),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }

  String _getActionValueHint() {
    switch (_selectedActionType) {
      case 'navigate':
        return 'Screen name or route';
      case 'external_link':
        return 'https://example.com';
      case 'product_detail':
        return 'Product ID';
      case 'category_view':
        return 'Category name';
      case 'search':
        return 'Search query';
      default:
        return '';
    }
  }
}
