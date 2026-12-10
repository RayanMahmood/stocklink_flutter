import 'package:flutter/material.dart';
import '../../widgets/stocklink_icon_tile.dart';
import '../../theme/app_theme.dart';
import '../../models/models.dart';

class OrderHistoryScreen extends StatefulWidget {
  final UserRole userRole;
  final VoidCallback? onBack;

  const OrderHistoryScreen({
    super.key,
    required this.userRole,
    this.onBack,
  });

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  String _filterStatus = 'ALL';

  // Role-specific mock transactions simulating thousands of marketplace orders
  List<Map<String, dynamic>> _getHistoryItems() {
    switch (widget.userRole) {
      case UserRole.shopkeeper:
        return [
          {
            'id': 'ORD-89A12',
            'title': 'NVidia GeForce RTX 4080 Super GPU (x2)',
            'partyName': 'Apex Wholesalers (Wholesaler #412)',
            'date': 'Today, 2:15 PM',
            'amount': 'Rs 320,000',
            'status': 'IN TRANSIT',
            'rating': 'Pending Driver',
            'type': 'Purchase from Wholesaler',
          },
          {
            'id': 'ORD-8812',
            'title': '15x GPU Crates & SSD Cartons (75kg)',
            'partyName': 'Al-Madina Tech Wholesale (Wholesaler #108)',
            'date': 'Yesterday',
            'amount': 'Rs 185,000',
            'status': 'RECEIVED',
            'rating': '5.0 ★',
            'type': 'Received Goods at Shop',
          },
          {
            'id': 'ORD-8790',
            'title': '10x 4K Monitors & Keyboards',
            'partyName': 'Punjab Electronics Wholesalers (#99)',
            'date': '3 days ago',
            'amount': 'Rs 240,000',
            'status': 'RECEIVED',
            'rating': '4.9 ★',
            'type': 'Received Goods at Shop',
          },
        ];

      case UserRole.company:
        return [
          {
            'id': 'ORD-9901',
            'title': 'Bulk Container: 100x RTX 4090 GPUs (Factory Crate)',
            'partyName': 'Apex Wholesalers (Buyer #412)',
            'date': 'Today, 10:30 AM',
            'amount': 'Rs 14,500,000',
            'status': 'IN TRANSIT',
            'rating': 'En Route Freight',
            'type': 'Factory Bulk Sale',
          },
          {
            'id': 'ORD-9844',
            'title': 'Bulk Shipment: 500x Samsung 2TB NVMe SSDs',
            'partyName': 'Zainab Hardware Traders (#204)',
            'date': '2 days ago',
            'amount': 'Rs 8,250,000',
            'status': 'DELIVERED',
            'rating': '5.0 ★',
            'type': 'Factory Bulk Delivered',
          },
          {
            'id': 'ORD-9780',
            'title': 'Factory Pallet: 200x Curved Gaming Monitors',
            'partyName': 'Lahore Digital Supply Co. (#315)',
            'date': '4 days ago',
            'amount': 'Rs 6,800,000',
            'status': 'DELIVERED',
            'rating': '5.0 ★',
            'type': 'Factory Bulk Delivered',
          },
        ];

      case UserRole.wholesaler:
        return [
          {
            'id': 'ORD-89A12',
            'title': 'NVidia GeForce RTX 4080 Super GPU (x2)',
            'partyName': 'Apex Store (Shopkeeper #881)',
            'date': 'Today, 2:15 PM',
            'amount': 'Rs 320,000',
            'status': 'IN TRANSIT',
            'rating': 'Dispatched Driver',
            'type': 'Sale to Shopkeeper',
          },
          {
            'id': 'ORD-9901',
            'title': 'Bulk Container: 100x RTX 4090 GPUs',
            'partyName': 'National Hardware Ltd (Manufacturer)',
            'date': 'Today, 10:30 AM',
            'amount': 'Rs 14,500,000',
            'status': 'IN TRANSIT',
            'rating': 'Incoming Factory Cargo',
            'type': 'Buy from Manufacturer',
          },
          {
            'id': 'ORD-8410',
            'title': '50x Intel i9 Processors & Motherboards',
            'partyName': 'National Hardware Ltd (Manufacturer)',
            'date': 'Yesterday',
            'amount': 'Rs 3,400,000',
            'status': 'RECEIVED',
            'rating': '5.0 ★',
            'type': 'Received in Warehouse',
          },
          {
            'id': 'ORD-8302',
            'title': '20x Mechanical Keyboards & Gaming Mice',
            'partyName': 'City Computer Plaza (Shopkeeper #12)',
            'date': '3 days ago',
            'amount': 'Rs 195,000',
            'status': 'DELIVERED_NEXT',
            'rating': '4.9 ★',
            'type': 'Delivered Next to Shopkeeper',
          },
        ];

      case UserRole.transporter:
      default:
        return [
          {
            'id': 'ORD-89A12',
            'title': '15x GPU Crates & SSD Cartons (75kg)',
            'partyName': 'Pickup: National Warehouse -> Delivery: Apex Store',
            'date': 'Active Trip',
            'amount': 'Rs 6,500 (Payout)',
            'status': 'IN TRANSIT',
            'rating': 'In Progress',
            'type': 'StockLink Auto-Assigned Trip',
          },
          {
            'id': 'ORD-8812',
            'title': '10x 4K Monitors & Keyboards (110kg)',
            'partyName': 'Pickup: Apex Depot -> Delivery: City Tech Plaza',
            'date': 'Yesterday',
            'amount': 'Rs 4,800 (Payout)',
            'status': 'DELIVERED',
            'rating': '5.0 ★',
            'type': 'Completed Delivery',
          },
          {
            'id': 'ORD-8790',
            'title': '25x Desktop Tower Cases (160kg)',
            'partyName': 'Pickup: Factory Gate #3 -> Delivery: Zainab Depot',
            'date': '3 days ago',
            'amount': 'Rs 9,200 (Payout)',
            'status': 'DELIVERED',
            'rating': '4.8 ★',
            'type': 'Completed Delivery',
          },
        ];
    }
  }

