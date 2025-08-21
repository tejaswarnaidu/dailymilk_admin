import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../services/cloudinary_firestore_service.dart';
import 'package:flutter/services.dart';

class ImageGalleryScreen extends StatefulWidget {
  const ImageGalleryScreen({super.key});

  @override
  State<ImageGalleryScreen> createState() => _ImageGalleryScreenState();
}

class _ImageGalleryScreenState extends State<ImageGalleryScreen> {
  final CloudinaryFirestoreService _cloudinaryService = CloudinaryFirestoreService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String _selectedFolder = 'all';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  final List<String> _folders = [
    'all',
    'dailymilk/products',
    'dailymilk/categories',
    'dailymilk/banners',
    'dailymilk/users',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Copied to clipboard: ${text.length > 50 ? '${text.substring(0, 50)}...' : text}'),
        backgroundColor: Colors.green,
      ),
    );
  }

  Stream<List<Map<String, dynamic>>> _getImagesStream() {
    Query query = _firestore
        .collection('cloudinary_images')
        .where('isActive', isEqualTo: true)
        .orderBy('uploadedAt', descending: true);

    if (_selectedFolder != 'all') {
      query = query.where('folder', isEqualTo: _selectedFolder);
    }

    return query.snapshots().map((snapshot) {
      List<Map<String, dynamic>> images = snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return data;
      }).toList();

      // Apply search filter
      if (_searchQuery.isNotEmpty) {
        images = images.where((image) {
          final fileName = (image['cloudinary']?['original_filename'] ?? '').toString().toLowerCase();
          final publicId = (image['publicId'] ?? '').toString().toLowerCase();
          final query = _searchQuery.toLowerCase();
          return fileName.contains(query) || publicId.contains(query);
        }).toList();
      }

      return images;
    });
  }

  Widget _buildImageCard(Map<String, dynamic> imageData) {
    final cloudinaryData = imageData['cloudinary'] as Map<String, dynamic>? ?? {};
    final secureUrl = imageData['secureUrl'] ?? '';
    final publicId = imageData['publicId'] ?? '';
    final originalFilename = cloudinaryData['original_filename'] ?? 'Unknown';
    final uploadedAt = imageData['uploadedAt'] as Timestamp?;
    final folder = imageData['folder'] ?? '';
    final width = cloudinaryData['width'] ?? 0;
    final height = cloudinaryData['height'] ?? 0;
    final bytes = cloudinaryData['bytes'] ?? 0;
    final format = cloudinaryData['format'] ?? '';

    // Generate different sized URLs
    final thumbnailUrl = _cloudinaryService.getThumbnailUrl(secureUrl);
    final mediumUrl = _cloudinaryService.getMediumUrl(secureUrl);

    return Card(
      margin: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image preview
          Container(
            height: 200,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
            ),
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
              child: Image.network(
                thumbnailUrl,
                fit: BoxFit.cover,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return const Center(child: CircularProgressIndicator());
                },
                errorBuilder: (context, error, stackTrace) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error, color: Colors.red, size: 32),
                        Text('Failed to load image', style: TextStyle(color: Colors.red)),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),

          // Image details
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  originalFilename,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  'Folder: $folder',
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
                Text(
                  'Size: ${width}x$height • ${(bytes / 1024).toStringAsFixed(1)} KB',
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
                Text(
                  'Format: ${format.toUpperCase()}',
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
                if (uploadedAt != null)
                  Text(
                    'Uploaded: ${_formatDate(uploadedAt.toDate())}',
                    style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  ),

                const SizedBox(height: 8),

                // Action buttons
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    _buildActionChip(
                      'Copy URL',
                      Icons.copy,
                      () => _copyToClipboard(secureUrl),
                      Colors.blue,
                    ),
                    _buildActionChip(
                      'Copy Thumbnail',
                      Icons.photo_size_select_small,
                      () => _copyToClipboard(thumbnailUrl),
                      Colors.green,
                    ),
                    _buildActionChip(
                      'Copy Medium',
                      Icons.photo_size_select_large,
                      () => _copyToClipboard(mediumUrl),
                      Colors.orange,
                    ),
                    _buildActionChip(
                      'View',
                      Icons.open_in_new,
                      () => _viewImageFullScreen(secureUrl, originalFilename),
                      Colors.purple,
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                // URLs section (collapsible)
                ExpansionTile(
                  title: const Text('URLs', style: TextStyle(fontSize: 12)),
                  children: [
                    _buildUrlRow('Original:', secureUrl),
                    _buildUrlRow('Thumbnail:', thumbnailUrl),
                    _buildUrlRow('Medium:', mediumUrl),
                    _buildUrlRow('Public ID:', publicId),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionChip(String label, IconData icon, VoidCallback onTap, Color color) {
    return ActionChip(
      label: Text(label, style: const TextStyle(fontSize: 11)),
      avatar: Icon(icon, size: 14),
      onPressed: onTap,
      backgroundColor: color.withOpacity(0.1),
      side: BorderSide(color: color),
    );
  }

  Widget _buildUrlRow(String label, String url) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
          ),
          Expanded(
            child: SelectableText(
              url,
              style: const TextStyle(fontSize: 10, fontFamily: 'monospace'),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.copy, size: 16),
            onPressed: () => _copyToClipboard(url),
            tooltip: 'Copy $label',
          ),
        ],
      ),
    );
  }

  void _viewImageFullScreen(String imageUrl, String filename) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 800, maxHeight: 600),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppBar(
                title: Text(filename),
                automaticallyImplyLeading: false,
                actions: [
                  IconButton(
                    icon: const Icon(Icons.copy),
                    onPressed: () => _copyToClipboard(imageUrl),
                    tooltip: 'Copy URL',
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              Expanded(
                child: InteractiveViewer(
                  child: Image.network(
                    imageUrl,
                    fit: BoxFit.contain,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return const Center(child: CircularProgressIndicator());
                    },
                    errorBuilder: (context, error, stackTrace) {
                      return const Center(
                        child: Text('Failed to load image', style: TextStyle(color: Colors.red)),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }

  Widget _buildFilterControls() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: const InputDecoration(
                      labelText: 'Search images...',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                      });
                    },
                  ),
                ),
                const SizedBox(width: 16),
                DropdownButton<String>(
                  value: _selectedFolder,
                  items: _folders.map((folder) {
                    return DropdownMenuItem(
                      value: folder,
                      child: Text(folder == 'all' ? 'All Folders' : folder),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedFolder = value ?? 'all';
                    });
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsCard(List<Map<String, dynamic>> images) {
    final totalImages = images.length;
    final totalSize = images.fold<int>(0, (sum, image) {
      final bytes = image['cloudinary']?['bytes'] ?? 0;
      return sum + (bytes as int);
    });

    final folderCounts = <String, int>{};
    for (final image in images) {
      final folder = image['folder'] ?? 'unknown';
      folderCounts[folder] = (folderCounts[folder] ?? 0) + 1;
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Image Statistics',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _buildStatItem('Total Images', totalImages.toString(), Icons.image),
                const SizedBox(width: 24),
                _buildStatItem('Total Size', '${(totalSize / 1024 / 1024).toStringAsFixed(2)} MB', Icons.storage),
              ],
            ),
            const SizedBox(height: 12),
            Text('By Folder:', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: folderCounts.entries.map((entry) {
                return Chip(
                  label: Text('${entry.key}: ${entry.value}'),
                  backgroundColor: Colors.blue.withOpacity(0.1),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.blue),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Firestore Image Gallery'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => setState(() {}),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter controls
          _buildFilterControls(),

          // Content
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: _getImagesStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error, color: Colors.red, size: 64),
                        const SizedBox(height: 16),
                        Text('Error loading images: ${snapshot.error}'),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => setState(() {}),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }

                final images = snapshot.data ?? [];

                if (images.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.image_not_supported, size: 64, color: Colors.grey),
                        const SizedBox(height: 16),
                        Text(
                          _searchQuery.isNotEmpty
                              ? 'No images found matching "$_searchQuery"'
                              : 'No images found in Firestore',
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Upload some images through the Add Product or Cloudinary Test screen',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  );
                }

                return Column(
                  children: [
                    // Statistics
                    _buildStatsCard(images),

                    // Images grid
                    Expanded(
                      child: GridView.builder(
                        padding: const EdgeInsets.all(16),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          mainAxisSpacing: 16,
                          crossAxisSpacing: 16,
                          childAspectRatio: 0.8,
                        ),
                        itemCount: images.length,
                        itemBuilder: (context, index) {
                          return _buildImageCard(images[index]);
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          showDialog(
            context: context,
            builder: (context) => _buildImageNamesDialog(),
          );
        },
        icon: const Icon(Icons.list),
        label: const Text('Show Names List'),
      ),
    );
  }

  Widget _buildImageNamesDialog() {
    return Dialog(
      child: Container(
        width: 600,
        height: 500,
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'All Image Names',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const Divider(),
            Expanded(
              child: StreamBuilder<List<Map<String, dynamic>>>(
                stream: _getImagesStream(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final images = snapshot.data ?? [];
                  if (images.isEmpty) {
                    return const Center(
                      child: Text('No images found'),
                    );
                  }

                  return ListView.builder(
                    itemCount: images.length,
                    itemBuilder: (context, index) {
                      final image = images[index];
                      final filename = image['cloudinary']?['original_filename'] ?? 'Unknown';
                      final publicId = image['publicId'] ?? '';
                      final secureUrl = image['secureUrl'] ?? '';
                      final folder = image['folder'] ?? '';

                      return ListTile(
                        leading: CircleAvatar(
                          backgroundImage: NetworkImage(
                            _cloudinaryService.getThumbnailUrl(secureUrl),
                          ),
                          onBackgroundImageError: (_, __) {},
                          child: const Icon(Icons.image),
                        ),
                        title: Text(filename),
                        subtitle: Text('$folder\n$publicId'),
                        isThreeLine: true,
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.copy, size: 18),
                              onPressed: () => _copyToClipboard(secureUrl),
                              tooltip: 'Copy URL',
                            ),
                            IconButton(
                              icon: const Icon(Icons.open_in_new, size: 18),
                              onPressed: () => _viewImageFullScreen(secureUrl, filename),
                              tooltip: 'View Full Size',
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Close'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
