# Quick Reference - Commands & Code Snippets

Panduan cepat untuk common tasks dan code snippets.

## 🚀 Quick Start Commands

```bash
# Setup project
flutter pub get

# Run app (development)
flutter run

# Run with specific flavor
flutter run --flavor dev -t lib/main_dev.dart

# Run tests
flutter test

# Build APK
flutter build apk --release

# Build iOS
flutter build ios --release

# Clean build
flutter clean && flutter pub get

# Generate code (json_serializable)
flutter pub run build_runner build

# Analyze code
flutter analyze

# Format code
dart format lib/

# Get dependencies
flutter pub get

# Update dependencies
flutter pub upgrade
```

## 💻 Common Code Snippets

### Initialize App in main()
```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Set environment
  EnvironmentConfig.environment = Environment.development;
  EnvironmentConfig.printConfig();
  
  // Initialize Supabase
  await SupabaseAuthService.initialize();
  
  runApp(const MyApp());
}
```

### Login Screen Implementation
```dart
class LoginPage extends StatefulWidget {
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _authService = AuthService();
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();

  Future<void> _handleLogin() async {
    final result = await _authService.verifyOtp(
      phone: _phoneController.text,
      otp: _otpController.text,
    );

    if (result.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Login berhasil')),
      );
      Navigator.pushReplacementNamed(context, '/home');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${result.error}')),
      );
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _phoneController,
              decoration: const InputDecoration(labelText: 'Phone'),
            ),
            TextField(
              controller: _otpController,
              decoration: const InputDecoration(labelText: 'OTP'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _handleLogin,
              child: const Text('Login'),
            ),
          ],
        ),
      ),
    );
  }
}
```

### API Call with Repository
```dart
class TransactionRepository {
  final ApiService _apiService = ApiService();

  Future<List<Transaction>> getTransactions() async {
    try {
      final response = await _apiService.get('/api/transactions');
      
      if (ApiService.isSuccessResponse(response)) {
        final data = ApiService.parseJson(response);
        final transactions = data['data'] as List;
        
        return transactions
            .map((tx) => Transaction.fromJson(tx))
            .toList();
      } else if (ApiService.isUnauthorized(response)) {
        throw Exception('Session expired. Please login again.');
      } else {
        throw Exception('Failed to fetch transactions');
      }
    } catch (e) {
      print('Error: $e');
      rethrow;
    }
  }
}
```

### List Screen with FutureBuilder
```dart
class TransactionListScreen extends StatefulWidget {
  @override
  State<TransactionListScreen> createState() => _TransactionListScreenState();
}

class _TransactionListScreenState extends State<TransactionListScreen> {
  final _repository = TransactionRepository();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Transactions')),
      body: FutureBuilder<List<Transaction>>(
        future: _repository.getTransactions(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );
          }

          final transactions = snapshot.data ?? [];
          
          if (transactions.isEmpty) {
            return const Center(child: Text('No transactions'));
          }

          return ListView.builder(
            itemCount: transactions.length,
            itemBuilder: (context, index) {
              final tx = transactions[index];
              return ListTile(
                title: Text(tx.type),
                subtitle: Text('Rp. ${tx.amount}'),
                trailing: Text(tx.status),
              );
            },
          );
        },
      ),
    );
  }
}
```

### Create Transaction
```dart
Future<void> _createTransaction() async {
  try {
    final transaction = await TransactionRepository().createTransaction(
      type: 'topup',
      amount: 50000,
      metadata: {'method': 'credit_card'},
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Transaction created: ${transaction.id}')),
    );
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Error: $e')),
    );
  }
}
```

### Logout
```dart
Future<void> _handleLogout() async {
  final authService = AuthService();
  final result = await authService.logout();

  if (result.success) {
    Navigator.pushReplacementNamed(context, '/login');
  } else {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Logout failed: ${result.error}')),
    );
  }
}
```

### Check Login Status
```dart
@override
void initState() {
  super.initState();
  _checkLoginStatus();
}

Future<void> _checkLoginStatus() async {
  final isLoggedIn = await AuthService().isLoggedIn();
  
  if (!mounted) return;
  
  if (isLoggedIn) {
    Navigator.pushReplacementNamed(context, '/home');
  } else {
    Navigator.pushReplacementNamed(context, '/login');
  }
}
```

### Realtime Updates
```dart
class BalanceScreen extends StatefulWidget {
  @override
  State<BalanceScreen> createState() => _BalanceScreenState();
}

class _BalanceScreenState extends State<BalanceScreen> {
  final _supabaseService = SupabaseAuthService();

  @override
  Widget build(BuildContext context) {
    final userId = _supabaseService.getUserId() ?? '';

    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: _supabaseService.getUserProfileStream(userId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        final users = snapshot.data ?? [];
        if (users.isEmpty) {
          return const Center(child: Text('No data'));
        }

        final user = users.first;
        return Center(
          child: Text('Balance: Rp. ${user['balance']}'),
        );
      },
    );
  }
}
```

## 🔍 Debug Tips

### Check Stored Token
```dart
Future<void> debugCheckToken() async {
  final token = await SecureStorageService().getToken();
  print('Stored token: $token');
}
```

### Test API Connection
```dart
Future<void> debugTestApi() async {
  try {
    final response = await ApiService().get('/api/health');
    print('Status: ${response.statusCode}');
    print('Body: ${response.body}');
  } catch (e) {
    print('Error: $e');
  }
}
```

