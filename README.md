# Setup-Core-Admin

Flutter PPOB (Payment Point of Business) Admin App dengan Backend Integration menggunakan Supabase dan Node.js

## 📚 Dokumentasi

- **[BACKEND_SETUP.md](BACKEND_SETUP.md)** - Panduan lengkap setup backend connection
- **[SETUP_CHECKLIST.md](SETUP_CHECKLIST.md)** - Checklist untuk setup dan development

## 🏗️ Project Structure

```
lib/
├── main.dart                           # Entry point
├── core/
│   ├── config/
│   │   └── environment_config.dart    # Environment configuration (dev/staging/prod)
│   ├── constants/
│   │   └── app_constants.dart         # Supabase & Backend config
│   └── services/
│       ├── api_service.dart           # HTTP client dengan JWT auto-attach
│       ├── auth_service.dart          # Login/Logout/Token management
│       ├── advanced_api_service.dart  # Auto token refresh
│       ├── secure_storage_service.dart # Secure JWT storage
│       └── supabase_service.dart      # Supabase auth & realtime
└── data/
    └── repositories/
        ├── transaction_repository.dart # Example repository
        └── [other_repositories]
```

## 🚀 Quick Start

### 1. Setup Dependencies
```bash
flutter pub get
```

### 2. Configure Backend URL
Edit `lib/core/constants/app_constants.dart` dan ganti:
```dart
static const String apiUrl = 'http://YOUR_SERVER_IP:3000';
```

### 3. Initialize Supabase
Edit `lib/main.dart`:
```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseAuthService.initialize();
  runApp(const MyApp());
}
```

### 4. Run App
```bash
flutter run
```

## 📦 Dependencies

| Package | Purpose |
|---------|---------|
| supabase_flutter | Authentication & Realtime |
| http | HTTP client |
| flutter_secure_storage | Secure JWT storage |
| provider | State management |
| logger | Logging |
| shared_preferences | Local storage |
| dio | Advanced HTTP client |

## 🔐 Authentication Flow

```
1. User Login dengan OTP
   └─> AuthService.verifyOtp()
   └─> POST /api/auth/login/verify-otp
   └─> Terima JWT token
   └─> Simpan ke SecureStorage

2. Setiap API Request
   └─> ApiService menambahkan header
   └─> Authorization: Bearer {token}
   └─> Jika 401, auto refresh token

3. Logout
   └─> AuthService.logout()
   └─> POST /api/auth/logout
   └─> Clear SecureStorage
```

## 🛠️ Services

### ApiService
Membuat HTTP requests dengan JWT auto-attach:
```dart
final response = await ApiService().post(
  '/api/transactions',
  body: {'amount': 50000},
);
```

### AuthService
Mengelola login/logout/token:
```dart
final result = await AuthService().verifyOtp(
  phone: '62821234567',
  otp: '123456',
);
```

### SecureStorageService
Menyimpan JWT token secara aman:
```dart
await SecureStorageService().saveToken(token);
final token = await SecureStorageService().getToken();
```

### SupabaseAuthService
Realtime updates & Supabase auth:
```dart
SupabaseAuthService().subscribeToBalanceChanges(userId);
```

## 📝 API Endpoints

### Auth
- `POST /api/auth/login/verify-otp` - Verify OTP dan login
- `POST /api/auth/logout` - Logout user
- `POST /api/auth/refresh-token` - Refresh JWT token

### Transactions
- `GET /api/transactions` - Get user transactions
- `GET /api/transactions/{id}` - Get transaction detail
- `POST /api/transactions` - Create transaction
- `PUT /api/transactions/{id}` - Update transaction
- `PATCH /api/transactions/{id}/cancel` - Cancel transaction
- `DELETE /api/transactions/{id}` - Delete transaction
- `GET /api/transactions/summary` - Get transaction summary

**Semua endpoint memerlukan JWT token di header:**
```
Authorization: Bearer {jwt_token}
```

## 💡 Usage Examples

### Login
```dart
final authService = AuthService();
final result = await authService.verifyOtp(
  phone: '62821234567',
  otp: '123456',
);

if (result.success) {
  // Navigate to home
} else {
  // Show error
}
```

### Make API Call
```dart
final apiService = ApiService();
final response = await apiService.get('/api/transactions');

if (ApiService.isSuccessResponse(response)) {
  final data = ApiService.parseJson(response);
  // Handle data
}
```

### Using Repository Pattern
```dart
final repository = TransactionRepository();
final transactions = await repository.getTransactions();
```

## 🔄 Token Refresh

Automatic token refresh ketika mendapat 401:
```dart
final apiService = AdvancedApiService();
final response = await apiService.postWithRefresh(
  '/api/transactions',
  body: {'amount': 50000},
  fromJson: (json) => Transaction.fromJson(json),
);
```

## 📱 Supabase Realtime

Subscribe ke real-time updates:
```dart
final supabaseService = SupabaseAuthService();
supabaseService.subscribeToBalanceChanges(userId).subscribe();
```

## 🌍 Environment Configuration

Switch antara development/staging/production:
```dart
void main() async {
  EnvironmentConfig.environment = Environment.development;
  EnvironmentConfig.printConfig();
  
  await SupabaseAuthService.initialize();
  runApp(const MyApp());
}
```

## 📊 Logging

Development mode dengan verbose logging:
```dart
final logger = Logger();
logger.i('Info message');
logger.e('Error message');
```

## 🐛 Troubleshooting

| Problem | Solution |
|---------|----------|
| Connection refused | Verify backend IP dan port |
| 401 Unauthorized | Token invalid/expired, login ulang |
| Secure storage null | Check SecureStorageService initialization |
| Supabase error | Verify URL dan Anon Key |

Lihat [BACKEND_SETUP.md](BACKEND_SETUP.md) untuk troubleshooting lengkap.

## 📋 Setup Checklist

Lihat [SETUP_CHECKLIST.md](SETUP_CHECKLIST.md) untuk checklist lengkap setup dan testing.

## 🔗 Resources

- [Supabase Documentation](https://supabase.com/docs)
- [Flutter HTTP Package](https://pub.dev/packages/http)
- [Flutter Secure Storage](https://pub.dev/packages/flutter_secure_storage)
- [Clean Architecture in Flutter](https://resocoder.com/flutter-clean-architecture)

## 📝 License

MIT

## 👨‍💻 Author

Setup oleh GitHub Copilot Assistant

---

**Ready for Development! 🎉**