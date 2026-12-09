import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/dashboard_shell.dart';
import '../../models/models.dart';
import '../../providers/session_provider.dart';
import '../../services/catalog_service.dart';

class WholesalerDashboard extends StatelessWidget {
  final Function(String route)? onNavigate;
  final Function(Product product)? onSelectProduct;
  final VoidCallback? onLogout;

  const WholesalerDashboard({
    super.key,
    this.onNavigate,
    this.onSelectProduct,
    this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionProvider>();
    final profile = session.profile;
    final wholesalerName = profile?.businessName.isNotEmpty == true
        ? profile!.businessName
        : (profile?.displayName.isNotEmpty == true
            ? profile!.displayName
            : 'Ali Traders');

    final catalogService = CatalogService();

    return StreamBuilder<List<Product>>(
      stream: catalogService.watchProducts(),
      builder: (context, snapshot) {
        final products = snapshot.data ?? [];

        return DashboardShell(
          role: UserRole.wholesaler,
          userName: wholesalerName,
          title: 'Welcome Back,',
          subtitle: wholesalerName,
          headerGradient: const [AppTheme.navy, AppTheme.blue],
          onNavigate: onNavigate,
          onLogout: onLogout,
          stats: [
            StatCard(label: 'Products', value: '${products.isNotEmpty ? products.length : 58}'),
            const StatCard(
                label: 'Orders',
                value: '23',
                valueColor: AppTheme.teal),
          ],
          selectedNavIndex: 0,
          onNavTap: (index) {
            if (onNavigate == null) return;
            if (index == 1) onNavigate!('/catalog');
            if (index == 2) onNavigate!('/orders');
            if (index == 3) onNavigate!('/profile');
          },
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Suppliers Section
                OverflowBar(
                  alignment: MainAxisAlignment.spaceBetween,
                  spacing: 8,
                  overflowSpacing: 6,
                  children: [
                    const Text(
                      'Top Suppliers',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.navy,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => onNavigate?.call('/catalog'),
                      child: const Text('View All >', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.blue)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Suppliers Horizontal Row
                Row(
                  children: [
                    _buildSupplierCard('Global\nIndustries', AppTheme.blue, Icons.precision_manufacturing_rounded),
                    const SizedBox(width: 10),
                    _buildSupplierCard('TechWorld', AppTheme.teal, Icons.memory_rounded),
                    const SizedBox(width: 10),
                    _buildSupplierCard('Mega\nStore', AppTheme.purple, Icons.store_rounded),
                  ],
                ),
                const SizedBox(height: 18),

                // Primary Action Button "Browse Products"
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.teal,
                    minimumSize: const Size.fromHeight(52),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: () => onNavigate?.call('/catalog'),
                  icon: const Icon(Icons.storefront_rounded, size: 20),
                  label: const Text('Browse Products', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: 18),

                // Recent Orders Section
                OverflowBar(
                  alignment: MainAxisAlignment.spaceBetween,
                  spacing: 8,
                  overflowSpacing: 6,
                  children: [
                    const Text(
                      'Recent Orders',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.navy,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => onNavigate?.call('/orders'),
                      child: const Text('View All >', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.blue)),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Recent Order Card (#SL12246, Rs. 120,000, Processing)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: AppTheme.cardDecoration(),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '#SL12246',
                              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: AppTheme.navy),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Rs. 120,000',
                              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: AppTheme.blue),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                        decoration: BoxDecoration(
                          color: const Color(0xFFCCFBF1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          'Processing',
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.teal),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // Wholesale Management Options
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: AppTheme.cardDecoration(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Wholesale Management',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.navy,
                        ),
                      ),
                      const SizedBox(height: 14),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(backgroundColor: AppTheme.blue),
                        onPressed: () => onNavigate?.call('/publish-product-wholesaler'),
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('+ Add Wholesale Listing'),
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: () => onNavigate?.call('/inventory'),
                        icon: const Icon(Icons.inventory_2_outlined),
                        label: const Text('Manage Wholesale Inventory'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSupplierCard(String name, Color badgeColor, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: AppTheme.cardDecoration(),
        child: Column(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: badgeColor.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: badgeColor, size: 22),
            ),
            const SizedBox(height: 8),
            Text(
              name,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: AppTheme.navy),
            ),
          ],
        ),
      ),
    );
  }
}
