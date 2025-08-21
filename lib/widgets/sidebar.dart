import 'package:flutter/material.dart';
import '../tools/image_fix_tool.dart';
import '../tools/mass_image_updater.dart';
import '../tools/quick_image_fix.dart';
import '../tools/direct_image_populator.dart';
import '../tools/connection_test.dart';
import '../teja_integration/home_screen_integration.dart';
import '../features/deals/view/deal_management_screen.dart';
import '../features/settings/view/admin_settings_screen.dart';
import '../tools/integration_test.dart';

class Sidebar extends StatelessWidget {
  const Sidebar({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF4ECDC4), Color(0xFF44A08D)],
              ),
            ),
            child: Text(
              'DailyMilk Admin',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ExpansionTile(
            leading: CircleAvatar(
              backgroundColor: Colors.blue,
              child: const Icon(Icons.inventory_2, color: Colors.white),
            ),
            title: const Text('Products'),
            children: [
              ListTile(
                leading: const Icon(Icons.add),
                title: const Text('Add Product'),
                onTap: () {
                  Navigator.pushNamed(context, '/add-product');
                },
              ),
              ListTile(
                leading: const Icon(Icons.list),
                title: const Text('List Products'),
                onTap: () {
                  Navigator.pushNamed(context, '/list-products');
                },
              ),
            ],
          ),
          ExpansionTile(
            leading: CircleAvatar(
              backgroundColor: Colors.lightGreen,
              child: const Text('P', style: TextStyle(color: Colors.white)),
            ),
            title: const Text('Product Attributes'),
            children: [
              ListTile(
                title: const Text('Add Product Attr.'),
                onTap: () {
                  Navigator.pushNamed(context, '/add-product-attribute');
                },
              ),
              ListTile(
                title: const Text('List Product Attr.'),
                onTap: () {
                  Navigator.pushNamed(context, '/list-product-attributes');
                },
              ),
            ],
          ),
          ExpansionTile(
            leading: CircleAvatar(
              backgroundColor: Colors.orange,
              child: const Icon(
                Icons.local_fire_department,
                color: Colors.white,
              ),
            ),
            title: const Text('Deals'),
            children: [
              ListTile(
                leading: const Icon(Icons.add_shopping_cart),
                title: const Text('Manage Deals'),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const DealManagementScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
          ExpansionTile(
            leading: CircleAvatar(
              backgroundColor: Colors.purple,
              child: const Icon(Icons.image, color: Colors.white),
            ),
            title: const Text('Images & Media'),
            children: [
              ListTile(
                leading: const Icon(Icons.build),
                title: const Text('Image Fix Tool'),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ImageFixTool(),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.update),
                title: const Text('Mass Image Updater'),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const MassImageUpdater(),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.flash_on),
                title: const Text('Quick Image Fix'),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const QuickImageFixWidget(),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.upload_file),
                title: const Text('Direct Image Populator'),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const DirectImagePopulator(),
                    ),
                  );
                },
              ),
            ],
          ),
          ExpansionTile(
            leading: CircleAvatar(
              backgroundColor: Colors.indigo,
              child: const Icon(Icons.phone_android, color: Colors.white),
            ),
            title: const Text('Teja App Preview'),
            children: [
              ListTile(
                leading: const Icon(Icons.home),
                title: const Text('Home Screen Preview'),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const TejaHomeScreenIntegration(),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.network_check),
                title: const Text('Connection Test'),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ConnectionTestScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
          ExpansionTile(
            leading: CircleAvatar(
              backgroundColor: Colors.teal,
              child: const Icon(Icons.settings, color: Colors.white),
            ),
            title: const Text('Settings'),
            children: [
              ListTile(
                leading: const Icon(Icons.admin_panel_settings),
                title: const Text('Admin Settings'),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AdminSettingsScreen(),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.science),
                title: const Text('Integration Tests'),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const IntegrationTestScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
