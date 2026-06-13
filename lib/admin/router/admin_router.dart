import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/services/supabase_service.dart';
import '../presentation/notifications/admin_notification_screen.dart';
import '../presentation/cron/cron_monitor_screen.dart';
import '../presentation/audit/audit_trail_screen.dart';
import '../presentation/tickets/ticket_list_screen.dart';
import '../presentation/config/app_config_screen.dart';

class AdminRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/admin',
    routes: [
      GoRoute(path: '/admin', builder: (ctx, state) => const _AdminRoot()),
      GoRoute(path: '/admin/notifications', builder: (ctx, state) => const AdminNotificationScreen()),
      GoRoute(path: '/admin/tickets', builder: (ctx, state) => const TicketListScreen()),
      GoRoute(path: '/admin/cron', builder: (ctx, state) => const CronMonitorScreen()),
      GoRoute(path: '/admin/audit', builder: (ctx, state) => const AuditTrailScreen()),
      GoRoute(path: '/admin/config', builder: (ctx, state) => const AppConfigScreen()),
    ],
    redirect: (context, state) async {
      final supabase = SupabaseAuthService();
      final user = supabase.getCurrentUser();
      final loggingIn = state.subloc == '/login' || state.subloc == '/';
      if (user == null && !loggingIn) return '/login';
      // If user exists but not admin, redirect to user app home
      final meta = supabase.getUserMetadata();
      final isAdmin = (meta != null && (meta['role'] == 'admin' || meta['is_admin'] == true));
      if (user != null && !isAdmin && state.subloc.startsWith('/admin')) return '/';
      return null;
    },
    // GoRouter requires a Listenable; use a ValueNotifier that flips when auth state changes
    refreshListenable: _AuthChangeNotifier.instance,
  );
}

class _AdminRoot extends StatelessWidget {
  const _AdminRoot({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) => const Scaffold(body: Center(child: Text('Admin Home')));
}

class _AuthChangeNotifier extends ValueNotifier<int> {
  _AuthChangeNotifier._internal() : super(0) {
    // listen to auth state changes and notify listeners
    SupabaseAuthService().authStateChanges.listen((_) {
      value++;
    });
  }

  static final _AuthChangeNotifier instance = _AuthChangeNotifier._internal();
}
