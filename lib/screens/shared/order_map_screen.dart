import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../models/models.dart';

class OrderMapScreen extends StatefulWidget {
  final UserRole viewerRole;
  final VoidCallback? onBack;
  final dynamic order;

  const OrderMapScreen({
    super.key,
    this.viewerRole = UserRole.shopkeeper,
    this.onBack,
    this.order,
  });

  @override
  State<OrderMapScreen> createState() => _OrderMapScreenState();
}

class _OrderMapScreenState extends State<OrderMapScreen> {
  bool _disputeSubmitted = false;
  String _disputeReason = '';
  double _userRating = 5.0;
  bool _hasRatedDriver = false;
  bool _orderDelivered = false;
  bool _absentReceiverReported = false;

  void _showDriverRatingModal() {
    final commentController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24)),
              title: const Row(
                children: [
                  Icon(Icons.star_rounded, color: Color(0xFFF59E0B), size: 28),
                  SizedBox(width: 8),
                  Text(
                    'Rate Transporter Driver',
                    style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.navy),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircleAvatar(
                    radius: 32,
                    backgroundColor: AppTheme.blue,
                    child: Icon(Icons.person_rounded,
                        color: Colors.white, size: 36),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Kamran Khan',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.navy),
                  ),
                  const Text(
                    'Isuzu 3-Ton Truck • ABC-1234',
                    style: TextStyle(fontSize: 12, color: AppTheme.textMuted),
                  ),
                  const SizedBox(height: 16),

                  // 5 Star Interactive Rating Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      final starValue = index + 1;
                      return IconButton(
                        icon: Icon(
                          starValue <= _userRating
                              ? Icons.star_rounded
                              : Icons.star_border_rounded,
                          color: const Color(0xFFF59E0B),
                          size: 32,
                        ),
                        onPressed: () {
                          setDialogState(() {
                            _userRating = starValue.toDouble();
                          });
                        },
                      );
                    }),
                  ),
                  const SizedBox(height: 12),

                  TextField(
                    controller: commentController,
                    maxLines: 2,
                    decoration: AppTheme.inputDecoration(
                        hintText: 'Share review comment for driver service...'),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel',
                      style: TextStyle(color: AppTheme.textMuted)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF59E0B),
                    minimumSize: const Size(130, 40),
                  ),
                  onPressed: () {
                    setState(() {
                      _hasRatedDriver = true;
                    });
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                            'Thank you! Submitted ${_userRating.toStringAsFixed(0)}-Star Rating for driver Kamran Khan.'),
                        backgroundColor: AppTheme.success,
                      ),
                    );
                  },
                  child: const Text('Submit Rating',
                      style:
                          TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showReturnDisputeModal() {
    final reasonController = TextEditingController();
    String selectedReason = 'Defective / Faulty Hardware';
    final reasons = [
      'Defective / Faulty Hardware',
      'Fake / Fraudulent Product',
      'Damaged Electronics Cargo',
      'Refused Delivery / Non-Acceptance',
    ];

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24)),
              title: const Row(
                children: [
                  Icon(Icons.report_problem_rounded,
                      color: AppTheme.error, size: 24),
                  SizedBox(width: 8),
                  Text(
                    'Report Fraud / Request Return',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.navy),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Order Ref: #ORD-89A12',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textMuted)),
                  const SizedBox(height: 12),
                  const Text('Reason for Complaint / Return',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textMuted)),
                  const SizedBox(height: 4),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppTheme.border),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: selectedReason,
                        isExpanded: true,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppTheme.navy,
                            fontSize: 13),
                        items: reasons
                            .map((r) =>
                                DropdownMenuItem(value: r, child: Text(r)))
                            .toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setDialogState(() {
                              selectedReason = val;
                            });
                          }
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text('Details & Fraud Evidence',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textMuted)),
                  const SizedBox(height: 4),
                  TextField(
                    controller: reasonController,
                    maxLines: 2,
                    decoration: AppTheme.inputDecoration(
                        hintText:
                            'Describe defect or fraud details for StockLink Admin investigation...'),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel',
                      style: TextStyle(color: AppTheme.textMuted)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.error,
                    minimumSize: const Size(140, 40),
                  ),
                  onPressed: () {
                    final notes = reasonController.text.trim();
                    setState(() {
                      _disputeSubmitted = true;
                      _disputeReason =
                          '$selectedReason ${notes.isNotEmpty ? "($notes)" : ""}';

                      MockData.sampleReturnRequests.insert(
                        0,
                        OrderReturnRequest(
                          requestId:
                              'RET-${DateTime.now().millisecondsSinceEpoch % 10000}',
                          orderId: 'ORD-89A12',
                          productName: 'NVidia GeForce RTX 4080 Super 16GB GPU',
                          requesterRole: 'Shopkeeper',
                          requesterName: 'Apex Store',
                          targetSupplier: 'National Hardware Ltd',
                          reason: _disputeReason,
                          amount: 320000.0,
                          status: 'PENDING_INVESTIGATION',
                          createdAt: DateTime.now(),
                        ),
                      );
                    });

                    Navigator.pop(context);

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                            'Dispute submitted! StockLink Admin is now investigating.'),
                        backgroundColor: AppTheme.warning,
                      ),
                    );
                  },
                  child: const Text('Submit to Admin',
                      style: TextStyle(
                          fontSize: 12.5, fontWeight: FontWeight.w800)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // DRIVER ACTION: REPORT ABSENT RECEIVER TO ADMIN
  void _showAbsentReceiverModal() {
    final notesController = TextEditingController();
    String selectedReason = 'Receiver / Shopkeeper Not Present';
    final reasons = [
      'Receiver / Shopkeeper Not Present',
      'Receiver Unreachable via Phone',
      'Refused Entry / Shop Closed',
    ];

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24)),
              title: const Row(
                children: [
                  Icon(Icons.person_off_rounded,
                      color: AppTheme.error, size: 26),
                  SizedBox(width: 8),
                  Text(
                    'Report Absent Receiver',
                    style: TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.navy),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Order Ref: #ORD-89A12',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textMuted)),
                  const SizedBox(height: 4),
                  const Text('Customer: Apex Store (Tariq Mehmood)',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.navy)),
                  const SizedBox(height: 12),
                  const Text('Reason for Absence Report',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textMuted)),
                  const SizedBox(height: 4),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppTheme.border),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: selectedReason,
                        isExpanded: true,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppTheme.navy,
                            fontSize: 13),
                        items: reasons
                            .map((r) =>
                                DropdownMenuItem(value: r, child: Text(r)))
                            .toList(),
                        onChanged: (val) {
                          if (val != null) {
                            setDialogState(() {
                              selectedReason = val;
                            });
                          }
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text('Additional Notes for Admin Investigation',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textMuted)),
                  const SizedBox(height: 4),
                  TextField(
                    controller: notesController,
                    maxLines: 2,
                    decoration: AppTheme.inputDecoration(
                        hintText:
                            'e.g. Arrived at F-10 Plaza at 3:15 PM, shop shutter down, phone busy.'),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel',
                      style: TextStyle(color: AppTheme.textMuted)),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.error,
                    minimumSize: const Size(140, 40),
                  ),
                  onPressed: () {
                    setState(() {
                      _absentReceiverReported = true;
                    });
                    Navigator.pop(context);

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                            'Reported Absent Receiver! StockLink Admin will investigate and contact receiver.'),
                        backgroundColor: AppTheme.error,
                      ),
                    );
                  },
                  child: const Text('Report to Admin',
                      style: TextStyle(
                          fontSize: 12.5, fontWeight: FontWeight.w800)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDriver = widget.viewerRole == UserRole.transporter;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Tracking #ORD-89A12'),
        leading: widget.onBack != null
            ? IconButton(
                icon: const Icon(Icons.arrow_back_rounded),
                onPressed: widget.onBack,
              )
            : null,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.blue,
                minimumSize: const Size(90, 36),
                padding: const EdgeInsets.symmetric(horizontal: 10),
              ),
              onPressed: () {
                final phone = isDriver ? '+92 301 5554321' : '+92 333 7778899';
                final person =
                    isDriver ? 'Customer Tariq Mehmood' : 'Driver Kamran Khan';
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Calling $person: $phone')),
                );
              },
              icon: const Icon(Icons.phone_rounded, size: 16),
              label: Text(isDriver ? 'Call Receiver' : 'Call Driver',
                  style: const TextStyle(fontSize: 12)),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Custom Map View Container
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Color(0xFFCBD5E1),
                ),
                child: Stack(
                  children: [
                    // Custom Painter for Map Grid and Route Lines
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _MapCanvasPainter(),
                      ),
                    ),

                    // Driver Location Pin
                    Positioned(
                      top: 140,
                      left: 100,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppTheme.blue,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white, width: 1.5),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('🚛', style: TextStyle(fontSize: 14)),
                            SizedBox(width: 4),
                            Text(
                              'Kamran Khan (ABC-1234)',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 11.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Delivery Spot Pin
                    Positioned(
                      bottom: 100,
                      right: 80,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppTheme.surface,
                          borderRadius: BorderRadius.circular(8),
                          border:
                              Border.all(color: AppTheme.border, width: 1.5),
                        ),
                        child: const Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('📍', style: TextStyle(fontSize: 14)),
                            Text(
                              'Apex Tech Store',
                              style: TextStyle(
                                color: AppTheme.navy,
                                fontWeight: FontWeight.w800,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Info Card (Adapts to Driver vs Customer)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: AppTheme.cardDecoration(borderRadius: 22),
                child: Column(
                  children: [
                    // Driver vs Customer Info Tile
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceElevated,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppTheme.border),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 24,
                            backgroundColor:
                                isDriver ? AppTheme.purple : AppTheme.blue,
                            child: Icon(
                                isDriver
                                    ? Icons.store_rounded
                                    : Icons.person_rounded,
                                color: Colors.white,
                                size: 28),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isDriver
                                      ? 'Receiver: Apex Store (Tariq Mehmood)'
                                      : 'Driver: Kamran Khan (⭐ 4.9)',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 13.5,
                                      color: AppTheme.navy),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  isDriver
                                      ? 'Contact Phone: +92 301 5554321'
                                      : 'Isuzu 3-Ton Truck • ABC-1234',
                                  style: const TextStyle(
                                      fontSize: 11.5,
                                      color: AppTheme.textMuted),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF3E8FF),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text(
                            'ORDER ID: #ORD-89A12',
                            style: TextStyle(
                              color: AppTheme.purple,
                              fontWeight: FontWeight.w800,
                              fontSize: 11,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: _orderDelivered
                                ? const Color(0xFFECFDF5)
                                : (_absentReceiverReported
                                    ? const Color(0xFFFEE2E2)
                                    : (_disputeSubmitted
                                        ? const Color(0xFFFEF3C7)
                                        : const Color(0xFFEFF6FF))),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            _orderDelivered
                                ? 'DELIVERED AT DESTINATION'
                                : (_absentReceiverReported
                                    ? 'RECEIVER ABSENT (REPORTED)'
                                    : (_disputeSubmitted
                                        ? 'UNDER ADMIN INVESTIGATION'
                                        : 'DISPATCHED')),
                            style: TextStyle(
                              color: _orderDelivered
                                  ? AppTheme.success
                                  : (_absentReceiverReported
                                      ? AppTheme.error
                                      : (_disputeSubmitted
                                          ? AppTheme.warning
                                          : AppTheme.blue)),
                              fontWeight: FontWeight.w800,
                              fontSize: 10.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '📍 Apex Tech Plaza, Sector F-10 Commercial Area, Islamabad',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.navy,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // ROLE-SPECIFIC ACTION BUTTONS
                    if (isDriver) ...[
                      // DRIVER ACTIONS: Mark Delivered & Report Absent Receiver
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _orderDelivered
                                    ? AppTheme.success
                                    : AppTheme.blue,
                                minimumSize: const Size.fromHeight(40),
                              ),
                              onPressed: () {
                                setState(() {
                                  _orderDelivered = true;
                                });
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content: Text(
                                          'Marked Order #ORD-89A12 as Delivered!'),
                                      backgroundColor: AppTheme.success),
                                );
                              },
                              icon: Icon(
                                  _orderDelivered
                                      ? Icons.check_circle_rounded
                                      : Icons.local_shipping_rounded,
                                  size: 16),
                              label: Text(
                                  _orderDelivered
                                      ? 'Delivered ✓'
                                      : 'Mark Delivered',
                                  style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w800)),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppTheme.error,
                                side: const BorderSide(color: AppTheme.error),
                                minimumSize: const Size.fromHeight(40),
                              ),
                              onPressed: _showAbsentReceiverModal,
                              icon: const Icon(Icons.person_off_rounded,
                                  size: 16),
                              label: const Text('Report Absent Receiver',
                                  style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800)),
                            ),
                          ),
                        ],
                      ),
                    ] else ...[
                      // CUSTOMER ACTIONS: Rate Driver & Report Fraud
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _hasRatedDriver
                                    ? AppTheme.success
                                    : const Color(0xFFF59E0B),
                                minimumSize: const Size.fromHeight(40),
                              ),
                              onPressed: _showDriverRatingModal,
                              icon: Icon(
                                  _hasRatedDriver
                                      ? Icons.check_circle_rounded
                                      : Icons.star_rounded,
                                  size: 16),
                              label: Text(
                                _hasRatedDriver
                                    ? 'Rated (${_userRating.toStringAsFixed(0)}★)'
                                    : 'Rate Driver',
                                style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppTheme.error,
                                side: const BorderSide(color: AppTheme.error),
                                minimumSize: const Size.fromHeight(40),
                              ),
                              onPressed: _showReturnDisputeModal,
                              icon: const Icon(Icons.report_problem_rounded,
                                  size: 16),
                              label: const Text('Report Fraud',
                                  style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w800)),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Custom Painter for Map visualization simulation
class _MapCanvasPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final roadPaint = Paint()
      ..color = const Color(0xCCFFFFFF)
      ..strokeWidth = 14
      ..style = PaintingStyle.stroke;

    final routePaint = Paint()
      ..color = AppTheme.blue
      ..strokeWidth = 6
      ..style = PaintingStyle.stroke;

    // Draw background roads
    final path1 = Path()
      ..moveTo(0, size.height * 0.3)
      ..lineTo(size.width, size.height * 0.5);

    final path2 = Path()
      ..moveTo(size.width * 0.2, 0)
      ..lineTo(size.width * 0.8, size.height);

    canvas.drawPath(path1, roadPaint);
    canvas.drawPath(path2, roadPaint);

    // Draw blue active route line connecting driver to spot
    final routePath = Path()
      ..moveTo(120, 150)
      ..cubicTo(size.width * 0.5, 200, size.width * 0.4, size.height - 180,
          size.width - 90, size.height - 120);

    canvas.drawPath(routePath, routePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
