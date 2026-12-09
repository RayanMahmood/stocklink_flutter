import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:stocklink/models/models.dart';
import 'package:stocklink/providers/session_provider.dart';
import 'package:stocklink/screens/auth/role_selection_screen.dart';
import 'package:stocklink/screens/shared/approval_pending_screen.dart';
import 'package:stocklink/widgets/dashboard_shell.dart';
import 'package:stocklink/widgets/product_grid_card.dart';
import 'package:stocklink/widgets/responsive_layout.dart';

class _LayoutSession extends ChangeNotifier implements SessionProvider {
  @override
  AppUser? profile;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  Future<void> show(
    WidgetTester tester,
    Widget widget, {
    required Size size,
    required double scale,
  }) async {
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      ChangeNotifierProvider<SessionProvider>(
        create: (_) => _LayoutSession(),
        child: MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(scale),
            ),
            child: child!,
          ),
          home: widget,
        ),
      ),
    );

    await tester.pumpAndSettle();
  }

  testWidgets('product cards fit narrow phone grids with long content',
      (tester) async {
    const product = Product(
      id: 'fixture',
      title: 'Industrial fasteners with a long product name',
      supplierName: 'Supplier with a long business name',
      category: 'Building materials and hardware',
      price: 987654321,
      stockCount: 1000000,
      description: '',
    );

    for (final scale in [1.0, 2.0]) {
      await show(tester, Scaffold(body: Builder(builder: (context) {
        return GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: ProductGridLayout(
            textScaler: MediaQuery.textScalerOf(context),
            spacing: 14,
            baseHeight: 292,
          ),
          itemCount: 2,
          itemBuilder: (context, index) =>
              const ProductGridCard(product: product),
        );
      })), size: const Size(320, 568), scale: scale);
      expect(tester.takeException(), isNull);
      expect(find.text('+ Add'), findsWidgets);
    }
  });

  testWidgets('dashboard content remains scrollable on a short phone',
      (tester) async {
    await show(
      tester,
      DashboardShell(
        role: UserRole.transporter,
        userName: 'Long transporter business name',
        title: 'Transporter Dashboard',
        subtitle: 'Assigned deliveries and completed orders',
        stats: const [
          StatCard(label: 'Dispatch assignments', value: '12 active'),
          StatCard(label: 'Completed deliveries', value: '120 delivered'),
        ],
        body: ListView(
          children: const [Text('Delivery action')],
        ),
      ),
      size: const Size(568, 320),
      scale: 2,
    );
    expect(tester.takeException(), isNull);
    final scrollable = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('Delivery action'),
      100,
      scrollable: scrollable,
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Delivery action').hitTestable(), findsOneWidget);
  });

  testWidgets('account screens fit large text on a small phone',
      (tester) async {
    for (final screen in [
      const RoleSelectionScreen(),
      const ApprovalPendingScreen(),
    ]) {
      await show(tester, screen, size: const Size(320, 568), scale: 2);
      expect(tester.takeException(), isNull);
    }
  });
}
