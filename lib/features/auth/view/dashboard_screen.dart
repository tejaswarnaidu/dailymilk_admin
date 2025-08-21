import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../providers/dashboard_provider.dart';
import '../../../widgets/dashboard_charts.dart';

// Feature imports
import 'package:dailymilk_admin/features/city/view/add_city_screen.dart';
import 'package:dailymilk_admin/features/city/view/list_city_screen.dart';
import 'package:dailymilk_admin/features/banner/view/add_banner_screen.dart';
import 'package:dailymilk_admin/features/banner/view/list_banner_screen.dart';
import 'package:dailymilk_admin/features/category/view/add_category_screen.dart';
import 'package:dailymilk_admin/features/category/view/list_category_screen.dart';
import 'package:dailymilk_admin/features/subcategory/view/add_subcategory_screen.dart';
import 'package:dailymilk_admin/features/subcategory/view/list_subcategory_screen.dart';
import 'package:dailymilk_admin/features/product/view/add_product_screen.dart';
import 'package:dailymilk_admin/features/product/view/list_product_screen.dart';
import 'package:dailymilk_admin/features/product/view/product_management_screen.dart';
import 'package:dailymilk_admin/features/product_attributes/view/add_product_attributes_screen.dart';
import 'package:dailymilk_admin/features/product_attributes/view/list_product_attributes_screen.dart';
import 'package:dailymilk_admin/features/collection/view/add_collection_screen.dart';
import 'package:dailymilk_admin/features/collection/view/list_collection_screen.dart';
import '../../coupon/view/add_coupon_screen.dart';
import '../../coupon/view/list_coupon_screen.dart';
import 'package:dailymilk_admin/features/deliveries/view/add_deliveries_screen.dart';
import 'package:dailymilk_admin/features/deliveries/view/list_deliveries_screen.dart';
import 'package:dailymilk_admin/features/timeslot/view/add_timeslot_screen.dart';
import 'package:dailymilk_admin/features/timeslot/view/list_timeslot_screen.dart';
import 'package:dailymilk_admin/features/normal_order/view/pending_normal_order_screen.dart' as normal;
import 'package:dailymilk_admin/features/normal_order/view/pending_normal_order_screen.dart';
import 'package:dailymilk_admin/features/normal_order/view/cancelled_normal_order_screen.dart';
import 'package:dailymilk_admin/features/subscription/view/pending_order_screen.dart';
import 'package:dailymilk_admin/features/deliveryboy/view/add_delivery_boy_screen.dart';
import 'package:dailymilk_admin/features/deliveryboy/view/list_delivery_boy_screen.dart';
import '../../orders/view/order_list_screen.dart';
import '../../orders/view/all_orders_screen.dart';
import 'package:dailymilk_admin/features/country code/view/add_country_code_screen.dart';
import 'package:dailymilk_admin/features/country code/view/list_country_code_screen.dart';
import 'package:dailymilk_admin/features/user/view/list_user_screen.dart';
import 'package:dailymilk_admin/debug_delivery_boy_test.dart';
import 'package:dailymilk_admin/features/settings/view/cloudinary_test_screen.dart';
import 'package:dailymilk_admin/features/settings/view/image_gallery_screen.dart';
import 'package:dailymilk_admin/features/settings/view/image_names_list_screen.dart';
import 'package:dailymilk_admin/features/settings/view/simple_cloudinary_test.dart';
import 'package:dailymilk_admin/features/push_notification/view/send_notification_screen.dart';
import 'package:dailymilk_admin/features/settings/view/settings_screen.dart';
import 'package:dailymilk_admin/features/profile/view/update_profile_screen.dart';
import 'package:dailymilk_admin/features/auth/controller/auth_controller.dart';
import 'package:dailymilk_admin/utils/bulk_data_import.dart';
import 'package:dailymilk_admin/tools/admin_functionality_test.dart';
import 'package:dailymilk_admin/widgets/completed_orders_dashboard_widget.dart';
import 'package:dailymilk_admin/features/orders/view/completed_order_screen.dart' as orders;
import 'package:dailymilk_admin/widgets/income_analytics_widget.dart';

// inside your Widget that has access to WidgetRef or ConsumerWidget

void someLogoutFunction(WidgetRef ref, BuildContext context) {
  ref.read(authControllerProvider).logout(context);
}

void main() {
  runApp(const DailyMilkAdminApp());
}

class DailyMilkAdminApp extends StatelessWidget {
  const DailyMilkAdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Daily Milk Delivery Admin Dashboard',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.grey[100],
      ),
      home: const DashboardPage(),
    );
  }
}

