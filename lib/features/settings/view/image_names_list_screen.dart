import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../services/image_listing_service.dart';

class ImageNamesListScreen extends StatefulWidget {
  const ImageNamesListScreen({super.key});

  @override
  State<ImageNamesListScreen> createState() => _ImageNamesListScreenState();
}

class _ImageNamesListScreenState extends State<ImageNamesListScreen> {
  final ImageListingService _imageService = ImageListingService();
  final TextEditingController _searchController = TextEditingController();

  List<Map<String, String>> _allImages = [];
  List<Map<String, String>> _filteredImages = [];
  bool _isLoading = true;
  String _searchQuery = '';
  String _selectedType = 'all';

  final List<String> _types = [
    'all',
    'Cloudinary Storage',
    'Product',
    'Category',
    'Subcategory',
    'Banner',
    'User Profile',
  ];

  @override
  void initState() {
    super.initState();
    _loadImages();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadImages() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final images = await _imageService.getImageNamesList();
      setState(() {
        _allImages = images;
        _filteredImages = images;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error loading images: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _filterImages() {
    setState(() {
      _filteredImages = _allImages.where((image) {
        // Filter by type
        bool typeMatch = _selectedType == 'all' ||
                        image['source']?.contains(_selectedType.split(' ').first) == true;

        // Filter by search query
        bool searchMatch = _searchQuery.isEmpty ||
                          image['name']?.toLowerCase().contains(_searchQuery.toLowerCase()) == true ||
                          image['url']?.toLowerCase().contains(_searchQuery.toLowerCase()) == true;

        return typeMatch && searchMatch;
      }).toList();
    });
  }

  void _copyToClipboard(String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Copied $label to clipboard'),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _copyAllNames() {
    final names = _filteredImages.map((image) => image['name'] ?? '').join('\n');
    _copyToClipboard(names, 'all image names');
  }

  void _copyAllUrls() {
    final urls = _filteredImages.map((image) => image['url'] ?? '').join('\n');
    _copyToClipboard(urls, 'all image URLs');
  }

  Widget _buildFilterControls() {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  flex: 2,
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
                      _filterImages();
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    decoration: const InputDecoration(
                      labelText: 'Filter by type',
                      border: OutlineInputBorder(),
                    ),
                    value: _selectedType,
                    items: _types.map((type) {
                      return DropdownMenuItem(
                        value: type,
                        child: Text(type == 'all' ? 'All Types' : type),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedType = value ?? 'all';
                      });
                      _filterImages();
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: _filteredImages.isEmpty ? null : _copyAllNames,
                  icon: const Icon(Icons.copy, size: 16),
                  label: const Text('Copy All Names'),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: _filteredImages.isEmpty ? null : _copyAllUrls,
                  icon: const Icon(Icons.link, size: 16),
                  label: const Text('Copy All URLs'),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: _loadImages,
                  icon: const Icon(Icons.refresh, size: 16),
                  label: const Text('Refresh'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsCard() {
    final totalImages = _allImages.length;
    final filteredCount = _filteredImages.length;

    final typeCounts = <String, int>{};
    for (final image in _allImages) {
      final source = image['source'] ?? 'Unknown';
      final type = source.split(' ').first;
      typeCounts[type] = (typeCounts[type] ?? 0) + 1;
    }

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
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
                _buildStatChip('Total Images', totalImages.toString(), Colors.blue),
                const SizedBox(width: 8),
                _buildStatChip('Filtered', filteredCount.toString(), Colors.green),
              ],
            ),
            const SizedBox(height: 12),
            Text('By Type:', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: typeCounts.entries.map((entry) {
                return Chip(
                  label: Text('${entry.key}: ${entry.value}', style: const TextStyle(fontSize: 11)),
                  backgroundColor: Colors.grey.withOpacity(0.1),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatChip(String label, String value, Color color) {
    return Chip(
      label: Text('$label: $value'),
      backgroundColor: color.withOpacity(0.1),
      side: BorderSide(color: color),
    );
  }

  Widget _buildImageListItem(Map<String, String> image, int index) {
    final name = image['name'] ?? 'Unknown';
    final url = image['url'] ?? '';
    final source = image['source'] ?? 'Unknown';
    final folder = image['folder'] ?? '';

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          radius: 24,
          backgroundColor: Colors.grey[200],
          child: url.isNotEmpty
              ? ClipOval(
                  child: Image.network(
                    url,
                    width: 48,
                    height: 48,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(Icons.broken_image, color: Colors.red);
                    },
                  ),
                )
              : const Icon(Icons.image, color: Colors.grey),
        ),
        title: Text(
          name,
          style: const TextStyle(fontWeight: FontWeight.bold),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Source: $source', style: const TextStyle(fontSize: 12)),
            if (folder.isNotEmpty) Text('Folder: $folder', style: const TextStyle(fontSize: 11, color: Colors.grey)),
            Text(
              url,
              style: const TextStyle(fontSize: 10, fontFamily: 'monospace', color: Colors.blue),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.copy, size: 18),
              onPressed: () => _copyToClipboard(name, 'image name'),
              tooltip: 'Copy Name',
            ),
            IconButton(
              icon: const Icon(Icons.link, size: 18),
              onPressed: () => _copyToClipboard(url, 'image URL'),
              tooltip: 'Copy URL',
            ),
          ],
        ),
        isThreeLine: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Image Names List'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Filter controls
          _buildFilterControls(),

          // Statistics
          if (!_isLoading) _buildStatsCard(),

          const SizedBox(height: 8),

          // Content
          Expanded(
            child: _isLoading
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text('Loading images from Firestore...'),
                      ],
                    ),
                  )
                : _filteredImages.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.image_not_supported, size: 64, color: Colors.grey),
                            const SizedBox(height: 16),
                            Text(
                              _searchQuery.isNotEmpty
                                  ? 'No images found matching "$_searchQuery"'
                                  : 'No images found in Firestore',
                              style: const TextStyle(fontSize: 16),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Upload some images through Add Product or use Cloudinary Test',
                              style: TextStyle(color: Colors.grey),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton.icon(
                              onPressed: _loadImages,
                              icon: const Icon(Icons.refresh),
                              label: const Text('Refresh'),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount: _filteredImages.length,
                        itemBuilder: (context, index) {
                          return _buildImageListItem(_filteredImages[index], index);
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: _filteredImages.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => _buildBulkCopyDialog(),
                );
              },
              icon: const Icon(Icons.content_copy),
              label: const Text('Bulk Copy'),
            )
          : null,
    );
  }

  Widget _buildBulkCopyDialog() {
    final names = _filteredImages.map((image) => image['name'] ?? '').join('\n');
    final urls = _filteredImages.map((image) => image['url'] ?? '').join('\n');
    final namesWithUrls = _filteredImages.map((image) {
      return '${image['name']} | ${image['url']}';
    }).join('\n');

    return Dialog(
      child: Container(
        width: 600,
        height: 500,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Bulk Copy Options',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const Divider(),
            Text('Found ${_filteredImages.length} images'),
            const SizedBox(height: 16),

            // Copy options
            ListTile(
              leading: const Icon(Icons.list),
              title: const Text('Copy All Names'),
              subtitle: const Text('One name per line'),
              trailing: const Icon(Icons.copy),
              onTap: () {
                _copyToClipboard(names, 'all names');
                Navigator.of(context).pop();
              },
            ),
            ListTile(
              leading: const Icon(Icons.link),
              title: const Text('Copy All URLs'),
              subtitle: const Text('One URL per line'),
              trailing: const Icon(Icons.copy),
              onTap: () {
                _copyToClipboard(urls, 'all URLs');
                Navigator.of(context).pop();
              },
            ),
            ListTile(
              leading: const Icon(Icons.table_chart),
              title: const Text('Copy Names with URLs'),
              subtitle: const Text('Format: Name | URL'),
              trailing: const Icon(Icons.copy),
              onTap: () {
                _copyToClipboard(namesWithUrls, 'names with URLs');
                Navigator.of(context).pop();
              },
            ),

            const SizedBox(height: 16),
            const Text('Preview:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(8),
                  child: SelectableText(
                    _filteredImages.take(10).map((image) => image['name'] ?? '').join('\n') +
                        (_filteredImages.length > 10 ? '\n... and ${_filteredImages.length - 10} more' : ''),
                    style: const TextStyle(
                      fontSize: 11,
                      fontFamily: 'monospace',
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
