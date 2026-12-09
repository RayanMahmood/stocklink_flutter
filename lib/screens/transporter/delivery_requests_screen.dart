import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/delivery_location.dart';
import '../../core/formatters.dart';
import '../../models/models.dart';
import '../../providers/session_provider.dart';
import '../../services/order_service.dart';
import '../../widgets/empty_state.dart';
import '../shared/order_map_screen.dart';

class DeliveryRequestsScreen extends StatefulWidget {
  const DeliveryRequestsScreen({super.key});

  @override
  State<DeliveryRequestsScreen> createState() => _DeliveryRequestsScreenState();
}

class _DeliveryRequestsScreenState extends State<DeliveryRequestsScreen> {
  final _service = OrderService();
  final _saving = <String>{};
  String? _uid;
  Stream<List<MarketOrder>>? _orders;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final profile = context.watch<SessionProvider>().profile;
    final uid = profile?.role == 'transporter' ? profile?.uid : null;
    if (_uid == uid) return;
    _uid = uid;
    _orders = uid == null ? null : _service.watchOrdersForUser(profile!);
  }

  Future<void> _complete(MarketOrder order) async {
    final uid = _uid;
    if (uid == null || !_saving.add(order.id)) return;
    setState(() {});
    try {
      await _service.completeTransporterDelivery(order.id, uid);
      if (mounted) _message('Delivery completed.');
    } catch (error) {
      if (mounted) _message('Unable to complete delivery: $error');
    } finally {
      if (mounted) setState(() => _saving.remove(order.id));
    }
  }

  void _message(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _call(String phone) async {
    final number = phone.replaceAll(RegExp(r'[^0-9+]'), '');
    try {
      if (number.isNotEmpty &&
          await launchUrl(Uri(scheme: 'tel', path: number))) {
        return;
      }
    } catch (_) {
      // Report unavailable dialers consistently.
    }
    if (mounted) _message('Unable to open the phone dialer.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Assigned deliveries')),
      body: _uid == null
          ? const Center(
              child: Text('Sign in as a transporter to view deliveries.'))
          : StreamBuilder<List<MarketOrder>>(
              key: ValueKey(_uid),
              stream: _orders,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return EmptyState(
                    icon: Icons.cloud_off,
                    title: 'Deliveries unavailable',
                    message: '${snapshot.error}',
                  );
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final orders = snapshot.data!
                    .where((order) =>
                        order.fulfillment == 'delivery' &&
                        (order.isDispatched || order.isDelivered))
                    .toList();
                if (orders.isEmpty) {
                  return const EmptyState(
                    icon: Icons.local_shipping_outlined,
                    title: 'No assigned deliveries',
                    message:
                        'Dispatched orders will appear here after assignment.',
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: orders.length,
                  itemBuilder: (context, index) => _orderCard(orders[index]),
                );
              },
            ),
    );
  }

  Widget _orderCard(MarketOrder order) {
    final pickup = formatDeliveryAddress(order.pickupAddress, order.pickupCity);
    final shortId = order.id.length > 8 ? order.id.substring(0, 8) : order.id;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
                'Order #${shortId.toUpperCase()} • ${order.isDelivered ? 'Delivered' : 'Dispatched'}',
                style: Theme.of(context).textTheme.titleMedium),
            Text('Pickup: ${order.sellerName}'),
            if (pickup.isNotEmpty) Text(pickup),
            Text('Receiver: ${order.buyerName}'),
            Text('Destination: ${order.deliveryAddress} ${order.deliveryCity}'
                .trim()),
            Text('Delivery fee: ${Formatters.money(order.deliveryCharge)}'),
            if (order.isDispatched)
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (order.buyerPhone.trim().isNotEmpty)
                    OutlinedButton.icon(
                      onPressed: () => _call(order.buyerPhone),
                      icon: const Icon(Icons.call),
                      label: const Text('Call receiver'),
                    ),
                  OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        builder: (_) => OrderMapScreen(
                          viewerRole: UserRole.transporter,
                          order: order,
                        ),
                      ),
                    ),
                    icon: const Icon(Icons.map_outlined),
                    label: const Text('Route map'),
                  ),
                  FilledButton(
                    onPressed: _saving.contains(order.id)
                        ? null
                        : () => _complete(order),
                    child: Text(_saving.contains(order.id)
                        ? 'Saving…'
                        : 'Mark delivered'),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