enum MenuSection {
  dashboard,
  addCity,
  listCity,
  addBanner,
  listBanner,
  addCategory,
  listCategory,
  addSubcategory,
  listSubcategory,
  bulkImport,
  addProduct,
  listProduct,
  productManagement,
  addProductAttribute,
  listProductAttributes,
  addCollection,
  listCollection,
  addCoupon,
  listCoupon,
  addDeliveries,
  listDeliveries,
  addTimeslot,
  listTimeslot,
  allOrders,
  subscriptionPendingOrder,
  subscriptionCompletedOrder,
  normalPendingOrder,
  normalCancelledOrder,
  normalCompletedOrder,
  addDeliveryBoy,
  listDeliveryBoy,
  addCountryCode,
  listCountryCode,
  paymentList,
  userList,
  pushNotification,
  settings,
  myProfile,
  cloudinaryTest,
  imageGallery,
  imageNamesList,
  simpleCloudinaryTest,
  adminFunctionalityTest,
  debugDeliveryBoy,
  logout,
}

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  bool isSidebarExpanded = true;
  MenuSection selectedSection = MenuSection.dashboard;

  void onMenuSelect(MenuSection section) {
    setState(() {
      selectedSection = section;
    });
  }

  Widget getContentWidget() {
    switch (selectedSection) {
      case MenuSection.dashboard:
        return const DashboardContent();
      case MenuSection.addCity:
        return const AddCityScreen();
      case MenuSection.listCity:
        return const ListCityScreen();
      case MenuSection.addBanner:
        return const AddBannerScreen();
      case MenuSection.listBanner:
        return const ListBannerScreen();
      case MenuSection.addCategory:
        return const AddCategoryScreen();
      case MenuSection.listCategory:
        return const ListCategoryScreen();
      case MenuSection.addSubcategory:
        return const AddSubcategoryScreen();
      case MenuSection.listSubcategory:
        return const ListSubcategoryScreen();
      case MenuSection.bulkImport:
        return const BulkDataImportScreen();
      case MenuSection.addProduct:
        return const AddProductScreen();
      case MenuSection.listProduct:
        return const ListProductScreen();
      case MenuSection.productManagement:
        return const ProductManagementScreen();
      case MenuSection.addProductAttribute:
        return const AddProductAttributesScreen();
      case MenuSection.listProductAttributes:
        return const ListProductAttributesScreen();
      case MenuSection.addCollection:
        return const AddCollectionScreen();
      case MenuSection.listCollection:
        return const ListCollectionScreen();
      case MenuSection.addCoupon:
        return const AddCouponScreen();
      case MenuSection.listCoupon:
        return const ListCouponScreen();
      case MenuSection.addDeliveries:
        return const AddDeliveriesScreen();
      case MenuSection.listDeliveries:
        return const ListDeliveriesScreen();
      case MenuSection.addTimeslot:
        return const AddTimeslotScreen();
      case MenuSection.listTimeslot:
        return const ListTimeslotScreen();
      case MenuSection.allOrders:
        return const AllOrdersScreen();
      case MenuSection.subscriptionPendingOrder:
        return const normal.PendingNormalOrderScreen();
      case MenuSection.subscriptionCompletedOrder:
        return const orders.CompletedOrderScreen();
      case MenuSection.normalPendingOrder:
        return const normal.PendingNormalOrderScreen();
      case MenuSection.normalCancelledOrder:
        return const CancelledNormalOrderScreen();
      case MenuSection.normalCompletedOrder:
        return const orders.CompletedOrderScreen();

      case MenuSection.addDeliveryBoy:
        return const AddDeliveryBoyScreen();

      case MenuSection.listDeliveryBoy:
        return const ListDeliveryBoyScreen();

      case MenuSection.debugDeliveryBoy:
        return const DebugDeliveryBoyTest();

      case MenuSection.addCountryCode:
        return const AddCountryCodeScreen();
      case MenuSection.listCountryCode:
        return const ListCountryCodeScreen();

      case MenuSection.paymentList:
        return const AddDeliveryBoyScreen();

      case MenuSection.userList:
        return const UserScreen(); // From features/user/view/list_user_screen.dart

      case MenuSection.pushNotification:
        return const SendNotificationScreen();
      case MenuSection.settings:
        return const SettingsScreen();

      case MenuSection.myProfile:
        return const UpdateProfileScreen();

      case MenuSection.cloudinaryTest:
        return const CloudinaryTestScreen();

      case MenuSection.imageGallery:
        return const ImageGalleryScreen();

      case MenuSection.imageNamesList:
        return const ImageNamesListScreen();

      case MenuSection.simpleCloudinaryTest:
        return const SimpleCloudinaryTest();

      case MenuSection.adminFunctionalityTest:
        return const AdminFunctionalityTestScreen();

      // other cases ...
      case MenuSection.logout:
        WidgetsBinding.instance.addPostFrameCallback((_) {
          // logout code here (needs ref)
        });
        return const SizedBox.shrink();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: isSidebarExpanded ? 250 : 70,
            color: Colors.blue.shade900,
            child: Sidebar(
              isExpanded: isSidebarExpanded,
              onToggle: () {
                setState(() {
                  isSidebarExpanded = !isSidebarExpanded;
                });
              },
              selectedSection: selectedSection,
              onMenuSelect: onMenuSelect,
            ),
          ),
          Expanded(
            child: Column(
              children: [
                const HeaderSection(),
                Expanded(child: getContentWidget()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class HeaderSection extends StatelessWidget {
  const HeaderSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Text(
            'Daily Milk Delivery',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.blue.shade900,
            ),
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(
              Icons.account_circle,
              size: 32,
              color: Colors.grey,
            ),
            onPressed: () {},
          ),
        ],
      ),
    );
  }
}