### Check Current User
```dart
Future<void> debugCheckUser() async {
  final authService = AuthService();
  final isLoggedIn = await authService.isLoggedIn();
  final userId = await authService.getCurrentUserId();
  final email = await authService.getCurrentUserEmail();
  
  print('Is logged in: $isLoggedIn');
  print('User ID: $userId');
  print('Email: $email');
}
```

### Print Configuration
```dart
void debugPrintConfig() {
  EnvironmentConfig.printConfig();
}
```

## 📋 Common API Calls

### GET Transactions
```dart
final response = await ApiService().get('/api/transactions');
final data = ApiService.parseJson(response);
print('Transactions: ${data['data']}');
```

### Create Transaction
```dart
final response = await ApiService().post(
  '/api/transactions',
  body: {
    'type': 'topup',
    'amount': 50000,
    'metadata': {},
  },
);
final data = ApiService.parseJson(response);
print('Created: ${data['data']}');
```

### Update Transaction
```dart
final response = await ApiService().put(
  '/api/transactions/txn_123',
  body: {'status': 'completed'},
);
final data = ApiService.parseJson(response);
print('Updated: ${data['data']}');
```

### Cancel Transaction
```dart
final response = await ApiService().patch(
  '/api/transactions/txn_123/cancel',
);
final data = ApiService.parseJson(response);
print('Cancelled: ${data['data']}');
```

### Delete Transaction
```dart
final response = await ApiService().delete('/api/transactions/txn_123');
if (ApiService.isSuccessResponse(response)) {
  print('Deleted successfully');
}
```

## 🛠️ Error Handling Patterns

### Basic Error Handling
```dart
try {
  final result = await AuthService().verifyOtp(
    phone: phone,
    otp: otp,
  );
  
  if (result.success) {
    // Success
  } else {
    // Handle error
    print('Error: ${result.error}');
  }
} catch (e) {
  // Handle exception
  print('Exception: $e');
}
```

### Network Error Handling
```dart
try {
  final response = await ApiService().get('/api/transactions');
  
  if (ApiService.isSuccessResponse(response)) {
    // Success
  } else if (ApiService.isUnauthorized(response)) {
    // Token expired, logout
    await AuthService().logout();
    Navigator.pushReplacementNamed(context, '/login');
  } else if (response.statusCode >= 500) {
    // Server error, retry later
    print('Server error: ${response.statusCode}');
  } else {
    // Client error
    print('Error: ${response.statusCode}');
  }
} on TimeoutException {
  print('Request timeout');
} on SocketException {
  print('Network error');
} catch (e) {
  print('Unexpected error: $e');
}
```

## 📱 State Management with Provider

### AuthProvider Setup
```dart
import 'package:provider/provider.dart';

class AuthProvider extends ChangeNotifier {
  final _authService = AuthService();
  bool _isLoggedIn = false;
  String? _userId;
  
  bool get isLoggedIn => _isLoggedIn;
  String? get userId => _userId;
  
  Future<bool> login(String phone, String otp) async {
    final result = await _authService.verifyOtp(
      phone: phone,
      otp: otp,
    );
    
    if (result.success) {
      _isLoggedIn = true;
      _userId = result.data?['user_id'];
      notifyListeners();
      return true;
    }
    return false;
  }
  
  Future<void> logout() async {
    await _authService.logout();
    _isLoggedIn = false;
    _userId = null;
    notifyListeners();
  }
}
```

### Use Provider in main()
```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseAuthService.initialize();
  
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
      ],
      child: const MyApp(),
    ),
  );
}
```

### Use Provider in Widget
```dart
class LoginPage extends StatefulWidget {
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<AuthProvider>(
        builder: (context, authProvider, _) {
          return Column(
            children: [
              TextField(controller: _phoneController),
              TextField(controller: _otpController),
              ElevatedButton(
                onPressed: () async {
                  final success = await authProvider.login(
                    _phoneController.text,
                    _otpController.text,
                  );
                  
                  if (success) {
                    Navigator.pushReplacementNamed(context, '/home');
                  }
                },
                child: const Text('Login'),
              ),
            ],
          );
        },
      ),
    );
  }
}
```

## 🔐 Security Best Practices

### Secure Token Storage
```dart
// ✅ DO - Secure storage
await SecureStorageService().saveToken(token);

// ❌ DON'T - Plain storage
// SharedPreferences.getInstance().then((pref) {
//   pref.setString('token', token);  // INSECURE!
// });
```

### Secure API Calls
```dart
// ✅ DO - JWT auto-attached by ApiService
final response = await ApiService().get('/api/transactions');

// ❌ DON'T - Manual header construction
// http.get(
//   Uri.parse(url),
//   headers: {'Authorization': 'Bearer $token'},  // Hard to manage
// );
```

### Logout Cleanup
```dart
// ✅ DO - Clear everything
await AuthService().logout();  // Clears token & user data

// ❌ DON'T - Partial cleanup
// await SecureStorageService().clearToken();  // Incomplete!
```

## 📞 Useful Links

| Resource | URL |
|----------|-----|
| Dart API Docs | https://api.dart.dev |
| Flutter Docs | https://flutter.dev/docs |
| Supabase Docs | https://supabase.com/docs |
| HTTP Package | https://pub.dev/packages/http |
| Provider Package | https://pub.dev/packages/provider |
| Logger Package | https://pub.dev/packages/logger |

---

**Last Updated:** 2024-06-13
