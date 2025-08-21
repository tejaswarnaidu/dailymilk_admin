import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/collection_provider.dart';
import '../model/collection_model.dart';

class ListCollectionScreen extends StatefulWidget {
  const ListCollectionScreen({Key? key}) : super(key: key);

  @override
  State<ListCollectionScreen> createState() => _ListCollectionScreenState();
}

class _ListCollectionScreenState extends State<ListCollectionScreen> {
  int _rowsPerPage = 10;
  int _currentPage = 1;
  String _searchQuery = '';
  int _sortColumnIndex = 1; // Default sort by Collection Name
  bool _sortAscending = true;

  @override
  Widget build(BuildContext context) {
    final collectionProvider = Provider.of<CollectionProvider>(context);
    List<Collection> collections = collectionProvider.collections;

    // Filter by search query
    if (_searchQuery.isNotEmpty) {
      collections = collections.where((c) {
        final searchLower = _searchQuery.toLowerCase();
        return c.name.toLowerCase().contains(searchLower) ||
            c.city.toLowerCase().contains(searchLower) ||
            c.products.any((p) => p.toLowerCase().contains(searchLower));
      }).toList();
    }

    // Sort collections
    collections.sort((a, b) {
      int cmp;
      switch (_sortColumnIndex) {
        case 0:
          cmp = collections.indexOf(a).compareTo(collections.indexOf(b));
          break;
        case 1:
          cmp = a.name.toLowerCase().compareTo(b.name.toLowerCase());
          break;
        case 2:
          cmp = a.city.toLowerCase().compareTo(b.city.toLowerCase());
          break;
        case 3:
          cmp = a.products.join(', ').toLowerCase().compareTo(b.products.join(', ').toLowerCase());
          break;
        case 4:
          cmp = a.status.toLowerCase().compareTo(b.status.toLowerCase());
          break;
        default:
          cmp = 0;
      }
      return _sortAscending ? cmp : -cmp;
    });

    // Pagination calculations
    final totalEntries = collections.length;
    final totalPages = (totalEntries / _rowsPerPage).ceil();
    final startIndex = (_currentPage - 1) * _rowsPerPage;
    final endIndex = (_currentPage * _rowsPerPage).clamp(0, totalEntries);
    final pagedCollections = collections.sublist(startIndex, endIndex);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Collections'),
        actions: [
          TextButton.icon(
            onPressed: () => Navigator.pushNamed(context, '/add-collection'),
            icon: const Icon(Icons.add, color: Colors.white),
            label: const Text('Add Collection', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: Container(
        color: Colors.grey[200],
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Breadcrumb
            Row(
              children: const [
                Text('Home', style: TextStyle(fontSize: 16, color: Colors.grey)),
                SizedBox(width: 4),
                Icon(Icons.chevron_right, size: 20, color: Colors.grey),
                SizedBox(width: 4),
                Text('List Collection', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 16),

            // Controls: Show entries and Search
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Show entries dropdown
                Row(
                  children: [
                    const Text('Show entries:'),
                    const SizedBox(width: 8),
                    DropdownButton<int>(
                      value: _rowsPerPage,
                      items: [5, 10, 15, 20]
                          .map((num) => DropdownMenuItem(value: num, child: Text('$num')))
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() {
                            _rowsPerPage = val;
                            _currentPage = 1; // Reset page when rows per page changes
                          });
                        }
                      },
                    ),
                  ],
                ),

                // Search box
                SizedBox(
                  width: 250,
                  child: TextField(
                    decoration: const InputDecoration(
                      hintText: 'Search...',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                    ),
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value.trim();
                        _currentPage = 1; // Reset page on new search
                      });
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Data Table
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  sortAscending: _sortAscending,
                  sortColumnIndex: _sortColumnIndex,
                  columns: [
                    DataColumn(
                      label: const Text('Sr No'),
                      onSort: (index, ascending) => _onSort(index, ascending),
                    ),
                    DataColumn(
                      label: const Text('Collection Name'),
                      onSort: (index, ascending) => _onSort(index, ascending),
                    ),
                    DataColumn(
                      label: const Text('City'),
                      onSort: (index, ascending) => _onSort(index, ascending),
                    ),
                    DataColumn(
                      label: const Text('Products'),
                      onSort: (index, ascending) => _onSort(index, ascending),
                    ),
                    DataColumn(
                      label: const Text('Status'),
                      onSort: (index, ascending) => _onSort(index, ascending),
                    ),
                    const DataColumn(label: Text('Action')),
                  ],
                  rows: pagedCollections.asMap().entries.map((entry) {
                    final idx = startIndex + entry.key + 1;
                    final c = entry.value;
                    return DataRow(
                      cells: [
                        DataCell(Text('$idx')),
                        DataCell(Text(c.name)),
                        DataCell(Text(c.city)),
                        DataCell(Text(c.products.join(', '))),
                        DataCell(Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: c.status.toLowerCase() == 'publish'
                                ? Colors.green.shade300
                                : Colors.grey.shade400,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(c.status),
                        )),
                        DataCell(
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.teal),
                            onPressed: () {
                              // TODO: Navigate to edit collection page
                            },
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),

            // Footer: Entries info and pagination
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Showing ${startIndex + 1} to $endIndex of $totalEntries entries'),
                Row(
                  children: [
                    TextButton(
                      onPressed: _currentPage == 1
                          ? null
                          : () {
                        setState(() {
                          _currentPage--;
                        });
                      },
                      child: const Text('Previous'),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '$_currentPage',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: _currentPage == totalPages || totalPages == 0
                          ? null
                          : () {
                        setState(() {
                          _currentPage++;
                        });
                      },
                      child: const Text('Next'),
                    ),
                  ],
                )
              ],
            )
          ],
        ),
      ),
    );
  }

  void _onSort(int columnIndex, bool ascending) {
    setState(() {
      _sortColumnIndex = columnIndex;
      _sortAscending = ascending;
    });
  }
}
