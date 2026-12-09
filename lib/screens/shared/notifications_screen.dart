
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../theme/app_theme.dart';
import '../../models/market_order.dart';
import '../../providers/session_provider.dart';
import '../../services/order_service.dart';

class NotificationsScreen extends StatelessWidget {
  final VoidCallback? onHomeTap;
  final VoidCallback? onProfileTap;

  const NotificationsScreen({
    super.key,
    this.onHomeTap,
    this.onProfileTap,
  });

  // Calculate notification time
  String _timeAgo(DateTime dateTime) {
    final diff = DateTime.now().difference(dateTime);

    if (diff.inMinutes < 60) {
      return '${diff.inMinutes < 1 ? 2 : diff.inMinutes}m ago';
    } else if (diff.inHours < 24) {
      return '${diff.inHours}h ago';
    } else {
      return '${diff.inDays}d ago';
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<SessionProvider>().profile;
    final orderService = OrderService();

    if (profile == null) {
      return Scaffold(
        backgroundColor: const Color(0xFFF5F8FF),
        appBar: AppBar(title: const Text('Notifications')),
        body: const Center(
          child: CircularProgressIndicator(
            color: AppTheme.blue,
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F8FF),

      // App Bar
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F8FF),
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Notifications',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: AppTheme.navy,
            letterSpacing: -0.3,
          ),
        ),
      ),

      // Notifications Body
      body: StreamBuilder<List<MarketOrder>>(
        stream: orderService.watchOrdersForUser(profile),

        builder: (context, snapshot) {
          final orders = snapshot.data ?? [];

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      size: 45,
                      color: AppTheme.error,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Unable to load notifications',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.navy,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${snapshot.error}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(
                color: AppTheme.blue,
              ),
            );
          }

          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // Main Notifications Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.navy.withValues(alpha: 0.045),
                        blurRadius: 18,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),

                  child: Column(
                    children: [

                      // 1. Delivery Notification
                      _buildNotificationItem(
                        icon: Icons.favorite_rounded,
                        bgColor: const Color(0xFFFFF0E3),
                        iconColor: const Color(0xFFF28C28),
                        title: 'Order #SL12345',
                        subtitle: 'Out for delivery',
                        timeText: '2m ago',
                      ),

                      _notificationDivider(),

                      // 2. Wholesale Price Notification
                      _buildNotificationItem(
                        icon: Icons.settings_rounded,
                        bgColor: const Color(0xFFE3F2FF),
                        iconColor: const Color(0xFF1675D1),
                        title: 'New wholesale price',
                        subtitle: 'on Electronics',
                        timeText: '1h ago',
                      ),

                      _notificationDivider(),

                      // 3. Account Approved Notification
                      _buildNotificationItem(
                        icon: Icons.person_rounded,
                        bgColor: const Color(0xFFDCFCE7),
                        iconColor: const Color(0xFF168849),
                        title: 'Account Approved',
                        subtitle: 'Welcome to StockLink!',
                        timeText: '2h ago',
                      ),

                      _notificationDivider(),

                      // 4. Special Discount Notification
                      _buildNotificationItem(
                        icon: Icons.shield_rounded,
                        bgColor: const Color(0xFFFFE5E8),
                        iconColor: const Color(0xFFDC3545),
                        title: 'Special Discount',
                        subtitle: 'Flat 20% Off',
                        timeText: '1d ago',
                      ),

                      // Dynamic Firebase Order Notifications
                      ...orders.map((order) {
                        final isSeller =
                            profile.role == 'company' ||
                                profile.role == 'wholesaler';

                        final orderId =
                        order.id.substring(
                          0,
                          order.id.length > 8
                              ? 8
                              : order.id.length,
                        ).toUpperCase();

                        String title = 'Order #$orderId';
                        String subtitle =
                            'Order status updated to ${order.status}';

                        Color iconColor = Colors.orange;
                        Color bgColor = const Color(0xFFFFF7ED);

                        IconData iconData =
                            Icons.local_shipping_outlined;

                        if (order.isDispatched) {
                          subtitle = 'Out for delivery';
                          iconData = Icons.local_shipping_rounded;
                          bgColor = const Color(0xFFFFF0E3);
                          iconColor = Colors.orange;
                        } else if (order.isDelivered) {
                          subtitle = 'Package successfully delivered';
                          iconData = Icons.task_alt_rounded;
                          bgColor = const Color(0xFFDCFCE7);
                          iconColor = AppTheme.success;
                        } else if (order.isPending) {
                          subtitle = isSeller
                              ? 'New order requires confirmation'
                              : 'Order placed pending confirmation';

                          iconData = Icons.schedule_rounded;
                          bgColor = const Color(0xFFFEF3C7);
                          iconColor = AppTheme.warning;
                        }

                        return Column(
                          children: [
                            _notificationDivider(),

                            _buildNotificationItem(
                              icon: iconData,
                              bgColor: bgColor,
                              iconColor: iconColor,
                              title: title,
                              subtitle: subtitle,
                              timeText: _timeAgo(order.createdAt),
                            ),
                          ],
                        );
                      }),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Small Footer Text
                Center(
                  child: Text(
                    'You are all caught up!',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.textMuted.withValues(alpha: 0.8),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),

      // Bottom Navigation Bar
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: AppTheme.navy.withValues(alpha: 0.06),
              blurRadius: 15,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 10,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [

                _buildNavItem(
                  icon: Icons.home_rounded,
                  label: 'Home',
                  selected: false,
                  onTap: onHomeTap ?? () {
                    if (Navigator.canPop(context)) {
                      Navigator.pop(context);
                    }
                  },
                ),

                _buildNavItem(
                  icon: Icons.notifications_rounded,
                  label: 'Notifications',
                  selected: true,
                  onTap: () {},
                ),

                _buildNavItem(
                  icon: Icons.person_outline_rounded,
                  label: 'Profile',
                  selected: false,
                  onTap: onProfileTap ?? () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Profile navigation is not configured.',
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Notification Divider
  Widget _notificationDivider() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 12),
      child: Divider(
        height: 1,
        thickness: 0.7,
        color: Color(0xFFF0F2F6),
      ),
    );
  }

  // Notification Item Widget
  Widget _buildNotificationItem({
    required IconData icon,
    required Color bgColor,
    required Color iconColor,
    required String title,
    required String subtitle,
    required String timeText,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [

          // Colored Notification Icon
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: bgColor,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: iconColor,
              size: 22,
            ),
          ),

          const SizedBox(width: 14),

          // Notification Information
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13.5,
                    height: 1.25,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.navy,
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    height: 1.3,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.navy,
                  ),
                ),

                const SizedBox(height: 3),

                Text(
                  timeText,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Bottom Navigation Item
  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final color = selected ? AppTheme.blue : AppTheme.navy;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 3,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 23,
              color: color,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: selected
                    ? FontWeight.w800
                    : FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
