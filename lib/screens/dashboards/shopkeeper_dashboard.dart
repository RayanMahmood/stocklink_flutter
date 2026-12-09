import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../theme/app_theme.dart';
import '../../widgets/dashboard_shell.dart';
import '../../models/models.dart';
import '../../providers/cart_provider.dart';
import '../../providers/session_provider.dart';

class ShopkeeperDashboard extends StatelessWidget {
  final Function(String route)? onNavigate;
  final VoidCallback? onLogout;

  const ShopkeeperDashboard({
    super.key,
    this.onNavigate,
    this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionProvider>();
    final cart = context.watch<CartProvider>();
    final profile = session.profile;
    final shopName = profile?.businessName.isNotEmpty == true
        ? profile!.businessName
        : (profile?.displayName.isNotEmpty == true
            ? profile!.displayName
            : 'Raja Store');

    return DashboardShell(
      role: UserRole.shopkeeper,
      userName: shopName,
      title: 'Welcome Back,',
      subtitle: shopName,
      headerGradient: const [AppTheme.purple, AppTheme.blue],
      onNavigate: onNavigate,
      onLogout: onLogout,
      stats: const [
        StatCard(label: 'Orders', value: '12'),
        StatCard(
            label: 'Total Spent',
            value: 'Rs. 85,000',
            valueColor: AppTheme.blue),
      ],
      selectedNavIndex: 0,
      onNavTap: (index) {
        if (onNavigate == null) return;
        if (index == 1) onNavigate!('/catalog');
        if (index == 2) onNavigate!('/orders');
        if (index == 3) onNavigate!('/profile');
      },
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
          // "Best Prices Compare & Save More" Promo Banner Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.blue, AppTheme.cyan],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.blue.withValues(alpha: 0.25),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Best Prices Wholesale',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white70),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Compare & Save More',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Colors.white),
                      ),
                      const SizedBox(height: 8),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppTheme.blue,
                          minimumSize: const Size(120, 36),
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                        ),
                        onPressed: () => onNavigate?.call('/compare'),
                        child: const Text('Compare Prices ➔', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                const Icon(Icons.shopping_cart_rounded, size: 54, color: Colors.white24),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Popular Categories Header
          OverflowBar(
            alignment: MainAxisAlignment.spaceBetween,
            spacing: 8,
            overflowSpacing: 6,
            children: [
              const Text(
                'Popular Categories',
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

          // Popular Categories 3-Card Row (Electronics, Fashion, Home)
          Row(
            children: [
              _buildCategoryCard('Electronics', Icons.laptop_mac_rounded, AppTheme.blue),
              const SizedBox(width: 10),
              _buildCategoryCard('Fashion', Icons.checkroom_rounded, AppTheme.blue),
              const SizedBox(width: 10),
              _buildCategoryCard('Home', Icons.home_rounded, AppTheme.blue),
            ],
          ),
          const SizedBox(height: 18),

          // Retailer Operations Actions
          Container(
            padding: const EdgeInsets.all(20),
            decoration: AppTheme.cardDecoration(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Retailer Operations',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.navy,
                  ),
                ),
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  onPressed: () => onNavigate?.call('/catalog'),
                  icon: const Text('🏪', style: TextStyle(fontSize: 18)),
                  label: const Text('Browse Wholesale Catalogue'),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () => onNavigate?.call('/compare'),
                  icon: const Text('📊', style: TextStyle(fontSize: 18)),
                  label: const Text('Compare Supplier Wholesale Prices'),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () => onNavigate?.call('/orders'),
                  icon: const Text('🚚', style: TextStyle(fontSize: 18)),
                  label: const Text('My Orders & Delivery Tracking'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Quick Cart Preview Box
          Container(
            padding: const EdgeInsets.all(16),
            decoration: AppTheme.cardDecoration(
              color: const Color(0xFFEFF6FF),
              borderColor: const Color(0xFFBFDBFE),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Ready to checkout?',
                        style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: AppTheme.navy,
                            fontSize: 14),
                      ),
                      Text(
                        cart.isEmpty
                            ? 'Your shopping cart is empty'
                            : '${cart.count} item(s) in cart (Rs ${cart.subtotal.toStringAsFixed(0)})',
                        style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(100, 40),
                  ),
                  onPressed: () => onNavigate?.call('/cart'),
                  child: const Text('View Cart'),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

  Widget _buildCategoryCard(String title, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: AppTheme.cardDecoration(),
        child: Column(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.navy),
            ),
          ],
        ),
      ),
    );
  }
}
