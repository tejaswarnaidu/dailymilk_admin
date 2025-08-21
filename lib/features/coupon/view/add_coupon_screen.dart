import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../model/coupon_model.dart';
import '../provider/coupon_provider.dart';
import '../../../debug/simple_coupon_create.dart';
import '../../../debug/get_categories.dart';
import '../../../debug/direct_categories.dart';

class AddCouponScreen extends ConsumerStatefulWidget {
  final CouponModel? couponToEdit;

  const AddCouponScreen({super.key, this.couponToEdit});

  @override
  ConsumerState<AddCouponScreen> createState() => _AddCouponScreenState();
}

class _AddCouponScreenState extends ConsumerState<AddCouponScreen> {
  final _formKey = GlobalKey<FormState>();
  final _codeController = TextEditingController();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _valueController = TextEditingController();
  final _minOrderController = TextEditingController();
  final _maxDiscountController = TextEditingController();
  final _usageLimitController = TextEditingController();

  String _selectedType = 'percentage';
  bool _isActive = true;
  DateTime _startDate = DateTime.now();
  DateTime _endDate = DateTime.now().add(const Duration(days: 30));
  List<String>? _selectedCategories;
  bool _isLoading = false;
  List<String> _categories = [];
  bool _loadingCategories = false;

  final List<String> _couponTypes = ['percentage', 'fixed', 'free_shipping'];

  @override
  void initState() {
    super.initState();
    _loadCategories();
    if (widget.couponToEdit != null) {
      _loadCouponData();
    }
  }

