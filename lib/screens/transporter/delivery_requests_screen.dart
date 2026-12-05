import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/app_theme.dart';
import '../../core/formatters.dart';
import '../../models/b2b_models.dart';
import '../../models/market_order.dart';
import '../../providers/session_provider.dart';
import '../../services/order_service.dart';
import '../../widgets/empty_state.dart';
import '../shared/order_map_screen.dart';

class DeliveryRequestsScreen extends StatelessWidget {
  const DeliveryRequestsScreen({super.key});

  Future<void> _makePhoneCall(String phoneNumber) async {
    final cleanNumber = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');
    if (cleanNumber.isEmpty) return;
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: cleanNumber,
    );
    try {
      await launchUrl(launchUri);
    } catch (e) {
      debugPrint('Could not launch phone dialer: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<SessionProvider>().profile;
    final orderService = OrderService();

    if (profile == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Transporter & Delivery Requests'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () {
            if (Navigator.canPop(context)) {
              Navigator.pop(context);
            }
          },
        ),
      ),
      body: StreamBuilder<List<MarketOrder>>(
        stream: orderService.watchOrdersForUser(profile),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return EmptyState(
              icon: Icons.cloud_off,
              title: 'Requests unavailable',
              message: '${snapshot.error}',
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final deliveries = snapshot.data!
              .where((o) => o.fulfillment == 'delivery' && !o.isCancelled)
              .toList();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'Available Transporter Dispatch Jobs',
                style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    color: AppTheme.navy),
              ),
              const SizedBox(height: 8),
              ...MockData.sampleJobs.map((job) => Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                job.jobId,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 15,
                                    color: AppTheme.blue),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color:
                                      AppTheme.success.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  'Payout: ${Formatters.money(job.payout)}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 12,
                                      color: AppTheme.success),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text('📦 Cargo: ${job.cargoDetails}',
                              style: const TextStyle(
                                  fontSize: 13, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 4),
                          Text('📍 Pickup: ${job.pickupLocation}',
                              style: const TextStyle(
                                  fontSize: 12, color: AppTheme.textMuted)),
                          const SizedBox(height: 2),
                          Text('🏁 Destination: ${job.deliveryDestination}',
                              style: const TextStyle(
                                  fontSize: 12, color: AppTheme.textMuted)),
                          const SizedBox(height: 2),
                          Text('📏 Distance: ${job.distance}',
                              style: const TextStyle(
                                  fontSize: 12, color: AppTheme.textMuted)),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                      content: Text(
                                          'Accepted dispatch job ${job.jobId}! Payout: ${Formatters.money(job.payout)}')),
                                );
                              },
                              icon: const Icon(Icons.check_circle_rounded,
                                  size: 16),
                              label: const Text('Accept Delivery Job'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )),
              const SizedBox(height: 16),
              const Text(
                'Live Network Orders Delivery',
                style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    color: AppTheme.navy),
              ),
              const SizedBox(height: 8),
              if (deliveries.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    'No active network delivery orders at the moment.',
                    style: TextStyle(fontSize: 13, color: AppTheme.textMuted),
                  ),
                )
              else
                ...deliveries.map((order) => Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Order #${order.id.substring(0, 8).toUpperCase()}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 16,
                                    color: AppTheme.navy,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: order.isDelivered
                                        ? const Color(0xFF16A34A)
                                        : AppTheme.blue,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    order.status.toUpperCase(),
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Seller: ${order.sellerName.isNotEmpty ? order.sellerName : "Company Supplier"}',
                              style: const TextStyle(
                                  fontSize: 13, fontWeight: FontWeight.w600),
                            ),
                            Text(
                              'Customer: ${order.buyerName.isNotEmpty ? order.buyerName : "Buyer"}${order.buyerBusinessName.isNotEmpty ? " (${order.buyerBusinessName})" : ""}',
                              style: const TextStyle(fontSize: 13),
                            ),
                            if (order.buyerPhone.isNotEmpty)
                              Text(
                                'Phone: ${order.buyerPhone}',
                                style: const TextStyle(fontSize: 13),
                              ),
                            const SizedBox(height: 10),

                            // Delivery Address Callout
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(10),
                                border:
                                    Border.all(color: const Color(0xFFE2E8F0)),
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(
                                    Icons.location_on_outlined,
                                    size: 18,
                                    color: AppTheme.blue,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Delivery Address:\n${order.deliveryAddress.isNotEmpty ? order.deliveryAddress : "Address provided on contact"} (${order.deliveryCity})',
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                        color: AppTheme.navy,
                                        height: 1.3,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Transporter Action Buttons Row (Call Customer, Live Map)
                            Row(
                              children: [
                                if (order.buyerPhone.isNotEmpty)
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: () =>
                                          _makePhoneCall(order.buyerPhone),
                                      icon: const Icon(Icons.phone_rounded,
                                          size: 16, color: AppTheme.teal),
                                      label: const Text('Call Receiver',
                                          style: TextStyle(
                                              fontSize: 11.5,
                                              color: AppTheme.teal,
                                              fontWeight: FontWeight.bold)),
                                      style: OutlinedButton.styleFrom(
                                        side: const BorderSide(
                                            color: AppTheme.teal),
                                      ),
                                    ),
                                  ),
                                if (order.buyerPhone.isNotEmpty)
                                  const SizedBox(width: 8),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              OrderMapScreen(order: order),
                                        ),
                                      );
                                    },
                                    icon: const Icon(Icons.map_rounded,
                                        size: 16, color: AppTheme.blue),
                                    label: const Text('Route Map',
                                        style: TextStyle(
                                            fontSize: 11.5,
                                            color: AppTheme.blue,
                                            fontWeight: FontWeight.bold)),
                                    style: OutlinedButton.styleFrom(
                                      side: const BorderSide(
                                          color: AppTheme.blue),
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const Divider(height: 24),

                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Delivery Fee: ${Formatters.money(order.deliveryCharge)}',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppTheme.textMuted,
                                  ),
                                ),
                                Text(
                                  'Order Total: ${Formatters.money(order.total)}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 15,
                                    color: AppTheme.blue,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            if (!order.isDelivered) ...[
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  onPressed: () async {
                                    try {
                                      await orderService.updateOrderStatus(
                                        order.id,
                                        'delivered',
                                        transporterId: profile.uid,
                                      );
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                                'Delivery marked as completed!'),
                                          ),
                                        );
                                      }
                                    } catch (e) {
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content:
                                                Text('Error: ${e.toString()}'),
                                            backgroundColor: Colors.red,
                                          ),
                                        );
                                      }
                                    }
                                  },
                                  icon: const Icon(
                                      Icons.check_circle_outline_rounded,
                                      size: 18),
                                  label: const Text('Mark Delivery Completed'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF16A34A),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    )),
            ],
          );
        },
      ),
    );
  }
}
