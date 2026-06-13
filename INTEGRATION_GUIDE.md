# Integration Guide - Complete Backend Setup

Panduan lengkap untuk integrasi backend dengan Flutter app.

## 📦 Project Structure Setelah Setup

```
Setup-Core-Admin/
├── .git/
├── .env.example                  # Environment variables template
├── .gitignore                    # Git ignore rules
├── analysis_options.yaml         # Dart linter configuration
├── pubspec.yaml                  # Dependencies
├── README.md                     # Project overview
├── BACKEND_SETUP.md             # Detailed backend setup guide
├── SETUP_CHECKLIST.md           # Implementation checklist
├── INTEGRATION_GUIDE.md         # This file
│
└── lib/
    ├── main.dart                 # App entry point
    ├── core/
    │   ├── config/
    │   │   └── environment_config.dart    # Dev/Staging/Prod config
    │   │
    │   ├── constants/
    │   │   └── app_constants.dart         # API URLs & Supabase keys
    │   │
    │   └── services/
    │       ├── api_service.dart                 # HTTP client + JWT
    │       ├── auth_service.dart                # Login/Logout
    │       ├── advanced_api_service.dart        # Auto token refresh
    │       ├── secure_storage_service.dart      # Token storage
    │       └── supabase_service.dart            # Supabase auth & realtime
    │
    └── data/
        ├── models/                  # Data models
        │   └── [model_files]
        │
        ├── repositories/            # Repository pattern
        │   └── transaction_repository.dart  # Example
        │
        └── datasources/             # Data sources (optional)
            └── [datasource_files]
```

## 🔄 Data Flow

### 1. Login Flow
```
┌─────────────────┐
│   User Input    │
│  (Phone + OTP)  │
└────────┬────────┘
         │
         ▼
┌─────────────────────────────────────┐
│  AuthService.verifyOtp()            │
│  POST /api/auth/login/verify-otp   │
└────────┬────────────────────────────┘
         │
         ├─> ApiService (adds Authorization header)
         │
         └─> Node.js Backend
            (validates OTP)
         │
         ├─> Returns JWT Token
         │
         ▼
┌─────────────────────────────────────┐
│  SecureStorageService.saveToken()   │
│  (Encrypt & store JWT)              │
└─────────────────────────────────────┘
```

### 2. Regular API Call Flow
```
┌──────────────────────────────────┐
│  Repository Method               │
│  (e.g., getTransactions())       │
└────────┬─────────────────────────┘
         │
         ▼
┌──────────────────────────────────┐
│  ApiService.get()                │
│  AdvancedApiService.getWithRefresh()
└────────┬─────────────────────────┘
         │
         ├─> SecureStorageService.getToken()
         │   (Retrieve JWT from secure storage)
         │
         ├─> Add header: Authorization: Bearer {token}
         │
         ▼
┌──────────────────────────────────┐
│  Node.js Backend                 │
│  /api/endpoint                   │
└────────┬─────────────────────────┘
         │
         ├─> Verify JWT
         │
         ├─> Process request
         │
         └─> Return response
         │
         ▼
┌──────────────────────────────────┐
│  Check Response Status            │
├─────────┬─────────────────────────┤
│ 200-299 │ → Return parsed data    │
├─────────┼─────────────────────────┤
│   401   │ → Refresh token         │
│         │   → Retry request       │
├─────────┼─────────────────────────┤
│ 4xx/5xx │ → Return error          │
└─────────┴─────────────────────────┘
```

### 3. Token Refresh Flow
```
┌─────────────────────────────────┐
│  Receive 401 Response           │
└────────┬────────────────────────┘
         │
         ▼
┌─────────────────────────────────┐
│  AdvancedApiService._refreshToken()
└────────┬────────────────────────┘
         │
         ├─> Get refresh token from SecureStorage
         │
         ├─> POST /api/auth/refresh-token
         │
         ├─> Backend validates refresh token
         │
         ├─> Returns new JWT token
         │
         ▼
┌─────────────────────────────────┐
│  SecureStorageService.saveToken()
│  (Update JWT token)             │
└────────┬────────────────────────┘
         │
         ▼
┌─────────────────────────────────┐
│  Retry original request          │
│  with new JWT token             │
└─────────────────────────────────┘
```

