import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:provider/provider.dart';

import 'core/services/supabase_service.dart';
import 'core/theme/app_theme.dart';
import 'providers/providers.dart';
import 'providers/auth_provider.dart';
import 'router/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SupabaseAuthService.initialize();

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: AppProviders.all(),
      child: Builder(
        builder: (context) {
          final authProvider = Provider.of<AuthProvider>(context);

          return MaterialApp(
            title: 'Setup Core Admin',
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: ThemeMode.system,
            initialRoute: '/splash',
            onGenerateRoute: (settings) => AppRouter.generateRoute(settings, authProvider),
          );
        },
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Setup Core Admin'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Flutter PPOB App Backend Setup',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            const Text(
              'Konfigurasi Backend:',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 10),
            const Text(
              '✓ Supabase Auth & Realtime',
              style: TextStyle(fontSize: 14),
            ),
            const Text(
              '✓ Node.js Backend API',
              style: TextStyle(fontSize: 14),
            ),
            const Text(
              '✓ JWT Token Management',
              style: TextStyle(fontSize: 14),
            ),
            const Text(
              '✓ Secure Storage',
              style: TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () {
                _showSetupInfo(context);
              },
              child: const Text('View Setup Details'),
            ),
          ],
        ),
      ),
    );
  }

  void _showSetupInfo(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Setup Information'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                '📋 Setup Configuration:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              const Text('1. Dependencies installed in pubspec.yaml:'),
              const Text('   • supabase_flutter - Auth & Realtime'),
              const Text('   • http - Node.js Backend calls'),
              const Text('   • flutter_secure_storage - JWT Storage'),
              const SizedBox(height: 10),
              const Text('2. Services created:'),
              const Text('   • AppConstants - Configuration'),
              const Text('   • SecureStorageService - Token storage'),
              const Text('   • ApiService - HTTP client with JWT'),
              const Text('   • AuthService - Login/Logout/Token'),
              const Text('   • SupabaseAuthService - Supabase'),
              const SizedBox(height: 10),
              const Text('3. Usage Examples:'),
              const Text('   • Login: authService.verifyOtp()'),
              const Text('   • API Call: apiService.get("/api/...")'),
              const Text('   • Realtime: supabaseService.subscribeToBalanceChanges()'),
              const SizedBox(height: 15),
              Container(
                padding: const EdgeInsets.all(10),
                color: Colors.amber[50],
                child: const Text(
                  '⚠️ Remember: Update IP_TERMUX in AppConstants to your server IP',
                  style: TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
