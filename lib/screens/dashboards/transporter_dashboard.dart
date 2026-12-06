import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../models/models.dart';
import '../../providers/session_provider.dart';
import '../../services/order_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/dashboard_shell.dart';

class TransporterDashboard extends StatefulWidget {
  final Function(String route)? onNavigate;
  final VoidCallback? onLogout;

  const TransporterDashboard({
    super.key,
    this.onNavigate,
    this.onLogout,
  });

  @override
  State<TransporterDashboard> createState() => _TransporterDashboardState();
}

class _TransporterDashboardState extends State<TransporterDashboard> {
  final OrderService _orderService = OrderService();

  Future<void> _callReceiver(BuildContext context, String phoneNumber) async {
    final trimmed = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '').trim();
    if (trimmed.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content:
              Text('Receiver phone number is not available for this order.'),
          backgroundColor: AppTheme.error,
        ),
      );
      return;
    }

    final Uri launchUri = Uri(
      scheme: 'tel',
      path: trimmed,
    );

    try {
      if (await canLaunchUrl(launchUri)) {
        await launchUrl(launchUri);
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Opening phone dialer for $trimmed...')),
          );
          await launchUrl(launchUri, mode: LaunchMode.externalApplication);
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not open phone dialer: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionProvider>();
    final profile = session.profile;
    final driverName = profile?.displayName.isNotEmpty == true
        ? profile!.displayName
        : 'FastTrack Logistics';
    final vehicle = profile?.businessName.isNotEmpty == true
        ? profile!.businessName
        : 'Registered Delivery Vehicle';
    final city = profile?.city.isNotEmpty == true ? profile!.city : 'Islamabad';

    return StreamBuilder<List<MarketOrder>>(
      stream: profile != null
          ? _orderService.watchOrdersForUser(profile)
          : const Stream.empty(),
      builder: (context, snapshot) {
        final orders = snapshot.data ?? [];
        final activeOrders = orders
            .where((o) => o.isDispatched || o.isPending || o.isConfirmed)
            .toList();
        final completedOrders = orders.where((o) => o.isDelivered).toList();

        return DashboardShell(
          role: UserRole.transporter,
          userName: driverName,
          title: 'Driver Dashboard',
          subtitle: 'Deliver More, Earn More • $city',
          headerGradient: const [AppTheme.navy, AppTheme.blue],
          onNavigate: widget.onNavigate,
          onLogout: widget.onLogout,
          stats: [
            StatCard(
              label: 'Assigned orders',
              value: '${activeOrders.length} Active',
              valueColor: AppTheme.purple,
            ),
            StatCard(
              label: 'Delivered so far',
              value: '${completedOrders.length} Orders',
              valueColor: AppTheme.success,
            ),
          ],
          selectedNavIndex: 0,
          onNavTap: (index) {
            if (widget.onNavigate == null) return;
            if (index == 1) widget.onNavigate!('/map');
            if (index == 2) widget.onNavigate!('/orders');
            if (index == 3) widget.onNavigate!('/profile');
          },
          body: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Metric Cards Row (8 Deliveries, 120 km Today)
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: AppTheme.cardDecoration(),
                        child: Column(
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: const BoxDecoration(
                                color: Color(0xFFEFF6FF),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.local_shipping_rounded, color: AppTheme.blue, size: 20),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${activeOrders.isNotEmpty ? activeOrders.length : 8}',
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppTheme.navy),
                            ),
                            const Text('Deliveries', style: TextStyle(fontSize: 11, color: AppTheme.textMuted)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: AppTheme.cardDecoration(),
                        child: Column(
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: const BoxDecoration(
                                color: Color(0xFFE0F2FE),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.alt_route_rounded, color: AppTheme.cyan, size: 20),
                            ),
                            const SizedBox(height: 6),
                            const Text('120 km', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppTheme.navy)),
                            const Text('Today', style: TextStyle(fontSize: 11, color: AppTheme.textMuted)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Live GPS Route Mini Map Card with "Go to Location ->"
                Container(
                  decoration: AppTheme.cardDecoration(),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    children: [
                      Container(
                        height: 130,
                        width: double.infinity,
                        color: const Color(0xFFF1F5F9),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            CustomPaint(painter: _MiniRouteMapPainter()),
                            Center(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                children: [
                                  const Icon(Icons.location_on_rounded, color: Colors.orange, size: 28),
                                  Container(width: 80, height: 3, color: AppTheme.blue),
                                  const Icon(Icons.local_shipping_rounded, color: AppTheme.blue, size: 32),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Active Delivery', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: AppTheme.navy)),
                                Text(
                                  activeOrders.isNotEmpty
                                      ? '#${activeOrders.first.id.substring(0, activeOrders.first.id.length > 8 ? 8 : activeOrders.first.id.length).toUpperCase()}'
                                      : '#DLV-001',
                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.blue),
                                ),
                              ],
                            ),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFEFF6FF),
                                foregroundColor: AppTheme.blue,
                                minimumSize: const Size(120, 38),
                                elevation: 0,
                              ),
                              onPressed: () => widget.onNavigate?.call('/map'),
                              child: const Text('Go to Location ➔', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // Driver Personal Profile & Demerit Points Card
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: AppTheme.cardDecoration(borderRadius: 22),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const CircleAvatar(
                            radius: 30,
                            backgroundColor: AppTheme.purple,
                            child: Icon(Icons.person_rounded,
                                color: Colors.white, size: 36),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        driverName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                            fontSize: 17,
                                            fontWeight: FontWeight.w900,
                                            color: AppTheme.navy),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    const Icon(Icons.star_rounded,
                                        color: Color(0xFFF59E0B), size: 18),
                                    const Text('5.0',
                                        style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w900,
                                            color: AppTheme.navy)),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(vehicle,
                                    style: const TextStyle(
                                        fontSize: 12,
                                        color: AppTheme.textMuted)),
                                const SizedBox(height: 4),
                                Text('Registered City: $city',
                                    style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppTheme.navy)),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      const Divider(height: 1),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Demerit Points Status',
                                  style: TextStyle(
                                      fontSize: 11,
                                      color: AppTheme.textMuted,
                                      fontWeight: FontWeight.w600)),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  Icon(
                                    (profile?.demeritPoints ?? 0) >= 5
                                        ? Icons.warning_amber_rounded
                                        : (profile?.demeritPoints ?? 0) >= 1
                                            ? Icons.shield_outlined
                                            : Icons.shield_rounded,
                                    color: (profile?.demeritPoints ?? 0) >= 5
                                        ? AppTheme.error
                                        : (profile?.demeritPoints ?? 0) >= 1
                                            ? AppTheme.warning
                                            : AppTheme.success,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 4),
                                  Text('${profile?.demeritPoints ?? 0} / 5 Demerit Points',
                                      style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w800,
                                          color: AppTheme.navy)),
                                ],
                              ),
                            ],
                          ),
                          DecoratedBox(
                            decoration: BoxDecoration(
                              color: (profile?.demeritPoints ?? 0) >= 5
                                  ? const Color(0xFFFEF2F2)
                                  : (profile?.demeritPoints ?? 0) >= 1
                                      ? const Color(0xFFFFFBEB)
                                      : const Color(0xFFECFDF5),
                              borderRadius:
                                  const BorderRadius.all(Radius.circular(10)),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 5),
                              child: Text(
                                (profile?.demeritPoints ?? 0) >= 5
                                    ? 'STATUS: BAN WARNING'
                                    : (profile?.demeritPoints ?? 0) >= 1
                                        ? 'HEALTH: ATTENTION NEEDED'
                                        : 'PROFILE HEALTH: EXCELLENT',
                                style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w900,
                                    color: (profile?.demeritPoints ?? 0) >= 5
                                        ? AppTheme.error
                                        : (profile?.demeritPoints ?? 0) >= 1
                                            ? AppTheme.warning
                                            : AppTheme.success,
                                    letterSpacing: 0.5),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),

                // Active Orders Section
                const Text(
                  'Active Delivery Orders',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.navy,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Orders assigned to your delivery area or vehicle',
                  style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
                ),
                const SizedBox(height: 10),

                if (activeOrders.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: AppTheme.cardDecoration(),
                    child: const Column(
                      children: [
                        Icon(Icons.local_shipping_outlined,
                            size: 48, color: AppTheme.textMuted),
                        SizedBox(height: 12),
                        Text(
                          'No active delivery assignments.',
                          style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.navy),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'New delivery requests will appear here dynamically as orders are placed.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: 12, color: AppTheme.textMuted),
                        ),
                      ],
                    ),
                  )
                else
                  ...activeOrders.map((order) {
                    final receiverPhone = order.buyerPhone.isNotEmpty
                        ? order.buyerPhone
                        : 'Phone not provided';
                    final receiverName = order.buyerName.isNotEmpty
                        ? order.buyerName
                        : (order.buyerBusinessName.isNotEmpty
                            ? order.buyerBusinessName
                            : 'Customer');

                    return Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      padding: const EdgeInsets.all(18),
                      decoration: AppTheme.cardDecoration(
                        borderColor: AppTheme.blue,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                  'ORDER REF: #${order.id.substring(0, order.id.length > 8 ? 8 : order.id.length).toUpperCase()}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w900,
                                      color: AppTheme.blue,
                                      fontSize: 13.5)),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                    color: AppTheme.blue,
                                    borderRadius: BorderRadius.circular(8)),
                                child: Text(order.status.toUpperCase(),
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Dynamic Receiver Info Box
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppTheme.surfaceElevated,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.person_pin_circle_rounded,
                                        color: AppTheme.blue, size: 18),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        'Receiver: $receiverName',
                                        style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w800,
                                            color: AppTheme.navy),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Text('📞 Phone: $receiverPhone',
                                    style: const TextStyle(
                                        fontSize: 12, color: AppTheme.navy)),
                                const SizedBox(height: 6),
                                Text('🏢 Supplier: ${order.sellerName}',
                                    style: const TextStyle(
                                        fontSize: 12, color: AppTheme.navy)),
                                Text(
                                    '📍 Destination: ${order.deliveryAddress.isNotEmpty ? order.deliveryAddress : "Address provided on map"} (${order.deliveryCity})',
                                    style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: AppTheme.navy)),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),

                          Text('📦 Items: ${order.items.length} item(s)',
                              style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.navy)),
                          Text(
                              'Order Total: Rs ${order.total.toStringAsFixed(0)}',
                              style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w900,
                                  color: AppTheme.purple)),
                          const SizedBox(height: 14),

                          // Call Receiver & Map Action Row
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppTheme.success,
                                    minimumSize: const Size.fromHeight(42),
                                  ),
                                  onPressed: () =>
                                      _callReceiver(context, order.buyerPhone),
                                  icon: const Icon(Icons.phone_in_talk_rounded,
                                      size: 18),
                                  label: const Text('Call Receiver',
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold)),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppTheme.purple,
                                    minimumSize: const Size.fromHeight(42),
                                  ),
                                  onPressed: () =>
                                      widget.onNavigate?.call('/map'),
                                  icon: const Icon(Icons.map_rounded, size: 18),
                                  label: const Text('Live Map',
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold)),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  }),
                const SizedBox(height: 20),

                // Delivered Orders History
                const Text(
                  'Delivered Orders History',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.navy,
                  ),
                ),
                const SizedBox(height: 10),

                if (completedOrders.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: AppTheme.cardDecoration(),
                    child: const Text(
                      'No completed delivery history yet.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppTheme.textMuted, fontSize: 13),
                    ),
                  )
                else
                  ...completedOrders.map((order) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: AppTheme.cardDecoration(),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                  '#${order.id.substring(0, order.id.length > 8 ? 8 : order.id.length).toUpperCase()}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      color: AppTheme.navy,
                                      fontSize: 13)),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFECFDF5),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Text(
                                  'DELIVERED',
                                  style: TextStyle(
                                      color: AppTheme.success,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text('👤 Customer: ${order.buyerName}',
                              style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.navy)),
                          Text('📍 City: ${order.deliveryCity}',
                              style: const TextStyle(
                                  fontSize: 12, color: AppTheme.textMuted)),
                          const SizedBox(height: 6),
                          Text('Total: Rs ${order.total.toStringAsFixed(0)}',
                              style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.purple)),
                        ],
                      ),
                    );
                  }),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _MiniRouteMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = const Color(0xFFE2E8F0)
      ..strokeWidth = 1.0;

    const spacing = 28.0;
    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
