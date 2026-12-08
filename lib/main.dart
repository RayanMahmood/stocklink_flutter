import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';

import 'theme/app_theme.dart';
import 'models/models.dart';
import 'providers/cart_provider.dart';
import 'providers/session_provider.dart';

// Screens
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/auth/forgot_password_screen.dart';
import 'screens/shared/approval_pending_screen.dart';

import 'screens/dashboards/shopkeeper_dashboard.dart';
import 'screens/dashboards/wholesaler_dashboard.dart';
import 'screens/dashboards/company_dashboard.dart';
import 'screens/dashboards/transporter_dashboard.dart';
import 'screens/dashboards/admin_dashboard.dart';

import 'screens/shared/catalog_screen.dart';
import 'screens/shared/product_detail_screen.dart';
import 'screens/shared/price_comparison_screen.dart';
import 'screens/shared/cart_screen.dart';
import 'screens/shared/order_map_screen.dart';
import 'screens/shared/order_history_screen.dart';
import 'screens/shared/orders_screen.dart';
import 'screens/shared/edit_profile_screen.dart';
import 'screens/shared/splash_screen.dart';
import 'screens/company/inventory_screen.dart';
import 'screens/company/publish_product_screen.dart';
import 'core/app_constants.dart';
import 'services/auth_service.dart';
import 'services/cloudinary_service.dart';
import 'services/session_storage_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    debugPrint('Firebase initialization notice: $e');
  }

  // Initialize Cloudinary Service with project configuration
  CloudinaryService.instance.configure(
    cloudName: AppConstants.cloudinaryCloudName,
    uploadPreset: AppConstants.cloudinaryUploadPreset,
    defaultFolder: AppConstants.cloudinaryFolder,
  );
  debugPrint(
      'Cloudinary linked to project (Primary storage: ${AppConstants.useCloudinaryAsPrimary})');

  runApp(const StockLinkApp());
}

class StockLinkApp extends StatefulWidget {
  const StockLinkApp({super.key});

  @override
  State<StockLinkApp> createState() => _StockLinkAppState();
}

class _StockLinkAppState extends State<StockLinkApp> {
  String _currentRoute = '/splash';
  String _activeDashboardRoute = '/shopkeeper-dashboard';
  UserRole _activeRole = UserRole.shopkeeper;
  String _activeUserName = 'Apex Store';
  Product? _selectedProduct;

  void _navigateTo(String route, {Product? product}) {
    setState(() {
      _currentRoute = route;

      // Track active role dashboard for privacy and role-specific return navigation
      if (route.endsWith('-dashboard')) {
        _activeDashboardRoute = route;
      }

      if (product != null) {
        _selectedProduct = product;
      }
    });
  }

  Future<void> _handleSplashFinish(BuildContext context) async {
    final session = context.read<SessionProvider>();
    final sessionStorage = SessionStorageService();

    final isSessionValid = await sessionStorage.isSessionValid();
    final firebaseUser = FirebaseAuth.instance.currentUser;

    if (firebaseUser != null && isSessionValid) {
      final profile = session.profile ?? await AuthService().loadProfile(firebaseUser.uid);
      if (profile != null) {
        if (profile.role.toLowerCase() != 'admin' && profile.approvalStatus.toLowerCase() == 'pending') {
          _navigateTo('/approval-pending');
          return;
        }

        if (profile.role.toLowerCase() != 'admin' &&
            (profile.approvalStatus.toLowerCase() == 'rejected' ||
                profile.approvalStatus.toLowerCase() == 'banned')) {
          _navigateTo('/login');
          return;
        }

        final role = switch (profile.role.toLowerCase()) {
          'wholesaler' => UserRole.wholesaler,
          'company' => UserRole.company,
          'transporter' => UserRole.transporter,
          'admin' => UserRole.admin,
          _ => UserRole.shopkeeper,
        };

        _activeRole = role;
        _activeUserName = profile.businessName.isNotEmpty ? profile.businessName : profile.displayName;

        switch (role) {
          case UserRole.shopkeeper:
            _navigateTo('/shopkeeper-dashboard');
            break;
          case UserRole.wholesaler:
            _navigateTo('/wholesaler-dashboard');
            break;
          case UserRole.company:
            _navigateTo('/company-dashboard');
            break;
          case UserRole.transporter:
            _navigateTo('/transporter-dashboard');
            break;
          case UserRole.admin:
            _navigateTo('/admin-dashboard');
            break;
        }
        return;
      }
    }

    _navigateTo('/login');
  }

  void _handleLogout(BuildContext context) {
    SessionStorageService().clearSession(keepEmail: true);
    context.read<SessionProvider>().signOut();
    _navigateTo('/login');
  }

