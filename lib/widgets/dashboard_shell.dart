import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../models/models.dart';
import '../providers/session_provider.dart';
import 'demerit_status_card.dart';

class DashboardShell extends StatelessWidget {
  final UserRole role;
  final String userName;
  final String title;
  final String subtitle;
  final List<Color>? headerGradient;
  final List<Widget> stats;
  final Widget body;
  final int selectedNavIndex;
  final Function(int)? onNavTap;
  final Function(String route)? onNavigate;
  final VoidCallback? onLogout;

  const DashboardShell({
    super.key,
    required this.role,
    required this.userName,
    required this.title,
    required this.subtitle,
    this.headerGradient,
    required this.stats,
    required this.body,
    this.selectedNavIndex = 0,
    this.onNavTap,
    this.onNavigate,
    this.onLogout,
  });

  void _confirmLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: const Row(
            children: [
              Icon(Icons.logout_rounded, color: AppTheme.error, size: 24),
              SizedBox(width: 8),
              Text(
                'Confirm Logout',
                style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    color: AppTheme.navy),
              ),
            ],
          ),
          content: const Text(
            'Are you sure you want to logout from your business account?',
            style: TextStyle(fontSize: 13.5, color: AppTheme.navy),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'No',
                style: TextStyle(
                    color: AppTheme.textMuted, fontWeight: FontWeight.w700),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.error,
                minimumSize: const Size(90, 40),
              ),
              onPressed: () {
                Navigator.pop(context); // Close dialog
                if (onLogout != null) {
                  onLogout!();
                }
              },
              child: const Text(
                'Yes',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        );
      },
    );
  }

  List<BottomNavigationBarItem> _getBottomNavItems() {
    if (role == UserRole.company) {
      return const [
        BottomNavigationBarItem(
          icon: Icon(Icons.storefront_rounded),
          label: 'Home',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.grid_view_rounded),
          label: 'Catalog',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.receipt_long_rounded),
          label: 'Orders',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person_rounded),
          label: 'Profile',
        ),
      ];
    }

    if (role == UserRole.transporter) {
      return const [
        BottomNavigationBarItem(
          icon: Icon(Icons.local_shipping_rounded),
          label: 'Jobs',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.map_rounded),
          label: 'Route Map',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.receipt_long_rounded),
          label: 'Orders',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person_rounded),
          label: 'Profile',
        ),
      ];
    }

    return const [
      BottomNavigationBarItem(
        icon: Icon(Icons.storefront_rounded),
        label: 'Home',
      ),
      BottomNavigationBarItem(
        icon: Icon(Icons.grid_view_rounded),
        label: 'Catalog',
      ),
      BottomNavigationBarItem(
        icon: Icon(Icons.receipt_long_rounded),
        label: 'Orders',
      ),
      BottomNavigationBarItem(
        icon: Icon(Icons.person_rounded),
        label: 'Profile',
      ),
    ];
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      backgroundColor: AppTheme.surface,
      child: SafeArea(
        child: Column(
          children: [
            // Drawer Header Profile Banner
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppTheme.navy, AppTheme.blue],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              currentAccountPicture: CircleAvatar(
                backgroundColor: Colors.white,
                child: Text(
                  userName.isNotEmpty ? userName[0].toUpperCase() : 'U',
                  style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.blue),
                ),
              ),
              accountName: Text(userName,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w800)),
              accountEmail: Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0x40FFFFFF),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      role.displayName,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
            ),

            // ROLE-SPECIFIC DRAWER MENU ITEMS
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  if (role == UserRole.company) ...[
                    // COMPANY DRAWER ITEMS
                    ListTile(
                      leading: const Icon(Icons.post_add_rounded,
                          color: AppTheme.blue),
                      title: const Text('Publish New Product',
                          style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppTheme.navy)),
                      subtitle: const Text(
                          'Create hardware product for wholesalers',
                          style: TextStyle(fontSize: 11)),
                      onTap: () {
                        Navigator.pop(context);
                        onNavigate?.call('/publish-product-company');
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.warehouse_rounded,
                          color: AppTheme.purple),
                      title: const Text('Inventory & Stock Control',
                          style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppTheme.navy)),
                      subtitle: const Text('Update hardware stock counts',
                          style: TextStyle(fontSize: 11)),
                      onTap: () {
                        Navigator.pop(context);
                        onNavigate?.call('/inventory');
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.receipt_long_rounded,
                          color: AppTheme.blue),
                      title: const Text('Wholesale Sales History',
                          style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppTheme.navy)),
                      subtitle: const Text('Sales to verified wholesalers',
                          style: TextStyle(fontSize: 11)),
                      onTap: () {
                        Navigator.pop(context);
                        onNavigate?.call('/order-history');
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.person_rounded,
                          color: AppTheme.navy),
                      title: const Text('Company Profile & Settings',
                          style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppTheme.navy)),
                      onTap: () {
                        Navigator.pop(context);
                        onNavigate?.call('/edit-profile');
                      },
                    ),
                  ] else if (role == UserRole.wholesaler) ...[
                    // WHOLESALER DRAWER ITEMS
                    ListTile(
                      leading: const Icon(Icons.shopping_bag_rounded,
                          color: AppTheme.teal),
                      title: const Text('Buy from Companies (Bulk)',
                          style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppTheme.navy)),
                      subtitle: const Text('Browse manufacturer direct catalog',
                          style: TextStyle(fontSize: 11)),
                      onTap: () {
                        Navigator.pop(context);
                        onNavigate?.call('/catalog');
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.post_add_rounded,
                          color: AppTheme.blue),
                      title: const Text('Publish Product for Retailers',
                          style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppTheme.navy)),
                      subtitle: const Text('Publish stock for shopkeepers',
                          style: TextStyle(fontSize: 11)),
                      onTap: () {
                        Navigator.pop(context);
                        onNavigate?.call('/publish-product-wholesaler');
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.warehouse_rounded,
                          color: AppTheme.purple),
                      title: const Text('Warehouse Inventory Stock',
                          style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppTheme.navy)),
                      onTap: () {
                        Navigator.pop(context);
                        onNavigate?.call('/inventory');
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.bar_chart_rounded,
                          color: AppTheme.blue),
                      title: const Text('Compare Manufacturer Prices',
                          style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppTheme.navy)),
                      onTap: () {
                        Navigator.pop(context);
                        onNavigate?.call('/compare');
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.receipt_long_rounded,
                          color: AppTheme.purple),
                      title: const Text('Purchase & Sales History',
                          style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppTheme.navy)),
                      onTap: () {
                        Navigator.pop(context);
                        onNavigate?.call('/order-history');
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.person_rounded,
                          color: AppTheme.navy),
                      title: const Text('Store / Warehouse Profile & Settings',
                          style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppTheme.navy)),
                      onTap: () {
                        Navigator.pop(context);
                        onNavigate?.call('/edit-profile');
                      },
                    ),
                  ] else if (role == UserRole.shopkeeper) ...[
                    // SHOPKEEPER DRAWER ITEMS
                    ListTile(
                      leading: const Icon(Icons.grid_view_rounded,
                          color: AppTheme.blue),
                      title: const Text('Browse Wholesalers Catalog',
                          style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppTheme.navy)),
                      subtitle: const Text('Buy tech hardware from wholesalers',
                          style: TextStyle(fontSize: 11)),
                      onTap: () {
                        Navigator.pop(context);
                        onNavigate?.call('/catalog');
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.bar_chart_rounded,
                          color: AppTheme.teal),
                      title: const Text('Compare Wholesaler Prices',
                          style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppTheme.navy)),
                      onTap: () {
                        Navigator.pop(context);
                        onNavigate?.call('/compare');
                      },
                    ),
                    ListTile(
                      leading:
                          const Icon(Icons.map_rounded, color: AppTheme.purple),
                      title: const Text('Track Active Deliveries',
                          style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppTheme.navy)),
                      onTap: () {
                        Navigator.pop(context);
                        onNavigate?.call('/map');
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.receipt_long_rounded,
                          color: AppTheme.blue),
                      title: const Text('My Purchase History',
                          style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppTheme.navy)),
                      onTap: () {
                        Navigator.pop(context);
                        onNavigate?.call('/order-history');
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.person_rounded,
                          color: AppTheme.navy),
                      title: const Text('Shop Profile & Settings',
                          style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppTheme.navy)),
                      onTap: () {
                        Navigator.pop(context);
                        onNavigate?.call('/edit-profile');
                      },
                    ),
                  ] else if (role == UserRole.transporter) ...[
                    // TRANSPORTER DRAWER ITEMS
                    ListTile(
                      leading:
                          const Icon(Icons.map_rounded, color: AppTheme.blue),
                      title: const Text('GPS Route & Active Cargo Map',
                          style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppTheme.navy)),
                      onTap: () {
                        Navigator.pop(context);
                        onNavigate?.call('/map');
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.receipt_long_rounded,
                          color: AppTheme.purple),
                      title: const Text('Completed Deliveries History',
                          style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppTheme.navy)),
                      onTap: () {
                        Navigator.pop(context);
                        onNavigate?.call('/order-history');
                      },
                    ),
                    ListTile(
                      leading: const Icon(Icons.person_rounded,
                          color: AppTheme.navy),
                      title: const Text('Driver Profile & Vehicle Settings',
                          style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppTheme.navy)),
                      onTap: () {
                        Navigator.pop(context);
                        onNavigate?.call('/edit-profile');
                      },
                    ),
                  ],
                ],
              ),
            ),
            const Divider(),

            // Logout Drawer Button
            ListTile(
              leading: const Icon(Icons.logout_rounded, color: AppTheme.error),
              title: const Text('Logout',
                  style: TextStyle(
                      fontWeight: FontWeight.w800, color: AppTheme.error)),
              onTap: () {
                Navigator.pop(context);
                _confirmLogout(context);
              },
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionProvider>();
    final user = session.profile;

    return Scaffold(
      drawer: _buildDrawer(context),
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Column(
          children: [
            // Modern Header Gradient Banner with Menu Icon & Logout Action
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: AppTheme.headerGradientDecoration(
                  colors: headerGradient ??
                      [
                        AppTheme.blue,
                        AppTheme.cyan,
                      ],
                  borderRadius: 24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Menu Drawer Button & Role Tag Badge
                        Expanded(
                          child: Row(
                            children: [
                              Builder(
                                builder: (context) {
                                  return InkWell(
                                    onTap: () =>
                                        Scaffold.of(context).openDrawer(),
                                    child: Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: const Color(0x40FFFFFF),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: const Icon(Icons.menu_rounded,
                                          color: Colors.white, size: 20),
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: const Color(0x40FFFFFF),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  role.shortTag,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  '👤 $userName',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),

                        // Top Right Logout Button with Confirmation Dialog
                        InkWell(
                          onTap: () => _confirmLogout(context),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: const Color(0x33FFFFFF),
                              borderRadius: BorderRadius.circular(10),
                              border:
                                  Border.all(color: const Color(0x4DFFFFFF)),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.logout_rounded,
                                    color: Colors.white, size: 16),
                                SizedBox(width: 6),
                                Text(
                                  'Logout',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 12.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Color(0xE6FFFFFF),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Stat Cards Row
            if (stats.isNotEmpty) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Row(
                  children: stats
                      .map((statWidget) => Expanded(child: statWidget))
                      .toList(),
                ),
              ),
            ],

            // Live Demerit Points & Account Ban Warning Card for Penalized Accounts
            if (user != null && (user.demeritPoints > 0 || user.isBanned)) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: DemeritStatusCard(user: user, compact: true),
              ),
            ],

            // Main Body Content
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: body,
              ),
            ),
          ],
        ),
      ),

      // Modern Bottom Navigation Bar
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppTheme.surface,
          border: Border(top: BorderSide(color: AppTheme.border, width: 1)),
        ),
        child: BottomNavigationBar(
          currentIndex: selectedNavIndex,
          onTap: onNavTap,
          selectedItemColor: AppTheme.blue,
          unselectedItemColor: AppTheme.textMuted,
          backgroundColor: AppTheme.surface,
          elevation: 0,
          type: BottomNavigationBarType.fixed,
          selectedLabelStyle:
              const TextStyle(fontWeight: FontWeight.w700, fontSize: 11),
          unselectedLabelStyle:
              const TextStyle(fontWeight: FontWeight.w600, fontSize: 11),
          items: _getBottomNavItems(),
        ),
      ),
    );
  }
}

// Reusable Stat Card Component
class StatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const StatCard({
    super.key,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: AppTheme.cardDecoration(borderRadius: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppTheme.textMuted,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: valueColor ?? AppTheme.navy,
            ),
          ),
        ],
      ),
    );
  }
}