// Sidebar widget
class Sidebar extends StatelessWidget {
  final bool isExpanded;
  final VoidCallback onToggle;
  final MenuSection selectedSection;
  final void Function(MenuSection) onMenuSelect;

  const Sidebar({
    super.key,
    required this.isExpanded,
    required this.onToggle,
    required this.selectedSection,
    required this.onMenuSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: isExpanded ? 250 : 60,
      color: Colors.blueGrey[900],
      child: Column(
        children: [
          Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.all(8),
            child: IconButton(
              icon: Icon(
                isExpanded ? Icons.arrow_back_ios : Icons.arrow_forward_ios,
                color: Colors.white,
              ),
              onPressed: onToggle,
            ),
          ),
          Expanded(
            child: ListView(
              children: [
                _SidebarItem(
                  icon: Icons.dashboard,
                  label: 'Dashboard',
                  isExpanded: isExpanded,
                  selected: selectedSection == MenuSection.dashboard,
                  onTap: () => onMenuSelect(MenuSection.dashboard),
                ),
                _SidebarExpansionItem(
                  icon: Icons.location_city,
                  label: 'City',
                  isExpanded: isExpanded,
                  selectedSubItems: [MenuSection.addCity, MenuSection.listCity],
                  selectedSection: selectedSection,
                  subItems: const ['Add City', 'List City'],
                  onSubItemTap: (sub) {
                    if (sub == 'Add City') {
                      onMenuSelect(MenuSection.addCity);
                    } else {
                      onMenuSelect(MenuSection.listCity);
                    }
                  },
                ),
                _SidebarExpansionItem(
                  icon: Icons.photo,
                  label: 'Banner',
                  isExpanded: isExpanded,
                  selectedSubItems: [
                    MenuSection.addBanner,
                    MenuSection.listBanner,
                  ],
                  selectedSection: selectedSection,
                  subItems: const ['Add Banner', 'List Banner'],
                  onSubItemTap: (sub) {
                    if (sub == 'Add Banner') {
                      onMenuSelect(MenuSection.addBanner);
                    } else {
                      onMenuSelect(MenuSection.listBanner);
                    }
                  },
                ),
                _SidebarExpansionItem(
                  icon: Icons.category,
                  label: 'Category',
                  isExpanded: isExpanded,
                  selectedSubItems: [
                    MenuSection.addCategory,
                    MenuSection.listCategory,
                  ],
                  selectedSection: selectedSection,
                  subItems: const ['Add Category', 'List Category'],
                  onSubItemTap: (sub) {
                    if (sub == 'Add Category') {
                      onMenuSelect(MenuSection.addCategory);
                    } else {
                      onMenuSelect(MenuSection.listCategory);
                    }
                  },
                ),
                _SidebarExpansionItem(
                  icon: Icons.subdirectory_arrow_right,
                  label: 'Subcategory',
                  isExpanded: isExpanded,
                  selectedSubItems: [
                    MenuSection.addSubcategory,
                    MenuSection.listSubcategory,
                  ],
                  selectedSection: selectedSection,
                  subItems: const ['Add Subcategory', 'List Subcategory'],
                  onSubItemTap: (sub) {
                    if (sub == 'Add Subcategory') {
                      onMenuSelect(MenuSection.addSubcategory);
                    } else {
                      onMenuSelect(MenuSection.listSubcategory);
                    }
                  },
                ),
                _SidebarItem(
                  icon: Icons.upload_file,
                  label: 'Bulk Import',
                  isExpanded: isExpanded,
                  selected: selectedSection == MenuSection.bulkImport,
                  onTap: () => onMenuSelect(MenuSection.bulkImport),
                ),
                _SidebarExpansionItem(
                  icon: Icons.shopping_bag,
                  label: 'Product',
                  isExpanded: isExpanded,
                  selectedSubItems: [
                    MenuSection.addProduct,
                    MenuSection.listProduct,
                    MenuSection.productManagement,
                  ],
                  selectedSection: selectedSection,
                  subItems: const ['Add Product', 'List Product', 'Product Management'],
                  onSubItemTap: (sub) {
                    if (sub == 'Add Product') {
                      onMenuSelect(MenuSection.addProduct);
                    } else if (sub == 'List Product') {
                      onMenuSelect(MenuSection.listProduct);
                    } else if (sub == 'Product Management') {
                      onMenuSelect(MenuSection.productManagement);
                    }
                  },
                ),
                _SidebarExpansionItem(
                  icon: Icons.tune,
                  label: 'Product Attributes',
                  isExpanded: isExpanded,
                  selectedSubItems: [
                    MenuSection.addProductAttribute,
                    MenuSection.listProductAttributes,
                  ],
                  selectedSection: selectedSection,
                  subItems: const [
                    'Add Product Attribute',
                    'List Product Attributes',
                  ],
                  onSubItemTap: (sub) {
                    if (sub == 'Add Product Attribute') {
                      onMenuSelect(MenuSection.addProductAttribute);
                    } else {
                      onMenuSelect(MenuSection.listProductAttributes);
                    }
                  },
                ),
                _SidebarExpansionItem(
                  icon: Icons.collections,
                  label: 'Collection',
                  isExpanded: isExpanded,
                  selectedSubItems: [
                    MenuSection.addCollection,
                    MenuSection.listCollection,
                  ],
                  selectedSection: selectedSection,
                  subItems: const ['Add Collection', 'List Collection'],
                  onSubItemTap: (sub) {
                    if (sub == 'Add Collection') {
                      onMenuSelect(MenuSection.addCollection);
                    } else {
                      onMenuSelect(MenuSection.listCollection);
                    }
                  },
                ),
                _SidebarExpansionItem(
                  icon: Icons.card_giftcard,
                  label: 'Coupon',
                  isExpanded: isExpanded,
                  selectedSubItems: [
                    MenuSection.addCoupon,
                    MenuSection.listCoupon,
                  ],
                  selectedSection: selectedSection,
                  subItems: const ['Add Coupon', 'List Coupon'],
                  onSubItemTap: (sub) {
                    if (sub == 'Add Coupon') {
                      onMenuSelect(MenuSection.addCoupon);
                    } else {
                      onMenuSelect(MenuSection.listCoupon);
                    }
                  },
                ),
                _SidebarExpansionItem(
                  icon: Icons.local_shipping, // delivery truck icon
                  label: 'Deliveries',
                  isExpanded: isExpanded,
                  selectedSubItems: [
                    MenuSection.addDeliveries,
                    MenuSection.listDeliveries,
                  ],
                  selectedSection: selectedSection,
                  subItems: const ['Add Deliveries', 'List Deliveries'],
                  onSubItemTap: (sub) {
                    if (sub == 'Add Deliveries') {
                      onMenuSelect(MenuSection.addDeliveries);
                    } else {
                      onMenuSelect(MenuSection.listDeliveries);
                    }
                  },
                ),
                _SidebarExpansionItem(
                  icon: Icons.access_time,
                  label: 'Timeslot',
                  isExpanded: isExpanded,
                  selectedSubItems: [
                    MenuSection.addTimeslot,
                    MenuSection.listTimeslot,
                  ],
                  selectedSection: selectedSection,
                  subItems: const ['Add Timeslot', 'List Timeslot'],
                  onSubItemTap: (sub) {
                    if (sub == 'Add Timeslot') {
                      onMenuSelect(MenuSection.addTimeslot);
                    } else if (sub == 'List Timeslot') {
                      onMenuSelect(MenuSection.listTimeslot);
                    }
                  },
                ),
                _SidebarItem(
                  icon: Icons.shopping_cart,
                  label: '🛒 All Orders (NEW)',
                  isExpanded: isExpanded,
                  selected: selectedSection == MenuSection.allOrders,
                  onTap: () => onMenuSelect(MenuSection.allOrders),
                ),
                _SidebarExpansionItem(
                  icon: Icons.rocket_launch, // rocket icon for Subscription
                  label: 'Subscription Order',
                  isExpanded: isExpanded,
                  selectedSubItems: [
                    MenuSection.subscriptionPendingOrder,
                    MenuSection.subscriptionCompletedOrder,
                  ],
                  selectedSection: selectedSection,
                  subItems: const ['Pending Order', 'Completed Order'],
                  onSubItemTap: (sub) {
                    if (sub == 'Pending Order') {
                      onMenuSelect(MenuSection.subscriptionPendingOrder);
                    } else if (sub == 'Completed Order') {
                      onMenuSelect(MenuSection.subscriptionCompletedOrder);
                    }
                  },
                ),

                _SidebarExpansionItem(
                  icon: Icons.hexagon, // or any suitable icon
                  label: 'Normal Order',
                  isExpanded: isExpanded,
                  selectedSubItems: [
                    MenuSection.normalPendingOrder,
                    MenuSection.normalCancelledOrder,
                    MenuSection.normalCompletedOrder,
                  ],
                  selectedSection: selectedSection,
                  subItems: const [
                    'Pending Order',
                    'Cancelled Order',
                    'Completed Order',
                  ],
                  onSubItemTap: (sub) {
                    if (sub == 'Pending Order') {
                      onMenuSelect(MenuSection.normalPendingOrder);
                    } else if (sub == 'Cancelled Order') {
                      onMenuSelect(MenuSection.normalCancelledOrder);
                    } else if (sub == 'Completed Order') {
                      onMenuSelect(MenuSection.normalCompletedOrder);
                    }
                  },
                ),
                _SidebarExpansionItem(
                  icon: Icons.motorcycle,
                  label: 'Delivery Boy',
                  isExpanded: isExpanded,
                  selectedSubItems: [
                    MenuSection.addDeliveryBoy,
                    MenuSection.listDeliveryBoy,
                    MenuSection.debugDeliveryBoy,
                  ],
                  selectedSection: selectedSection,
                  subItems: const ['Add Delivery Boy', 'List Delivery Boy', 'Debug Delivery Boy'],
                  onSubItemTap: (sub) {
                    if (sub == 'Add Delivery Boy') {
                      onMenuSelect(MenuSection.addDeliveryBoy);
                    } else if (sub == 'List Delivery Boy') {
                      onMenuSelect(MenuSection.listDeliveryBoy);
                    } else if (sub == 'Debug Delivery Boy') {
                      onMenuSelect(MenuSection.debugDeliveryBoy);
                    }
                  },
                ),
                _SidebarExpansionItem(
                  icon: Icons.flag,
                  label: 'Country Code',
                  isExpanded: isExpanded,
                  selectedSubItems: [
                    MenuSection.addCountryCode,
                    MenuSection.listCountryCode,
                  ],
                  selectedSection: selectedSection,
                  subItems: const ['Add Country Code', 'List Country Code'],
                  onSubItemTap: (sub) {
                    if (sub == 'Add Country Code') {
                      onMenuSelect(MenuSection.addCountryCode);
                    } else if (sub == 'List Country Code') {
                      onMenuSelect(MenuSection.listCountryCode);
                    }
                  },
                ),
                // ... previous items
                _SidebarItem(
                  icon: Icons.payment,
                  label: 'Payment',
                  isExpanded: isExpanded,
                  selected: selectedSection == MenuSection.paymentList,
                  onTap: () => onMenuSelect(MenuSection.paymentList),
                ),
                _SidebarItem(
                  icon: Icons.person,
                  label: 'Users',
                  isExpanded: isExpanded,
                  selected: selectedSection == MenuSection.userList,
                  onTap: () => onMenuSelect(MenuSection.userList),
                ),
                _SidebarItem(
                  icon: Icons.notifications,
                  label: 'Push Notification',
                  isExpanded: isExpanded,
                  selected: selectedSection == MenuSection.pushNotification,
                  onTap: () => onMenuSelect(MenuSection.pushNotification),
                ),
                _SidebarItem(
                  icon: Icons.settings,
                  label: 'Settings',
                  isExpanded: isExpanded,
                  selected: selectedSection == MenuSection.settings,
                  onTap: () => onMenuSelect(MenuSection.settings),
                ),
                _SidebarItem(
                  icon: Icons.cloud_upload,
                  label: 'Cloudinary Test',
                  isExpanded: isExpanded,
                  selected: selectedSection == MenuSection.cloudinaryTest,
                  onTap: () => onMenuSelect(MenuSection.cloudinaryTest),
                ),
                _SidebarItem(
                  icon: Icons.photo_library,
                  label: 'Image Gallery',
                  isExpanded: isExpanded,
                  selected: selectedSection == MenuSection.imageGallery,
                  onTap: () => onMenuSelect(MenuSection.imageGallery),
                ),
                _SidebarItem(
                  icon: Icons.list_alt,
                  label: 'Image Names List',
                  isExpanded: isExpanded,
                  selected: selectedSection == MenuSection.imageNamesList,
                  onTap: () => onMenuSelect(MenuSection.imageNamesList),
                ),
                _SidebarItem(
                  icon: Icons.bug_report,
                  label: 'Simple Test',
                  isExpanded: isExpanded,
                  selected: selectedSection == MenuSection.simpleCloudinaryTest,
                  onTap: () => onMenuSelect(MenuSection.simpleCloudinaryTest),
                ),
                _SidebarItem(
                  icon: Icons.science,
                  label: 'Admin Test Suite',
                  isExpanded: isExpanded,
                  selected: selectedSection == MenuSection.adminFunctionalityTest,
                  onTap: () => onMenuSelect(MenuSection.adminFunctionalityTest),
                ),
                _SidebarItem(
                  icon: Icons.person,
                  label: 'My Profile',
                  isExpanded: isExpanded,
                  selected: selectedSection == MenuSection.myProfile,
                  onTap: () => onMenuSelect(MenuSection.myProfile),
                ),
                _SidebarItem(
                  icon: Icons.logout,
                  label: 'Logout',
                  isExpanded: isExpanded,
                  selected: selectedSection == MenuSection.logout,
                  onTap: () => onMenuSelect(MenuSection.logout),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isExpanded;
  final VoidCallback? onTap;
  final bool selected;

  const _SidebarItem({
    required this.icon,
    required this.label,
    required this.isExpanded,
    this.onTap,
    this.selected = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? Colors.blue.shade100 : Colors.white;
    final textColor = selected ? Colors.blue.shade900 : Colors.white;

    return ListTile(
      leading: Icon(icon, color: color),
      title: isExpanded
          ? Text(
              label,
              style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
            )
          : null,
      dense: true,
      selected: selected,
      selectedTileColor: Colors.blue.shade100,
      onTap: onTap,
    );
  }
}

class _SidebarExpansionItem extends StatefulWidget {
  final IconData icon;
  final String label;
  final bool isExpanded;
  final List<String> subItems;
  final List<MenuSection> selectedSubItems;
  final MenuSection selectedSection;
  final void Function(String) onSubItemTap;

  const _SidebarExpansionItem({
    Key? key,
    required this.icon,
    required this.label,
    required this.isExpanded,
    required this.subItems,
    required this.selectedSubItems,
    required this.selectedSection,
    required this.onSubItemTap,
  }) : super(key: key);

  @override
  State<_SidebarExpansionItem> createState() => _SidebarExpansionItemState();
}

class _SidebarExpansionItemState extends State<_SidebarExpansionItem> {
  bool expanded = false;

  @override
  void initState() {
    super.initState();
    expanded = widget.selectedSubItems.contains(widget.selectedSection);
  }

  @override
  void didUpdateWidget(covariant _SidebarExpansionItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedSubItems.contains(widget.selectedSection) !=
        oldWidget.selectedSubItems.contains(oldWidget.selectedSection)) {
      setState(() {
        expanded = widget.selectedSubItems.contains(widget.selectedSection);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSelected = widget.selectedSubItems.contains(widget.selectedSection);

    return ExpansionTile(
      leading: Icon(
        widget.icon,
        color: isSelected ? Colors.blue.shade100 : Colors.white,
      ),

      title: Text(
        widget.label,
        style: TextStyle(
          color: isSelected ? Colors.blue.shade100 : Colors.white,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),

      initiallyExpanded: expanded,
      onExpansionChanged: (val) {
        setState(() {
          expanded = val;
        });
      },
      childrenPadding: EdgeInsets.only(left: widget.isExpanded ? 40 : 0),
      children: widget.subItems.map((sub) {
        final subIndex = widget.subItems.indexOf(sub);
        final subSelected =
            widget.selectedSection == widget.selectedSubItems[subIndex];

        return ListTile(
          title: Text(
            sub,
            style: TextStyle(
              color: subSelected ? Colors.blue.shade900 : Colors.white,
              fontWeight: subSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          onTap: () => widget.onSubItemTap(sub),
          selected: subSelected,
          selectedTileColor: Colors.blue.shade100,
          dense: true,
        );
      }).toList(),
    );
  }
}

class DashboardContent extends ConsumerWidget {
  const DashboardContent({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardStatsAsync = ref.watch(dashboardStatsProvider);
    final ordersStatsAsync = ref.watch(ordersStatsProvider);
    final subscriptionStatsAsync = ref.watch(subscriptionStatsProvider);
    final inventoryStatsAsync = ref.watch(inventoryStatsProvider);
    
    return Container(
      padding: const EdgeInsets.all(20),
      color: Colors.grey[50],
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Breadcrumb
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: const [
                Text(
                  'Home',
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
                SizedBox(width: 4),
                Icon(Icons.chevron_right, size: 20, color: Colors.grey),
                SizedBox(width: 4),
                Text(
                  'Dashboard',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 20),
            
            // Status indicator
            dashboardStatsAsync.when(
              loading: () => const _LoadingIndicator(),
              error: (error, stack) => _ErrorWidget(
                error: error,
                onRetry: () => ref.refresh(dashboardStatsProvider),
              ),
              data: (stats) => _StatusIndicator(
                lastUpdated: stats['lastUpdated'],
                onRefresh: () => ref.refresh(dashboardStatsProvider),
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Income Analytics Section
            const Text(
              'Income Analytics',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 16),
            
            // Income Analytics Widget
            const IncomeAnalyticsWidget(),
            
            const SizedBox(height: 20),
            
            // Real-time Charts Section
            const Text(
              'Real-Time Analytics',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 20),
            
            // Charts Grid
            Row(
              children: [
                // Orders Distribution Chart
                Expanded(
                  child: Card(
                    elevation: 4,
                    margin: const EdgeInsets.all(8),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: ordersStatsAsync.when(
                        loading: () => const SizedBox(
                          height: 300,
                          child: Center(child: CircularProgressIndicator()),
                        ),
                        error: (error, stack) => SizedBox(
                          height: 300,
                          child: Center(
                            child: Text('Error loading orders: ${error.toString()}'),
                          ),
                        ),
                        data: (ordersData) => subscriptionStatsAsync.when(
                          loading: () => const SizedBox(
                            height: 300,
                            child: Center(child: CircularProgressIndicator()),
                          ),
                          error: (error, stack) => SizedBox(
                            height: 300,
                            child: Center(
                              child: Text('Error loading subscriptions: ${error.toString()}'),
                            ),
                          ),
                          data: (subData) => OrdersStatusChart(
                            normalOrders: {
                              'total': ordersData['total'] ?? 0,
                              'pending': ordersData['pending'] ?? 0,
                              'completed': ordersData['completed'] ?? 0,
                              'cancelled': ordersData['cancelled'] ?? 0,
                            },
                            subscriptionOrders: {
                              'total': subData['total'] ?? 0,
                              'pending': subData['pending'] ?? 0,
                              'completed': subData['completed'] ?? 0,
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                
                // Order Status Bar Chart
                Expanded(
                  child: Card(
                    elevation: 4,
                    margin: const EdgeInsets.all(8),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: ordersStatsAsync.when(
                        loading: () => const SizedBox(
                          height: 300,
                          child: Center(child: CircularProgressIndicator()),
                        ),
                        error: (error, stack) => SizedBox(
                          height: 300,
                          child: Center(
                            child: Text('Error: ${error.toString()}'),
                          ),
                        ),
                        data: (ordersData) => OrderStatusBarChart(
                          normalOrders: {
                            'pending': ordersData['pending'] ?? 0,
                            'completed': ordersData['completed'] ?? 0,
                            'cancelled': ordersData['cancelled'] ?? 0,
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 20),
            
            Row(
              children: [
                // Sales Chart
                Expanded(
                  child: Card(
                    elevation: 4,
                    margin: const EdgeInsets.all(8),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: ordersStatsAsync.when(
                        loading: () => const SizedBox(
                          height: 300,
                          child: Center(child: CircularProgressIndicator()),
                        ),
                        error: (error, stack) => SizedBox(
                          height: 300,
                          child: Center(
                            child: Text('Error: ${error.toString()}'),
                          ),
                        ),
                        data: (ordersData) => subscriptionStatsAsync.when(
                          loading: () => const SizedBox(
                            height: 300,
                            child: Center(child: CircularProgressIndicator()),
                          ),
                          error: (error, stack) => SizedBox(
                            height: 300,
                            child: Center(
                              child: Text('Error: ${error.toString()}'),
                            ),
                          ),
                          data: (subData) => SalesChart(
                            salesStats: {
                              'normalSales': ordersData['totalSales']?.toDouble() ?? 0.0,
                              'subscriptionSales': subData['totalSales']?.toDouble() ?? 0.0,
                              'totalSales': (ordersData['totalSales']?.toDouble() ?? 0.0) + 
                                          (subData['totalSales']?.toDouble() ?? 0.0),
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                
                // Inventory Chart
                Expanded(
                  child: Card(
                    elevation: 4,
                    margin: const EdgeInsets.all(8),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: inventoryStatsAsync.when(
                        loading: () => const SizedBox(
                          height: 300,
                          child: Center(child: CircularProgressIndicator()),
                        ),
                        error: (error, stack) => SizedBox(
                          height: 300,
                          child: Center(
                            child: Text('Error: ${error.toString()}'),
                          ),
                        ),
                        data: (inventoryData) => InventoryChart(stats: inventoryData),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 30),
            
            // Completed Orders Section
            const Text(
              'Recent Completed Orders',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 20),
            
            // Completed Orders Widget
            const CompletedOrdersDashboardWidget(),
            
            const SizedBox(height: 30),
            
            // Stats Cards Section
            const Text(
              'Detailed Statistics',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 20),
            
            // Stats Cards Grid
            dashboardStatsAsync.when(
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(50),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (error, stack) => Center(
                child: Column(
                  children: [
                    const Icon(Icons.error, color: Colors.red, size: 48),
                    const SizedBox(height: 16),
                    Text(
                      'Error loading detailed statistics',
                      style: TextStyle(color: Colors.red[700], fontSize: 16),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      error.toString(),
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
              ),
              data: (stats) {
                final normalOrders = stats['normalOrders'] as Map<String, int>;
                final subscriptionOrders = stats['subscriptionOrders'] as Map<String, int>;
                final salesStats = stats['salesStats'] as Map<String, double>;
                
                final dashboardStats = [
                  _StatCardData('Cities', '${stats['totalCities']}', Icons.location_city, Colors.blue),
                  _StatCardData('Banners', '${stats['totalBanners']}', Icons.image, Colors.orange),
                  _StatCardData('Categories', '${stats['totalCategories']}', Icons.category, Colors.green),
                  _StatCardData('Products', '${stats['totalProducts']}', Icons.inventory, Colors.purple),
                  _StatCardData('Users', '${stats['totalUsers']}', Icons.people, Colors.teal),
                  _StatCardData('Delivery Boys', '${stats['totalDeliveryBoys']}', Icons.delivery_dining, Colors.indigo),
                  _StatCardData('Coupons', '${stats['totalCoupons']}', Icons.local_offer, Colors.pink),
                  _StatCardData('Collections', '${stats['totalCollections']}', Icons.collections, Colors.cyan),
                  _StatCardData('Pending Orders', '${normalOrders['pending']}', Icons.pending, Colors.orange),
                  _StatCardData('Completed Orders', '${normalOrders['completed']}', Icons.check_circle, Colors.green),
                  _StatCardData('Cancelled Orders', '${normalOrders['cancelled']}', Icons.cancel, Colors.red),
                  _StatCardData('Total Revenue', '₹${salesStats['totalSales']?.toStringAsFixed(2)}', Icons.attach_money, Colors.green),
                ];
                
                return GridView.count(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisCount: 4,
                  crossAxisSpacing: 20,
                  mainAxisSpacing: 20,
                  children: dashboardStats
                      .map(
                        (stat) => _StatCard(
                          title: stat.title,
                          value: stat.value,
                          icon: stat.icon,
                          color: stat.color,
                        ),
                      )
                      .toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

// Helper Widgets
class _LoadingIndicator extends StatelessWidget {
  const _LoadingIndicator();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue[200]!),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          const SizedBox(width: 12),
          Text(
            'Loading real-time data from Firebase...',
            style: TextStyle(color: Colors.blue[700], fontSize: 14),
          ),
        ],
      ),
    );
  }
}

class _ErrorWidget extends StatelessWidget {
  final Object error;
  final VoidCallback onRetry;

  const _ErrorWidget({required this.error, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.red[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.red[200]!),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.error, color: Colors.red[600], size: 16),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Error loading data: ${error.toString()}',
              style: TextStyle(color: Colors.red[700], fontSize: 14),
            ),
          ),
          const SizedBox(width: 12),
          IconButton(
            icon: const Icon(Icons.refresh, size: 16),
            onPressed: onRetry,
            tooltip: 'Retry',
          ),
        ],
      ),
    );
  }
}

class _StatusIndicator extends StatelessWidget {
  final String lastUpdated;
  final VoidCallback onRefresh;

  const _StatusIndicator({required this.lastUpdated, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.green[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.green[200]!),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.cloud_done, color: Colors.green[600], size: 18),
          const SizedBox(width: 12),
          Text(
            '🔥 Live Firebase Data - Updated: ${DateTime.parse(lastUpdated).toLocal().toString().substring(0, 19)}',
            style: TextStyle(
              color: Colors.green[700],
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 12),
          IconButton(
            icon: const Icon(Icons.refresh, size: 18),
            onPressed: onRefresh,
            tooltip: 'Refresh all data',
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shadowColor: color.withOpacity(0.2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: [color.withOpacity(0.1), color.withOpacity(0.05)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(
                  icon,
                  color: color,
                  size: 24,
                ),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(
                    Icons.trending_up,
                    color: color,
                    size: 16,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
            const Spacer(),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCardData {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCardData(this.title, this.value, this.icon, this.color);
}