## 🏗️ Architecture Layers

### 1. Presentation Layer (UI)
Responsibility: Display data & handle user interaction
```dart
class TransactionScreen extends StatefulWidget {
  @override
  State<TransactionScreen> createState() => _TransactionScreenState();
}

class _TransactionScreenState extends State<TransactionScreen> {
  final _repository = TransactionRepository();
  
  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _repository.getTransactions(),
      builder: (context, snapshot) {
        // Build UI based on snapshot state
      },
    );
  }
}
```

### 2. Repository Layer (Business Logic)
Responsibility: Orchestrate API calls & data transformation
```dart
class TransactionRepository {
  final ApiService _apiService = ApiService();
  
  Future<List<Transaction>> getTransactions() async {
    final response = await _apiService.get('/api/transactions');
    final data = ApiService.parseJson(response);
    return data['transactions']
        .map((tx) => Transaction.fromJson(tx))
        .toList();
  }
}
```

### 3. Service Layer (API & Storage)
Responsibility: HTTP calls, token management, secure storage
```dart
class ApiService {
  Future<http.Response> get(String endpoint) async {
    final token = await SecureStorageService().getToken();
    return await http.get(
      Uri.parse('$baseUrl$endpoint'),
      headers: {'Authorization': 'Bearer $token'},
    );
  }
}
```

### 4. Data Layer (Backend)
Responsibility: Validate JWT, process business logic, return data
```bash
Node.js Backend
├── /api/auth/login/verify-otp     # Verify OTP & return JWT
├── /api/auth/refresh-token         # Refresh JWT
├── /api/transactions               # Manage transactions
└── /api/[other-endpoints]
```

## 🔌 Integration Checklist

### Pre-Integration
- [ ] Backend API running on server IP:3000
- [ ] Supabase project created & credentials ready
- [ ] Database tables created (users, transactions, etc.)
- [ ] JWT secret key configured on backend
- [ ] CORS configured on backend

### Integration Steps

#### Step 1: Configure Constants
```dart
// lib/core/constants/app_constants.dart
static const String apiUrl = 'http://192.168.1.100:3000';  // Update IP
static const String supabaseUrl = 'https://...';
static const String supabaseAnonKey = 'eyJhb...';
```

#### Step 2: Initialize Services in main()
```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Supabase
  await SupabaseAuthService.initialize();
  
  // Print environment config
  EnvironmentConfig.printConfig();
  
  runApp(const MyApp());
}
```

#### Step 3: Create Login Screen
```dart
class LoginPage extends StatefulWidget {
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _authService = AuthService();
  
  Future<void> _handleLogin() async {
    final result = await _authService.verifyOtp(
      phone: _phoneController.text,
      otp: _otpController.text,
    );
    
    if (result.success) {
      Navigator.pushReplacementNamed(context, '/home');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${result.error}')),
      );
    }
  }
  
  @override
  Widget build(BuildContext context) {
    // Build login UI
  }
}
```

#### Step 4: Create Repositories
```dart
class TransactionRepository {
  final ApiService _apiService = ApiService();
  
  Future<List<Transaction>> getTransactions() async {
    final response = await _apiService.get('/api/transactions');
    // Parse & return data
  }
  
  Future<Transaction> createTransaction(Map<String, dynamic> data) async {
    final response = await _apiService.post(
      '/api/transactions',
      body: data,
    );
    // Parse & return data
  }
}
```

#### Step 5: Build UI Screens
```dart
class TransactionListScreen extends StatefulWidget {
  @override
  State<TransactionListScreen> createState() => _TransactionListScreenState();
}

class _TransactionListScreenState extends State<TransactionListScreen> {
  final _repository = TransactionRepository();
  late Future<List<Transaction>> _transactionsFuture;
  
  @override
  void initState() {
    super.initState();
    _transactionsFuture = _repository.getTransactions();
  }
  
  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Transaction>>(
      future: _transactionsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        }
        
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        
        final transactions = snapshot.data ?? [];
        return ListView.builder(
          itemCount: transactions.length,
          itemBuilder: (context, index) {
            return TransactionCard(transaction: transactions[index]);
          },
        );
      },
    );
  }
}
```