  Widget _renderActiveScreen(BuildContext context) {
    switch (_currentRoute) {
      case '/splash':
        return SplashScreen(
          onFinish: () => _handleSplashFinish(context),
        );

      case '/login':
        return LoginScreen(
          onLoginSuccess: (role) {
            _activeRole = role;
            switch (role) {
              case UserRole.shopkeeper:
                _activeUserName = 'Apex Store';
                _navigateTo('/shopkeeper-dashboard');
                break;
              case UserRole.wholesaler:
                _activeUserName = 'Apex Wholesalers';
                _navigateTo('/wholesaler-dashboard');
                break;
              case UserRole.company:
                _activeUserName = 'National Hardware Ltd';
                _navigateTo('/company-dashboard');
                break;
              case UserRole.transporter:
                _activeUserName = 'Kamran Khan';
                _navigateTo('/transporter-dashboard');
                break;
              case UserRole.admin:
                _activeUserName = 'StockLink Admin';
                _navigateTo('/admin-dashboard');
                break;
            }
          },
          onNavigateToRegister: () => _navigateTo('/register'),
          onNavigateToForgotPassword: () => _navigateTo('/forgot-password'),
          onPendingApproval: () => _navigateTo('/approval-pending'),
        );

      case '/register':
        return RegisterScreen(
          onRegisterSubmitted: () => _navigateTo('/approval-pending'),
          onNavigateToLogin: () => _navigateTo('/login'),
        );

      case '/forgot-password':
        return ForgotPasswordScreen(
          onBackToLogin: () => _navigateTo('/login'),
        );

      case '/approval-pending':
        return ApprovalPendingScreen(
          onBackToLogin: () => _handleLogout(context),
        );

      case '/shopkeeper-dashboard':
        return ShopkeeperDashboard(
          onNavigate: (route) => _navigateTo(route),
          onLogout: () => _handleLogout(context),
        );

      case '/wholesaler-dashboard':
        return WholesalerDashboard(
          onNavigate: (route) => _navigateTo(route),
          onSelectProduct: (product) =>
              _navigateTo('/product-detail', product: product),
          onLogout: () => _handleLogout(context),
        );

      case '/company-dashboard':
        return CompanyDashboard(
          onNavigate: (route) => _navigateTo(route),
          onSelectProduct: (product) =>
              _navigateTo('/product-detail', product: product),
          onLogout: () => _handleLogout(context),
        );

      case '/transporter-dashboard':
        return TransporterDashboard(
          onNavigate: (route) => _navigateTo(route),
          onLogout: () => _handleLogout(context),
        );

      case '/admin-dashboard':
        return AdminDashboard(
          onBack: () => _handleLogout(context),
          onLogout: () => _handleLogout(context),
        );

      case '/order-history':
        return OrderHistoryScreen(
          userRole: _activeRole,
          onBack: () => _navigateTo(_activeDashboardRoute),
        );

      case '/profile':
        return EditProfileScreen(
          userRole: _activeRole,
          userName: _activeUserName,
          onBack: () => _navigateTo(_activeDashboardRoute),
        );

      case '/catalog':
        return CatalogScreen(
          viewerRole: _activeRole,
          onSelectProduct: (product) =>
              _navigateTo('/product-detail', product: product),
          onAddToCart: (product) {},
          onBack: () => _navigateTo(_activeDashboardRoute),
        );

      case '/product-detail':
        return ProductDetailScreen(
          product: _selectedProduct,
          onAddToCart: (product, qty) => _navigateTo('/cart'),
          onBack: () => _navigateTo('/catalog'),
        );

      case '/compare':
        return PriceComparisonScreen(
          onBack: () => _navigateTo(_activeDashboardRoute),
          onSelectSupplier: (supplier) => _navigateTo('/cart'),
        );

      case '/cart':
        return CartScreen(
          onBack: () => _navigateTo('/catalog'),
          onPlaceOrderSuccess: () => _navigateTo('/map'),
        );

      case '/orders':
        return OrdersScreen(
          onBack: () => _navigateTo(_activeDashboardRoute),
        );

      case '/edit-profile':
        return EditProfileScreen(
          userRole: _activeRole,
          userName: _activeUserName,
          onBack: () => _navigateTo(_activeDashboardRoute),
        );

      case '/map':
        return OrderMapScreen(
          viewerRole: _activeDashboardRoute == '/transporter-dashboard'
              ? UserRole.transporter
              : UserRole.shopkeeper,
          onBack: () => _navigateTo(_activeDashboardRoute),
        );

      case '/inventory':
        return InventoryScreen(
          onSelectProduct: (product) =>
              _navigateTo('/product-detail', product: product),
          onNavigateToPublish: () => _navigateTo(
              _activeRole == UserRole.wholesaler
                  ? '/publish-product-wholesaler'
                  : '/publish-product-company'),
          onBack: () => _navigateTo(_activeDashboardRoute),
        );

      case '/inventory-add':
        return InventoryScreen(
          autoOpenAddDialog: true,
          onSelectProduct: (product) =>
              _navigateTo('/product-detail', product: product),
          onNavigateToPublish: () => _navigateTo(
              _activeRole == UserRole.wholesaler
                  ? '/publish-product-wholesaler'
                  : '/publish-product-company'),
          onBack: () => _navigateTo(_activeDashboardRoute),
        );

      case '/publish-product-company':
        return PublishProductScreen(
          supplierName: 'National Hardware Ltd',
          onBack: () => _navigateTo('/company-dashboard'),
          onProductPublished: (product) => _navigateTo('/company-dashboard'),
        );

      case '/publish-product-wholesaler':
        return PublishProductScreen(
          supplierName: 'Apex Wholesalers',
          onBack: () => _navigateTo('/wholesaler-dashboard'),
          onProductPublished: (product) => _navigateTo('/wholesaler-dashboard'),
        );

      default:
        return LoginScreen(
            onLoginSuccess: (role) => _navigateTo('/shopkeeper-dashboard'));
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SessionProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
      ],
      child: MaterialApp(
        title: 'StockLink B2B',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.themeData,
        home: Builder(
          builder: (context) {
            return Scaffold(
              body: _renderActiveScreen(context),
            );
          },
        ),
      ),
    );
  }
}
