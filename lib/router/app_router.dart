import 'package:flutter/material.dart';

import '../data/models/transaction_model.dart';
import '../providers/auth_provider.dart';
import '../presentation/auth/forgot_password_screen.dart';
import '../presentation/auth/login_screen.dart';
import '../presentation/auth/otp_screen.dart';
import '../presentation/auth/pin_setup_screen.dart';
import '../presentation/auth/register_screen.dart';
import '../presentation/auth/reset_password_screen.dart';
import '../presentation/auth/splash_screen.dart';
import '../presentation/home/home_screen.dart';
import '../presentation/wallet/transaction_detail_screen.dart';
import '../presentation/wallet/wallet_screen.dart';
import '../admin/presentation/notifications/admin_notification_screen.dart';
import '../admin/presentation/tickets/ticket_list_screen.dart';
import '../admin/presentation/cron/cron_monitor_screen.dart';
import '../admin/presentation/audit/audit_trail_screen.dart';
import '../admin/presentation/config/app_config_screen.dart';

class AppRouter {
  static Route<dynamic> generateRoute(
    RouteSettings settings,
    AuthProvider authProvider,
  ) {
    final state = authProvider.state;
    final routeName = settings.name ?? '/';

    bool isAuthenticated = state is AuthAuthenticated;
    bool requiresAuth = _privateRoutes.contains(routeName);

    if (routeName == '/login' || routeName == '/register') {
      if (isAuthenticated) {
        return MaterialPageRoute(builder: (_) => const HomeScreen());
      }
    }

    if (requiresAuth && !isAuthenticated) {
      return MaterialPageRoute(builder: (_) => const LoginScreen());
    }

    switch (routeName) {
      case '/':
        return MaterialPageRoute(builder: (_) => const HomeScreen());
      case '/login':
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case '/register':
        return MaterialPageRoute(builder: (_) => const RegisterScreen());
      case '/otp':
        if (state is AuthOTPRequired) {
          return MaterialPageRoute(builder: (_) => const OtpScreen());
        }
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case '/pin-setup':
        return MaterialPageRoute(builder: (_) => const PinSetupScreen());
      case '/forgot-password':
        return MaterialPageRoute(builder: (_) => const ForgotPasswordScreen());
      case '/reset-password':
        final args = settings.arguments;
        final resetToken = args is String ? args : null;
        return MaterialPageRoute(
          builder: (_) => ResetPasswordScreen(resetToken: resetToken),
        );
      case '/wallet':
        return MaterialPageRoute(builder: (_) => const WalletScreen());
      case '/home':
        return MaterialPageRoute(builder: (_) => const HomeScreen());
      case '/splash':
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case '/transaction-detail':
        final args = settings.arguments;
        if (args is TransactionModel) {
          return MaterialPageRoute(
            builder: (_) => TransactionDetailScreen(transaction: args),
          );
        }
        return MaterialPageRoute(builder: (_) => const WalletScreen());
      case '/deposit':
        return MaterialPageRoute(builder: (_) => const DepositScreen());
      case '/deposit-history':
        return MaterialPageRoute(builder: (_) => const DepositHistoryScreen());
      case '/transfer':
        return MaterialPageRoute(builder: (_) => const TransferScreen());
      case '/transfer-history':
        return MaterialPageRoute(builder: (_) => const TransferHistoryScreen());
      case '/ppob':
        return MaterialPageRoute(builder: (_) => const PPOBScreen());
      case '/withdrawal':
        return MaterialPageRoute(builder: (_) => const WithdrawalScreen());
      case '/profile':
        return MaterialPageRoute(builder: (_) => const ProfileScreen());
      case '/kyc':
        return MaterialPageRoute(builder: (_) => const KYCScreen());
      case '/points':
        return MaterialPageRoute(builder: (_) => const PointsScreen());
      case '/membership':
        return MaterialPageRoute(builder: (_) => const MembershipScreen());
      case '/notification':
        return MaterialPageRoute(builder: (_) => const NotificationScreen());
      case '/admin':
        return MaterialPageRoute(builder: (_) => const Scaffold(body: Center(child: Text('Admin Home'))));
      case '/admin/notifications':
        return MaterialPageRoute(builder: (_) => const AdminNotificationScreen());
      case '/admin/tickets':
        return MaterialPageRoute(builder: (_) => const TicketListScreen());
      case '/admin/cron':
        return MaterialPageRoute(builder: (_) => const CronMonitorScreen());
      case '/admin/audit':
        return MaterialPageRoute(builder: (_) => const AuditTrailScreen());
      case '/admin/config':
        return MaterialPageRoute(builder: (_) => const AppConfigScreen());
      default:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
    }
  }

  static const _privateRoutes = <String>[
    '/',
    '/wallet',
    '/deposit',
    '/deposit-history',
    '/transfer',
    '/transfer-history',
    '/ppob',
    '/withdrawal',
    '/profile',
    '/kyc',
    '/points',
    '/membership',
    '/notification',
    '/admin',
    '/home',
    '/admin/notifications',
    '/admin/tickets',
    '/admin/cron',
    '/admin/audit',
    '/admin/config',
  ];
}
