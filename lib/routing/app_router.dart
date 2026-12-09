import 'package:go_router/go_router.dart';

import '../providers/session_provider.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/auth/forgot_password_screen.dart';
import '../screens/auth/role_selection_screen.dart';
import '../screens/shared/approval_pending_screen.dart';
import '../screens/shared/catalog_screen.dart';
import '../screens/shared/cart_screen.dart';
import '../screens/shared/profile_screen.dart';
import '../screens/shared/orders_screen.dart';
import '../screens/shared/order_map_screen.dart';
import '../screens/shared/notifications_screen.dart';
import '../screens/shared/price_comparison_screen.dart';
import '../screens/shared/product_detail_screen.dart';
import '../screens/dashboards/company_dashboard.dart';
import '../screens/dashboards/wholesaler_dashboard.dart';
import '../screens/dashboards/shopkeeper_dashboard.dart';
import '../screens/dashboards/transporter_dashboard.dart';
import '../screens/dashboards/admin_dashboard.dart';
import '../screens/company/product_form_screen.dart';
import '../screens/company/inventory_screen.dart';
import '../screens/transporter/delivery_requests_screen.dart';
import '../screens/fleet/fleet_management_screen.dart';

class AppRouter {
  static GoRouter createRouter(SessionProvider session) {
    return GoRouter(
      refreshListenable: session,
      initialLocation: '/login',
      redirect: (context, state) {
        if (session.loading) return null;

        final path = state.uri.path;
        final isAuth = path == '/login' ||
            path == '/register' ||
            path == '/forgot-password' ||
            path == '/role-selection';

        // 1. Unauthenticated users cannot access protected routes
        if (session.firebaseUser == null) {
          return isAuth ? null : '/login';
        }

        // 2. Authenticated user whose profile is still loading from Firestore
        if (session.profile == null) {
          return null;
        }

        // 3. User is signed in with a valid profile
        if (isAuth) {
          // If approved, send to role home; if pending approval, send to /pending
          if (session.profile!.role != 'admin' &&
              !session.profile!.isApproved) {
            return '/pending';
          }
          return homeFor(session.profile!.role);
        }

        // 4. Pending business users trying to visit main screens
        if (session.profile!.role != 'admin' &&
            !session.profile!.isApproved &&
            path != '/pending') {
          return '/pending';
        }

        return null;
      },
      routes: [
        GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
        GoRoute(path: '/register', builder: (_, __) => const RegisterScreen()),
        GoRoute(
            path: '/forgot-password',
            builder: (_, __) => const ForgotPasswordScreen()),
        GoRoute(
            path: '/pending',
            builder: (_, __) => const ApprovalPendingScreen()),
        GoRoute(
            path: '/role-selection',
            builder: (_, __) => const RoleSelectionScreen()),
        GoRoute(path: '/company', builder: (_, __) => const CompanyDashboard()),
        GoRoute(
            path: '/wholesaler',
            builder: (_, __) => const WholesalerDashboard()),
        GoRoute(
            path: '/shopkeeper',
            builder: (_, __) => const ShopkeeperDashboard()),
        GoRoute(
            path: '/transporter',
            builder: (_, __) => const TransporterDashboard()),
        GoRoute(path: '/admin', builder: (_, __) => const AdminDashboard()),
        GoRoute(path: '/catalog', builder: (_, __) => const CatalogScreen()),
        GoRoute(
            path: '/compare',
            builder: (_, __) => const PriceComparisonScreen()),
        GoRoute(path: '/cart', builder: (_, __) => const CartScreen()),
        GoRoute(
          path: '/orders',
          builder: (context, state) => OrdersScreen(
            onTrack: () => context.push('/map'),
            onProfile: () => context.push('/profile'),
          ),
        ),
        GoRoute(path: '/map', builder: (_, __) => const OrderMapScreen()),
        GoRoute(path: '/profile', builder: (_, __) => const ProfileScreen()),
        GoRoute(
            path: '/notifications',
            builder: (_, __) => const NotificationsScreen()),
        GoRoute(
            path: '/product/new',
            builder: (_, __) => const ProductFormScreen()),
        GoRoute(
            path: '/inventory', builder: (_, __) => const InventoryScreen()),
        GoRoute(
            path: '/delivery-requests',
            builder: (_, __) => const DeliveryRequestsScreen()),
        GoRoute(
            path: '/fleet',
            builder: (_, __) => const FleetManagementScreen()),
        GoRoute(
          path: '/product/:id',
          builder: (_, state) =>
              ProductDetailScreen(productId: state.pathParameters['id']!),
        ),
      ],
    );
  }

  static String homeFor(String role) {
    switch (role.trim().toLowerCase()) {
      case 'company':
        return '/company';
      case 'wholesaler':
        return '/wholesaler';
      case 'transporter':
        return '/transporter';
      case 'admin':
        return '/admin';
      default:
        return '/shopkeeper';
    }
  }
}
