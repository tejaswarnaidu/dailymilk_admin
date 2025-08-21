import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../model/category_model.dart';
import '../provider/category_provider.dart';

class AddCategoryScreen extends StatefulWidget {
  final CategoryModel? categoryToEdit;

  const AddCategoryScreen({Key? key, this.categoryToEdit}) : super(key: key);

  @override
  State<AddCategoryScreen> createState() => _AddCategoryScreenState();
}

class _AddCategoryScreenState extends State<AddCategoryScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  String? status = 'Publish';

  Uint8List? pickedImageBytes;
  String? imageUrl;

  @override
  void initState() {
    super.initState();
    if (widget.categoryToEdit != null) {
      _nameController.text = widget.categoryToEdit!.name;
      status = widget.categoryToEdit!.status;
      imageUrl = widget.categoryToEdit!.imageUrl;
    }
    
    // Debug: Check initial authentication state
    _checkAuthState();
  }

  void _checkAuthState() {
    final user = FirebaseAuth.instance.currentUser;
    print('🔐 Auth State Check:');
    print('   - User: ${user?.uid ?? 'Not authenticated'}');
    print('   - Email: ${user?.email ?? 'No email'}');
    print('   - Display Name: ${user?.displayName ?? 'No display name'}');
  }

  // Test Cloudinary URL visibility in Firestore
  Future<void> _testCloudinaryUrls() async {
    print('🌐 Testing Cloudinary URLs in Firestore...');
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('category')
          .where('imageUrl', isNotEqualTo: null)
          .limit(5)
          .get();
      
      print('📊 Found ${snapshot.docs.length} categories with images:');
      for (var doc in snapshot.docs) {
        final data = doc.data();
        print('   - ${data['name']}: ${data['imageUrl']}');
      }
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✅ Found ${snapshot.docs.length} categories with Cloudinary URLs'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      print('❌ Error checking Cloudinary URLs: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Error checking URLs: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // Debug function to test Firestore connectivity
  Future<void> _testFirestoreConnection() async {
    print('🧪 Testing Firestore connection...');
    try {
      final testDoc = await FirebaseFirestore.instance
          .collection('test')
          .add({'test': 'data', 'timestamp': FieldValue.serverTimestamp()});
      
      print('✅ Firestore test successful! Doc ID: ${testDoc.id}');
      
      // Clean up test document
      await testDoc.delete();
      print('🧹 Test document cleaned up');
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Firestore connection is working!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      print('❌ Firestore test failed: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Firestore test failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // Simple test to add a category directly to Firestore WITHOUT image
  Future<void> _testSimpleCategoryAdd() async {
    print('🧪 Testing simple category addition (no image)...');
    try {
      final categoryProvider = Provider.of<CategoryProvider>(context, listen: false);
      
      final success = await categoryProvider.addCategory(
        name: 'Test Category Simple ${DateTime.now().millisecondsSinceEpoch}',
        status: 'Publish',
        imageBytes: null, // No image
      );
      
      if (success) {
        print('✅ Simple category test successful!');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Simple category added successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        throw Exception('Failed to add category');
      }
    } catch (e) {
      print('❌ Simple category test failed: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Simple category test failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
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
          imageUrl = null; // Clear old URL on new pick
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
    print('🚀 Form submission started...');
    print('📝 Form validation: ${_formKey.currentState!.validate()}');
    print('🖼️ Image selected: ${pickedImageBytes != null}');
    
    if (_formKey.currentState!.validate()) {
      final categoryProvider = Provider.of<CategoryProvider>(context, listen: false);
      
      bool success = false;
      
      if (widget.categoryToEdit == null) {
        // Adding new category
        if (pickedImageBytes == null) {
          print('⚠️ No image selected for new category - proceeding anyway for testing');
          // For testing purposes, allow categories without images
          // ScaffoldMessenger.of(context).showSnackBar(
          //   const SnackBar(content: Text('Please select an image')),
          // );
          // return;
        }
        
        print('➕ Adding new category: ${_nameController.text.trim()}');
        success = await categoryProvider.addCategory(
          name: _nameController.text.trim(),
          status: status!,
          imageBytes: pickedImageBytes,
        );
      } else {
        // Updating existing category
        print('✏️ Updating existing category: ${widget.categoryToEdit!.id}');
        success = await categoryProvider.updateCategory(
          id: widget.categoryToEdit!.id,
          name: _nameController.text.trim(),
          status: status!,
          existingImageUrl: imageUrl,
          newImageBytes: pickedImageBytes,
        );
      }

      print('📊 Operation result: $success');
      if (categoryProvider.error != null) {
        print('❌ Provider error: ${categoryProvider.error}');
      }

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.categoryToEdit == null 
                ? 'Category added successfully!' 
                : 'Category updated successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true); // Return true to indicate success
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(categoryProvider.error ?? 'An error occurred'),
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
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(widget.categoryToEdit == null ? 'Add Category' : 'Edit Category'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        actions: [
          // Cloudinary URLs test
          IconButton(
            icon: const Icon(Icons.cloud),
            onPressed: _testCloudinaryUrls,
            tooltip: 'Check Cloudinary URLs',
          ),
          // Debug button - Firestore connectivity test
          IconButton(
            icon: const Icon(Icons.bug_report),
            onPressed: _testFirestoreConnection,
            tooltip: 'Test Firestore Connection',
          ),
          // Simple category test (no image)
          IconButton(
            icon: const Icon(Icons.science),
            onPressed: _testSimpleCategoryAdd,
            tooltip: 'Test Simple Category Add',
          ),
          // Direct Firestore test
          IconButton(
            icon: const Icon(Icons.storage),
            onPressed: () async {
              print('🧪 Testing direct Firestore...');
              try {
                final docRef = await FirebaseFirestore.instance
                    .collection('category')
                    .add({
                  'name': 'Direct Test ${DateTime.now().millisecondsSinceEpoch}',
                  'status': 'Publish',
                  'imageUrl': null,
                  'createdAt': FieldValue.serverTimestamp(),
                });
                print('✅ Direct Firestore test successful! Doc ID: ${docRef.id}');
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('✅ Direct test added! ID: ${docRef.id}'),
                    backgroundColor: Colors.green,
                  ),
                );
              } catch (e) {
                print('❌ Direct Firestore test failed: $e');
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('❌ Direct test failed: $e'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            tooltip: 'Test Direct Firestore',
          ),
        ],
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
                        Text(
                          'Home',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                        Icon(Icons.chevron_right, color: Colors.grey[600], size: 16),
                        Text(
                          widget.categoryToEdit == null ? 'Add Category' : 'Edit Category',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    
                    // Debug info
                    if (widget.categoryToEdit == null) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.blue[50],
                          border: Border.all(color: Colors.blue[200]!),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              '🔧 Debug Info:',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            Text('User: ${FirebaseAuth.instance.currentUser?.email ?? 'Not logged in'}'),
                            const Text('Check console for detailed logs when submitting.'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                    
                    // Category Name
                    Text(
                      'Category Name',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey[700],
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        hintText: 'Enter Category Name',
                        border: OutlineInputBorder(),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      validator: (val) => val == null || val.isEmpty ? 'Please enter category name' : null,
                    ),
                    const SizedBox(height: 24),
                    
                    // Category Image
                    Text(
                      'Category Image',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey[700],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        ElevatedButton(
                          onPressed: pickImage,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.grey[300],
                            foregroundColor: Colors.black87,
                          ),
                          child: const Text('Choose File'),
                        ),
                        const SizedBox(width: 16),
                        Text(
                          pickedImageBytes != null ? 'Image selected' : 
                          imageUrl != null ? 'Current image loaded' : 'No file chosen',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    if (pickedImageBytes != null)
                      Container(
                        height: 200,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey[300]!),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.memory(
                            pickedImageBytes!, 
                            fit: BoxFit.cover,
                          ),
                        ),
                      )
                    else if (imageUrl != null)
                      Container(
                        height: 200,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey[300]!),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            imageUrl!, 
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              color: Colors.grey[200],
                              child: const Center(
                                child: Text('Failed to load image'),
                              ),
                            ),
                          ),
                        ),
                      ),
                    const SizedBox(height: 24),
                    
                    // Category Status
                    Text(
                      'Category Status',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey[700],
                      ),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        hintText: 'Select Status',
                        border: OutlineInputBorder(),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      value: status,
                      items: const [
                        DropdownMenuItem(value: 'Publish', child: Text('Publish')),
                        DropdownMenuItem(value: 'Unpublish', child: Text('Unpublish')),
                      ],
                      onChanged: (val) => setState(() => status = val),
                      validator: (val) => val == null ? 'Please select status' : null,
                    ),
                    const SizedBox(height: 32),
                    
                    // Submit Button
                    Consumer<CategoryProvider>(
                      builder: (context, categoryProvider, child) {
                        return SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton(
                            onPressed: categoryProvider.isLoading ? null : onSubmit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF4ECDC4),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: categoryProvider.isLoading
                                ? const CircularProgressIndicator(color: Colors.white)
                                : Text(
                                    widget.categoryToEdit == null ? 'Add Category' : 'Update Category',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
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