  Future<void> _loadCategories() async {
    setState(() => _loadingCategories = true);
    try {
      print('🔄 Loading categories for coupon form...');
      final categories = await DirectCategories.getAnyCategories();
      
      if (categories.isNotEmpty) {
        setState(() {
          _categories = categories;
          _loadingCategories = false;
        });
        print('✅ Loaded ${categories.length} categories for coupon form');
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
        ];
        _loadingCategories = false;
      });
    }
  }

  void _loadCouponData() {
    final coupon = widget.couponToEdit!;
    _codeController.text = coupon.code;
    _titleController.text = coupon.title;
    _descriptionController.text = coupon.description;
    _valueController.text = coupon.value.toString();
    _minOrderController.text = coupon.minimumOrderAmount?.toString() ?? '';
    _maxDiscountController.text = coupon.maximumDiscountAmount?.toString() ?? '';
    _usageLimitController.text = coupon.usageLimit?.toString() ?? '';
    _selectedType = coupon.type;
    _isActive = coupon.isActive;
    _startDate = coupon.startDate;
    _endDate = coupon.endDate;
    _selectedCategories = coupon.applicableCategories;
  }

  @override
  void dispose() {
    _codeController.dispose();
    _titleController.dispose();
    _descriptionController.dispose();
    _valueController.dispose();
    _minOrderController.dispose();
    _maxDiscountController.dispose();
    _usageLimitController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context, bool isStartDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isStartDate ? _startDate : _endDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
    );

    if (picked != null) {
      setState(() {
        if (isStartDate) {
          _startDate = picked;
          // Ensure end date is after start date
          if (_endDate.isBefore(_startDate)) {
            _endDate = _startDate.add(const Duration(days: 1));
          }
        } else {
          if (picked.isAfter(_startDate)) {
            _endDate = picked;
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('End date must be after start date'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      });
    }
  }

  Future<void> _onSubmit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final coupon = CouponModel(
        id: widget.couponToEdit?.id ?? '',
        code: _codeController.text.trim().toUpperCase(),
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        type: _selectedType,
        value: double.parse(_valueController.text),
        minimumOrderAmount: _minOrderController.text.isEmpty 
            ? null 
            : double.parse(_minOrderController.text),
        maximumDiscountAmount: _maxDiscountController.text.isEmpty 
            ? null 
            : double.parse(_maxDiscountController.text),
        usageLimit: _usageLimitController.text.isEmpty 
            ? null 
            : int.parse(_usageLimitController.text),
        applicableCategories: _selectedCategories?.isEmpty == true 
            ? null 
            : _selectedCategories,
        isActive: _isActive,
        startDate: _startDate,
        endDate: _endDate,
        createdAt: widget.couponToEdit?.createdAt ?? DateTime.now(),
        usageCount: widget.couponToEdit?.usageCount ?? 0,
      );

      final isEditing = widget.couponToEdit != null;

      if (isEditing) {
        final updateCoupon = ref.read(updateCouponProvider);
        await updateCoupon(widget.couponToEdit!.id, coupon);
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Coupon updated successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        final addCoupon = ref.read(addCouponProvider);
        await addCoupon(coupon);
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Coupon created successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }

      Navigator.pop(context);

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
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
    final isEditing = widget.couponToEdit != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Coupon' : 'Add Coupon'),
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
                      // Coupon Code
                      TextFormField(
                        controller: _codeController,
                        decoration: const InputDecoration(
                          labelText: 'Coupon Code *',
                          border: OutlineInputBorder(),
                          hintText: 'e.g., SAVE20, WELCOME10',
                        ),
                        textCapitalization: TextCapitalization.characters,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter coupon code';
                          }
                          if (value.trim().length < 3) {
                            return 'Code must be at least 3 characters';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Coupon Title
                      TextFormField(
                        controller: _titleController,
                        decoration: const InputDecoration(
                          labelText: 'Coupon Title *',
                          border: OutlineInputBorder(),
                          hintText: 'e.g., 20% Off on All Products',
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter coupon title';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Description
                      TextFormField(
                        controller: _descriptionController,
                        decoration: const InputDecoration(
                          labelText: 'Description',
                          border: OutlineInputBorder(),
                          hintText: 'Describe your coupon offer',
                        ),
                        maxLines: 3,
                      ),
                      const SizedBox(height: 16),

                      // Coupon Type
                      DropdownButtonFormField<String>(
                        decoration: const InputDecoration(
                          labelText: 'Coupon Type *',
                          border: OutlineInputBorder(),
                        ),
                        value: _selectedType,
                        items: _couponTypes.map((type) {
                          return DropdownMenuItem(
                            value: type,
                            child: Text(_getTypeDisplayName(type)),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedType = value!;
                          });
                        },
                      ),
                      const SizedBox(height: 16),

                      // Value
                      TextFormField(
                        controller: _valueController,
                        decoration: InputDecoration(
                          labelText: _getValueLabel(),
                          border: const OutlineInputBorder(),
                          hintText: _getValueHint(),
                        ),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter value';
                          }
                          final numValue = double.tryParse(value);
                          if (numValue == null || numValue <= 0) {
                            return 'Please enter a valid positive number';
                          }
                          if (_selectedType == 'percentage' && numValue > 100) {
                            return 'Percentage cannot exceed 100%';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Minimum Order Amount
                      TextFormField(
                        controller: _minOrderController,
                        decoration: const InputDecoration(
                          labelText: 'Minimum Order Amount (Optional)',
                          border: OutlineInputBorder(),
                          hintText: 'e.g., 500',
                          prefixText: '₹ ',
                        ),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value != null && value.isNotEmpty) {
                            final numValue = double.tryParse(value);
                            if (numValue == null || numValue < 0) {
                              return 'Please enter a valid amount';
                            }
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Maximum Discount Amount (only for percentage type)
                      if (_selectedType == 'percentage')
                        Column(
                          children: [
                            TextFormField(
                              controller: _maxDiscountController,
                              decoration: const InputDecoration(
                                labelText: 'Maximum Discount Amount (Optional)',
                                border: OutlineInputBorder(),
                                hintText: 'e.g., 100',
                                prefixText: '₹ ',
                              ),
                              keyboardType: TextInputType.number,
                              validator: (value) {
                                if (value != null && value.isNotEmpty) {
                                  final numValue = double.tryParse(value);
                                  if (numValue == null || numValue < 0) {
                                    return 'Please enter a valid amount';
                                  }
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                          ],
                        ),

                      // Usage Limit
                      TextFormField(
                        controller: _usageLimitController,
                        decoration: const InputDecoration(
                          labelText: 'Usage Limit (Optional)',
                          border: OutlineInputBorder(),
                          hintText: 'Leave empty for unlimited usage',
                        ),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value != null && value.isNotEmpty) {
                            final numValue = int.tryParse(value);
                            if (numValue == null || numValue < 1) {
                              return 'Please enter a valid positive number';
                            }
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Applicable Categories
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Applicable Categories (Optional)',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Leave empty to apply to all categories',
                                style: TextStyle(color: Colors.grey),
                              ),
                              const SizedBox(height: 16),
                              _loadingCategories
                                  ? const Center(
                                      child: Padding(
                                        padding: EdgeInsets.all(16.0),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            SizedBox(
                                              width: 16,
                                              height: 16,
                                              child: CircularProgressIndicator(strokeWidth: 2),
                                            ),
                                            SizedBox(width: 8),
                                            Text('Loading categories from Firebase...'),
                                          ],
                                        ),
                                      ),
                                    )
                                  : _categories.isEmpty
                                      ? const Padding(
                                          padding: EdgeInsets.all(16.0),
                                          child: Text(
                                            'No categories found in Firebase',
                                            style: TextStyle(color: Colors.orange),
                                          ),
                                        )
                                      : Wrap(
                                          spacing: 8,
                                          children: _categories.map((category) {
                                            final isSelected = _selectedCategories?.contains(category) ?? false;
                                            return FilterChip(
                                              label: Text(category),
                                    selected: isSelected,
                                    onSelected: (selected) {
                                      setState(() {
                                        if (selected) {
                                          _selectedCategories = (_selectedCategories ?? [])..add(category);
                                        } else {
                                          _selectedCategories?.remove(category);
                                          if (_selectedCategories?.isEmpty == true) {
                                            _selectedCategories = null;
                                          }
                                        }
                                      });
                                    },
                                  );
                                }).toList(),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Date Range
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Validity Period *',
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
                                      subtitle: Text(
                                        _startDate.toString().substring(0, 10),
                                      ),
                                      trailing: const Icon(Icons.calendar_today),
                                      onTap: () => _selectDate(context, true),
                                    ),
                                  ),
                                  Expanded(
                                    child: ListTile(
                                      title: const Text('End Date'),
                                      subtitle: Text(
                                        _endDate.toString().substring(0, 10),
                                      ),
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

                      // Active Status
                      SwitchListTile(
                        title: const Text('Active'),
                        subtitle: const Text('Coupon will be available for use'),
                        value: _isActive,
                        onChanged: (value) {
                          setState(() {
                            _isActive = value;
                          });
                        },
                      ),
                      const SizedBox(height: 32),

                      // Submit Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _onSubmit,
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          child: Text(
                            isEditing ? 'Update Coupon' : 'Create Coupon',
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

  String _getTypeDisplayName(String type) {
    switch (type) {
      case 'percentage':
        return 'Percentage Discount';
      case 'fixed':
        return 'Fixed Amount Discount';
      case 'free_shipping':
        return 'Free Shipping';
      default:
        return type;
    }
  }

  String _getValueLabel() {
    switch (_selectedType) {
      case 'percentage':
        return 'Discount Percentage *';
      case 'fixed':
        return 'Discount Amount *';
      case 'free_shipping':
        return 'Shipping Discount *';
      default:
        return 'Value *';
    }
  }

  String _getValueHint() {
    switch (_selectedType) {
      case 'percentage':
        return 'e.g., 20 (for 20% off)';
      case 'fixed':
        return 'e.g., 100 (for ₹100 off)';
      case 'free_shipping':
        return 'e.g., 50 (shipping cost to waive)';
      default:
        return 'Enter value';
    }
  }
}