  List<Widget> _buildRoleFilterChips(List<Map<String, dynamic>> items) {
    switch (widget.userRole) {
      case UserRole.shopkeeper:
        return [
          _buildFilterChip('ALL', 'All Orders (${items.length})'),
          const SizedBox(width: 8),
          _buildFilterChip('IN TRANSIT', 'In Transit 🚚'),
          const SizedBox(width: 8),
          _buildFilterChip('RECEIVED', 'Received at Shop 📥'),
        ];

      case UserRole.company:
        return [
          _buildFilterChip('ALL', 'All Factory Orders (${items.length})'),
          const SizedBox(width: 8),
          _buildFilterChip('IN TRANSIT', 'In Transit Freight 🚚'),
          const SizedBox(width: 8),
          _buildFilterChip('DELIVERED', 'Delivered Factory Sales 📤'),
        ];

      case UserRole.wholesaler:
        return [
          _buildFilterChip('ALL', 'All Transactions (${items.length})'),
          const SizedBox(width: 8),
          _buildFilterChip('RECEIVED', 'Received (from Factory) 📥'),
          const SizedBox(width: 8),
          _buildFilterChip('IN TRANSIT', 'In Transit 🚚'),
          const SizedBox(width: 8),
          _buildFilterChip(
              'DELIVERED_NEXT', 'Delivered Next (to Retailers) 📤'),
        ];

      case UserRole.transporter:
      default:
        return [
          _buildFilterChip('ALL', 'All Assigned Jobs (${items.length})'),
          const SizedBox(width: 8),
          _buildFilterChip('IN TRANSIT', 'In Transit Active 🚚'),
          const SizedBox(width: 8),
          _buildFilterChip('DELIVERED', 'Delivered & Paid ✅'),
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    String screenTitle;
    switch (widget.userRole) {
      case UserRole.shopkeeper:
        screenTitle = 'Shopkeeper Orders (Bought from Wholesalers)';
        break;
      case UserRole.wholesaler:
        screenTitle = 'Wholesaler Purchases & Retail Sales Ledger';
        break;
      case UserRole.company:
        screenTitle = 'Manufacturer Bulk Factory Sales';
        break;
      case UserRole.transporter:
        screenTitle = 'Transporter Delivery Trips & Payouts';
        break;
      default:
        screenTitle = 'StockLink Orders Ledger';
    }

    final historyItems = _getHistoryItems();
    final filteredList = historyItems.where((item) {
      if (_filterStatus == 'ALL') return true;
      return item['status'] == _filterStatus;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: StockLinkScreenTitle(screenTitle, icon: Icons.receipt_long_rounded),
        leading: widget.onBack != null
            ? IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: widget.onBack,
              )
            : null,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Filter Pills Row tailored specifically to this role
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _buildRoleFilterChips(historyItems),
                ),
              ),
            ),

            // History Orders List
            Expanded(
              child: filteredList.isEmpty
                  ? const Center(
                      child: Text('No transactions matching this filter.',
                          style: TextStyle(color: AppTheme.textMuted)),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: filteredList.length,
                      itemBuilder: (context, index) {
                        final item = filteredList[index];
                        final status = item['status'] as String;

                        Color statusBgColor;
                        Color statusTextColor;
                        String statusLabel;

                        if (status == 'RECEIVED' ||
                            status == 'DELIVERED' ||
                            status == 'DELIVERED_NEXT') {
                          statusBgColor = const Color(0xFFECFDF5);
                          statusTextColor = AppTheme.success;
                          statusLabel = status == 'RECEIVED'
                              ? 'RECEIVED AT SHOP'
                              : (status == 'DELIVERED_NEXT'
                                  ? 'DELIVERED TO RETAILER'
                                  : 'DELIVERED');
                        } else {
                          statusBgColor = const Color(0xFFEFF6FF);
                          statusTextColor = AppTheme.blue;
                          statusLabel = 'IN TRANSIT 🚚';
                        }

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),
                          decoration: AppTheme.cardDecoration(),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              OverflowBar(
                                alignment: MainAxisAlignment.spaceBetween,
                                spacing: 8,
                                overflowSpacing: 6,
                                children: [
                                  Text(
                                    item['id']!,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w900,
                                        color: AppTheme.purple,
                                        fontSize: 13.5),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: statusBgColor,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Text(
                                      statusLabel,
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                        color: statusTextColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '📦 ${item['title']}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14,
                                    color: AppTheme.navy),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '🤝 ${item['partyName']}',
                                style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.navy),
                              ),
                              const SizedBox(height: 2),
                              OverflowBar(
                                alignment: MainAxisAlignment.spaceBetween,
                                spacing: 8,
                                overflowSpacing: 6,
                                children: [
                                  Text('📅 ${item['date']}',
                                      style: const TextStyle(
                                          fontSize: 11.5,
                                          color: AppTheme.textMuted)),
                                  Text('Category: ${item['type']}',
                                      style: const TextStyle(
                                          fontSize: 11,
                                          color: AppTheme.blue,
                                          fontWeight: FontWeight.w600)),
                                ],
                              ),
                              const SizedBox(height: 10),
                              OverflowBar(
                                alignment: MainAxisAlignment.spaceBetween,
                                spacing: 8,
                                overflowSpacing: 6,
                                children: [
                                  Text(
                                    'Total: ${item['amount']}',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w900,
                                        fontSize: 14.5,
                                        color: AppTheme.navy),
                                  ),
                                  Row(
                                    children: [
                                      const Icon(Icons.star_rounded,
                                          color: Color(0xFFF59E0B), size: 16),
                                      const SizedBox(width: 4),
                                      Text(
                                        item['rating']!,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w800,
                                            fontSize: 12,
                                            color: AppTheme.navy),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String value, String label) {
    final isSelected = _filterStatus == value;
    return GestureDetector(
      onTap: () {
        setState(() {
          _filterStatus = value;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.blue : AppTheme.surfaceElevated,
          borderRadius: BorderRadius.circular(12),
          border:
              Border.all(color: isSelected ? AppTheme.blue : AppTheme.border),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
            color: isSelected ? Colors.white : AppTheme.navy,
          ),
        ),
      ),
    );
  }
}
