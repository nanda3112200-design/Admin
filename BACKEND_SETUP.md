# Backend Connection Setup - Flutter PPOB App

Panduan lengkap untuk setup backend connection menggunakan Supabase dan Node.js Backend.

## 📋 Daftar Isi
- [Arsitektur Sistem](#arsitektur-sistem)
- [Instalasi & Setup](#instalasi--setup)
- [Konfigurasi](#konfigurasi)
- [Services Overview](#services-overview)
- [Usage Examples](#usage-examples)
- [API Endpoints](#api-endpoints)
- [Troubleshooting](#troubleshooting)

## 🏗️ Arsitektur Sistem

```
┌─────────────────────────────────────────────────────────────┐
│                    Flutter PPOB App                          │
│                   (User Interface)                           │
└──────────────┬──────────────────────────────┬────────────────┘
               │                              │
        ┌──────▼──────┐            ┌──────────▼──────────┐
        │  Supabase   │            │  Node.js Backend   │
        │  (Auth &    │            │  (API & Logic)     │
        │  Realtime)  │            │                    │
        └─────────────┘            └────────────────────┘
               │                              │
        User Auth & Session         JWT Token Management
        Realtime Updates             API Transactions
```

## 🚀 Instalasi & Setup

### 1. Install Dependencies

```bash
flutter pub get
```

Semua dependencies sudah terdaftar di `pubspec.yaml`:
- `supabase_flutter` - Supabase auth dan realtime
- `http` - HTTP client untuk Node.js backend
- `flutter_secure_storage` - Secure token storage
- `provider` - State management
- `logger` - Logging utility

### 2. Update Configuration

Edit `lib/core/constants/app_constants.dart` dan ganti `IP_TERMUX` dengan IP address server Anda:

```dart
static const String apiUrl = 'http://YOUR_SERVER_IP:3000';
```

### 3. Initialize Supabase di main()

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseAuthService.initialize();
  runApp(const MyApp());
}
```

## ⚙️ Konfigurasi

### AppConstants
File: `lib/core/constants/app_constants.dart`

Berisi semua konfigurasi:
- Supabase URL dan Anon Key (untuk auth & realtime)
- Node.js Backend URL (untuk API calls)
- Storage keys untuk JWT token
- Request timeout settings

```dart
class AppConstants {
  // Supabase Configuration
  static const String supabaseUrl = 'https://ekbescwqymtqvbjmxxhu.supabase.co';
  static const String supabaseAnonKey = '...';
  
  // Node.js Backend
  static const String apiUrl = 'http://IP_TERMUX:3000';
  
  // Storage Keys
  static const String jwtTokenKey = 'jwt_token';
  static const String userIdKey = 'user_id';
}
```

## 🔧 Services Overview

### 1. SecureStorageService
**File:** `lib/core/services/secure_storage_service.dart`

Mengelola penyimpanan JWT token secara aman menggunakan Flutter Secure Storage.

```dart
// Save token
await SecureStorageService().saveToken(token);

// Get token
final token = await SecureStorageService().getToken();

// Clear all (logout)
await SecureStorageService().clearAll();
```

### 2. ApiService
**File:** `lib/core/services/api_service.dart`

HTTP client yang otomatis menambahkan JWT token ke setiap request.

```dart
// GET request
final response = await ApiService().get('/api/transactions');

// POST request
final response = await ApiService().post(
  '/api/transactions',
  body: {'amount': 50000, 'type': 'topup'},
);

// PUT/PATCH/DELETE juga tersedia
```

**Header yang otomatis ditambahkan:**
```
Content-Type: application/json
Accept: application/json
Authorization: Bearer {jwt_token}
```

### 3. AuthService
**File:** `lib/core/services/auth_service.dart`

Mengelola login/logout dan token management.

```dart
// Login dengan OTP
final result = await AuthService().verifyOtp(
  phone: '62821234567',
  otp: '123456',
);

if (result.success) {
  print('Login berhasil!');
} else {
  print('Error: ${result.error}');
}

// Logout
await AuthService().logout();

// Check login status
final isLoggedIn = await AuthService().isLoggedIn();
```

### 4. SupabaseAuthService
**File:** `lib/core/services/supabase_service.dart`

Mengelola Supabase authentication dan realtime updates.

```dart
// Get current user
final user = SupabaseAuthService().getCurrentUser();

// Listen to auth state changes
SupabaseAuthService().authStateChanges.listen((state) {
  print('Auth state: ${state.event}');
});

// Subscribe to balance changes (realtime)
final subscription = SupabaseAuthService().subscribeToBalanceChanges(userId);
```

## 📝 Usage Examples

### Login Flow

```dart
import 'package:setup_core_admin/core/services/auth_service.dart';
import 'package:setup_core_admin/core/services/supabase_service.dart';

class LoginPage extends StatefulWidget {
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _authService = AuthService();
  final _supabaseService = SupabaseAuthService();

  Future<void> _handleLogin(String phone, String otp) async {
    // Login dengan Node.js backend (verifikasi OTP)
    final result = await _authService.verifyOtp(
      phone: phone,
      otp: otp,
    );

    if (result.success) {
      // Token sudah tersimpan di secure storage
      // Bisa langsung melakukan API calls
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Login berhasil')),
      );
      
      // Navigate to home
      Navigator.pushReplacementNamed(context, '/home');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${result.error}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: Center(
        child: ElevatedButton(
          onPressed: () => _handleLogin('62821234567', '123456'),
          child: const Text('Login with OTP'),
        ),
      ),
    );
  }
}
```

### Make API Call with JWT Token

```dart
import 'package:setup_core_admin/core/services/api_service.dart';

class TransactionListPage extends StatefulWidget {
  @override
  State<TransactionListPage> createState() => _TransactionListPageState();
}

class _TransactionListPageState extends State<TransactionListPage> {
  final _apiService = ApiService();

  Future<void> _loadTransactions() async {
    try {
      // GET request ke /api/transactions
      // JWT token otomatis ditambahkan di header
      final response = await _apiService.get('/api/transactions');

      if (ApiService.isSuccessResponse(response)) {
        final data = ApiService.parseJson(response);
        print('Transactions: ${data['data']}');
      } else if (ApiService.isUnauthorized(response)) {
        // Token expired, logout
        Navigator.pushReplacementNamed(context, '/login');
      }
    } catch (e) {
      print('Error: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Transactions')),
      body: Center(
        child: ElevatedButton(
          onPressed: _loadTransactions,
          child: const Text('Load Transactions'),
        ),
      ),
    );
  }
}
```

### Using Repository Pattern

```dart
import 'package:setup_core_admin/data/repositories/transaction_repository.dart';

class TransactionScreen extends StatefulWidget {
  @override
  State<TransactionScreen> createState() => _TransactionScreenState();
}

class _TransactionScreenState extends State<TransactionScreen> {
  final _repository = TransactionRepository();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Transactions')),
      body: FutureBuilder(
        future: _repository.getTransactions(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final transactions = snapshot.data ?? [];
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

### Realtime Updates dengan Supabase

```dart
class BalanceScreen extends StatefulWidget {
  @override
  State<BalanceScreen> createState() => _BalanceScreenState();
}

class _BalanceScreenState extends State<BalanceScreen> {
  final _supabaseService = SupabaseAuthService();
  late RealtimeChannel _subscription;

  @override
  void initState() {
    super.initState();
    final userId = _supabaseService.getUserId();
    
    if (userId != null) {
      // Subscribe ke balance changes
      _subscription = _supabaseService.subscribeToBalanceChanges(userId);
    }
  }

  @override
  void dispose() {
    _subscription.unsubscribe();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Balance')),
      body: StreamBuilder(
        stream: _supabaseService
            .getUserProfileStream(_supabaseService.getUserId() ?? ''),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final users = snapshot.data ?? [];
          if (users.isEmpty) return const Center(child: Text('No data'));

          final user = users.first;
          return Center(
            child: Text('Balance: Rp. ${user['balance']}'),
          );
        },
      ),
    );
  }
}
```

## 🔗 API Endpoints

### Authentication
```
POST /api/auth/login/verify-otp
Body: {
  "phone": "62821234567",
  "otp": "123456"
}
Response: {
  "token": "eyJhbGciOiJIUzI1NiIs...",
  "refresh_token": "...",
  "user_id": "uuid",
  "email": "user@example.com"
}

Header yang diperlukan untuk request berikutnya:
Authorization: Bearer {token}

POST /api/auth/logout
```

### Transactions
```
GET /api/transactions
- Get semua transactions user

GET /api/transactions/{id}
- Get detail transaction

POST /api/transactions
Body: {
  "type": "topup|transfer|payment",
  "amount": 50000,
  "metadata": {}
}

PUT /api/transactions/{id}
Body: { "status": "completed|failed|pending" }

PATCH /api/transactions/{id}/cancel

DELETE /api/transactions/{id}

GET /api/transactions/summary
```

Semua endpoints memerlukan JWT token di header:
```
Authorization: Bearer {jwt_token}
```

## 🐛 Troubleshooting

### Token tidak tersimpan?
- Pastikan `flutter_secure_storage` sudah diinitialize
- Check permissions untuk storage

### 401 Unauthorized Error?
- Token mungkin expired, perlu refresh
- Coba login ulang

### Connection timeout?
- Pastikan IP server benar di `AppConstants.apiUrl`
- Check firewall/network connectivity
- Pastikan backend server berjalan

### Supabase connection error?
- Verify URL dan Anon Key di `AppConstants`
- Check internet connection
- Pastikan Supabase project aktif

### Realtime tidak update?
- Subscribe harus dilakukan di StatefulWidget
- Jangan lupa unsubscribe di dispose()

## 📚 Dokumentasi Referensi
- [Supabase Flutter Documentation](https://supabase.com/docs/reference/flutter/overview)
- [Flutter HTTP Package](https://pub.dev/packages/http)
- [Flutter Secure Storage](https://pub.dev/packages/flutter_secure_storage)

---

**Siap untuk development! Selamat coding!** 🎉
