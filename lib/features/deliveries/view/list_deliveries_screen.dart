import 'package:flutter/material.dart';
import 'package:dailymilk_admin/features/deliveries/view/add_deliveries_screen.dart';

class Delivery {
  final int id;
  final String title;
  final int digit;
  final String status;

  Delivery(this.id, this.title, this.digit, this.status);
}

class ListDeliveriesScreen extends StatefulWidget {
  const ListDeliveriesScreen({super.key});

  @override
  State<ListDeliveriesScreen> createState() => _ListDeliveriesScreenState();
}

class _ListDeliveriesScreenState extends State<ListDeliveriesScreen> {
  List<Delivery> _deliveries = [
    Delivery(1, '10 Deliveries', 10, 'Publish'),
    Delivery(2, 'Monthly Subscription', 30, 'Unpublish'),
    Delivery(3, '15 Deliveries', 15, 'Publish'),
    Delivery(4, 'Weekly Plan', 7, 'Publish'),
  ];

  List<Delivery> _filteredDeliveries = [];

  int _rowsPerPage = 10;
  String _searchText = '';

  @override
  void initState() {
    super.initState();
    _filteredDeliveries = List.from(_deliveries);
  }

  void _filterDeliveries(String query) {
    setState(() {
      _searchText = query;
      if (query.isEmpty) {
        _filteredDeliveries = List.from(_deliveries);
      } else {
        _filteredDeliveries = _deliveries
            .where((d) =>
        d.title.toLowerCase().contains(query.toLowerCase()) ||
            d.status.toLowerCase().contains(query.toLowerCase()) ||
            d.digit.toString().contains(query))
            .toList();
      }
    });
  }

  void _deleteDelivery(int id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm Delete'),
        content: const Text('Are you sure you want to delete this delivery?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () {
                setState(() {
                  _deliveries.removeWhere((d) => d.id == id);
                  _filterDeliveries(_searchText); // refresh filter
                });
                Navigator.of(ctx).pop();
              },
              child: const Text('Delete', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Breadcrumb + Add button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: const [
                  Text('Home', style: TextStyle(color: Colors.grey)),
                  SizedBox(width: 5),
                  Icon(Icons.chevron_right, size: 16, color: Colors.grey),
                  SizedBox(width: 5),
                  Text('List Deliveries', style: TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.lightBlue),
                icon: const Icon(Icons.add, color: Colors.white),
                label: const Text('Add Deliveries', style: TextStyle(color: Colors.white)),
                onPressed: () {
                  // Navigate to Add Deliveries screen
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const AddDeliveriesScreen()),
                  );
                },
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Controls row (Show entries + Search)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Show entries dropdown
              Row(
                children: [
                  const Text('Show '),
                  DropdownButton<int>(
                    value: _rowsPerPage,
                    items: [5, 10, 15, 20]
                        .map((e) => DropdownMenuItem(value: e, child: Text('$e')))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() {
                          _rowsPerPage = val;
                        });
                      }
                    },
                  ),
                  const Text(' entries'),
                ],
              ),

              // Search bar
              SizedBox(
                width: 200,
                child: TextField(
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    hintText: 'Search',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  onChanged: _filterDeliveries,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Data table
          Expanded(
            child: SingleChildScrollView(
              child: DataTable(
                columns: const [
                  DataColumn(label: Text('Sr No'), numeric: true),
                  DataColumn(label: Text('Deliveries Title'), tooltip: 'Sort by Title'),
                  DataColumn(label: Text('Deliveries Digit'), numeric: true),
                  DataColumn(label: Text('Deliveries Status')),
                  DataColumn(label: Text('Action')),
                ],
                rows: _filteredDeliveries.take(_rowsPerPage).map((d) {
                  return DataRow(cells: [
                    DataCell(Text(d.id.toString())),
                    DataCell(Text(d.title)),
                    DataCell(Text(d.digit.toString())),
                    DataCell(Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: d.status.toLowerCase() == 'publish' ? Colors.green : Colors.grey,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(d.status, style: const TextStyle(color: Colors.white)),
                    )),
                    DataCell(Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.cyan),
                          onPressed: () {
                            // TODO: implement edit functionality
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () {
                            _deleteDelivery(d.id);
                          },
                        ),
                      ],
                    )),
                  ]);
                }).toList(),
              ),
            ),
          ),

          // Footer info + pagination (simple)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                  'Showing 1 to ${_filteredDeliveries.length < _rowsPerPage ? _filteredDeliveries.length : _rowsPerPage} of ${_filteredDeliveries.length} entries'),
              Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios),
                    onPressed: null, // disable for now
                    color: Colors.grey,
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.green,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: const Text('1', style: TextStyle(color: Colors.white)),
                  ),
                  IconButton(
                    icon: const Icon(Icons.arrow_forward_ios),
                    onPressed: null, // disable for now
                    color: Colors.grey,
                  ),
                ],
              )
            ],
          )
        ],
      ),
    );
  }
}
