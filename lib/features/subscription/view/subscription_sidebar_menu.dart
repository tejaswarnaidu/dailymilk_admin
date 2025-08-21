import 'package:flutter/material.dart';

class SubscriptionSidebarMenu extends StatefulWidget {
  final int selectedIndex;
  final Function(int) onItemSelected;

  const SubscriptionSidebarMenu({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
  });

  @override
  State<SubscriptionSidebarMenu> createState() => _SubscriptionSidebarMenuState();
}

class _SubscriptionSidebarMenuState extends State<SubscriptionSidebarMenu> {
  bool _subscriptionExpanded = true;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 250,
      color: Colors.grey[100],
      child: ListView(
        children: [
          const DrawerHeader(child: Text('Admin Panel')),
          ExpansionTile(
            leading: const Icon(Icons.rocket_launch, color: Colors.teal),
            title: const Text("Subscription Order"),
            initiallyExpanded: _subscriptionExpanded,
            onExpansionChanged: (val) {
              setState(() => _subscriptionExpanded = val);
            },
            children: [
              ListTile(
                selected: widget.selectedIndex == 0,
                title: const Text("Pending Order"),
                onTap: () => widget.onItemSelected(0),
              ),
              ListTile(
                selected: widget.selectedIndex == 1,
                title: const Text("Completed Order"),
                onTap: () => widget.onItemSelected(1),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