## 🔐 Security Best Practices

### 1. Token Storage
✅ DO:
- Store JWT in `flutter_secure_storage`
- Use encrypted storage (Keychain on iOS, Keystore on Android)
- Clear token on logout

❌ DON'T:
- Store token in SharedPreferences (plaintext)
- Log token in console
- Store token in code/constants

### 2. HTTPS
✅ DO:
- Use HTTPS in production
- Pin SSL certificates
- Verify certificate validity

❌ DON'T:
- Use HTTP in production
- Ignore SSL certificate errors
- Trust self-signed certificates

### 3. API Calls
✅ DO:
- Add `Authorization` header to all requests
- Validate response status codes
- Handle 401 errors gracefully
- Refresh token automatically

❌ DON'T:
- Make unauthenticated API calls
- Trust unvalidated responses
- Hardcode API keys in code

### 4. Error Handling
✅ DO:
- Log errors appropriately
- Show user-friendly error messages
- Retry failed requests automatically
- Timeout long-running requests

❌ DON'T:
- Expose sensitive error details to user
- Log sensitive data (token, password)
- Retry forever on server errors
- Ignore network errors

## 📊 Testing API Calls

### Using Postman/cURL
```bash
# Login
curl -X POST http://192.168.1.100:3000/api/auth/login/verify-otp \
  -H "Content-Type: application/json" \
  -d '{"phone": "62821234567", "otp": "123456"}'

# Response
{
  "token": "eyJhbGciOiJIUzI1NiIs...",
  "user_id": "uuid",
  "email": "user@example.com"
}

# Get Transactions (with JWT)
curl -X GET http://192.168.1.100:3000/api/transactions \
  -H "Authorization: Bearer eyJhbGciOiJIUzI1NiIs..."
```

### Using Flutter
```dart
// Test in main.dart or test file
Future<void> testApi() async {
  final authService = AuthService();
  
  // Test login
  final loginResult = await authService.verifyOtp(
    phone: '62821234567',
    otp: '123456',
  );
  
  if (loginResult.success) {
    print('✓ Login successful');
    
    // Test API call
    final apiService = ApiService();
    final response = await apiService.get('/api/transactions');
    
    if (ApiService.isSuccessResponse(response)) {
      print('✓ API call successful');
    } else {
      print('✗ API call failed: ${response.statusCode}');
    }
  } else {
    print('✗ Login failed: ${loginResult.error}');
  }
}
```

## 🚀 Deployment

### Development
```bash
flutter run
```

### Build APK (Debug)
```bash
flutter build apk --debug
```

### Build APK (Release)
```bash
flutter build apk --release
```

### Build iOS
```bash
flutter build ios --release
```

## 📝 Documentation Links

- [Complete Backend Setup Guide](BACKEND_SETUP.md)
- [Setup Checklist](SETUP_CHECKLIST.md)
- [Project README](README.md)
- [Supabase Docs](https://supabase.com/docs)
- [Flutter HTTP Package](https://pub.dev/packages/http)
- [Flutter Secure Storage](https://pub.dev/packages/flutter_secure_storage)

## 🆘 Common Issues

### Issue: 401 Unauthorized
**Cause:** Invalid or expired JWT token
**Solution:** 
1. Verify token format
2. Check backend JWT secret
3. Implement auto token refresh
4. Clear storage and re-login

### Issue: Connection Refused
**Cause:** Backend server not reachable
**Solution:**
1. Verify backend is running
2. Check server IP address
3. Verify firewall rules
4. Check network connectivity

### Issue: CORS Error
**Cause:** Browser/app blocked by CORS policy
**Solution:**
1. Configure CORS on backend
2. Add appropriate headers
3. Allow Flutter app origin

### Issue: Timeout
**Cause:** Request taking too long
**Solution:**
1. Increase timeout in config
2. Optimize backend performance
3. Check network connectivity
4. Reduce request payload size

---

**Ready for implementation!** 🎉

For questions or issues, refer to respective service documentation files.
