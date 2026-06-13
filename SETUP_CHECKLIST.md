# Flutter PPOB Backend Integration - Setup Checklist

Checklist lengkap untuk setup dan integrasi backend.

## ✅ Pre-Setup

- [ ] Flutter SDK installed dan updated
- [ ] Node.js backend server ready
- [ ] Supabase project created dan active
- [ ] Server IP address ready
- [ ] Android/iOS emulator atau device ready

## ✅ Project Setup

- [ ] Clone repository
- [ ] Run `flutter pub get`
- [ ] Verify `pubspec.yaml` contains all dependencies:
  - [ ] supabase_flutter
  - [ ] http
  - [ ] flutter_secure_storage
  - [ ] provider
  - [ ] logger
  - [ ] shared_preferences
  - [ ] dio

## ✅ Configuration

- [ ] Update `lib/core/constants/app_constants.dart`:
  - [ ] Verify Supabase URL
  - [ ] Verify Supabase Anon Key
  - [ ] Update `apiUrl` with server IP address (replace IP_TERMUX)
  
- [ ] Update `lib/core/config/environment_config.dart`:
  - [ ] Set development server IP
  - [ ] Set staging server URL (if applicable)
  - [ ] Set production server URL (if applicable)

## ✅ Services Implementation

- [ ] **SecureStorageService** (`lib/core/services/secure_storage_service.dart`)
  - [ ] Review token storage logic
  - [ ] Test save/retrieve token
  - [ ] Test clear all functionality

- [ ] **ApiService** (`lib/core/services/api_service.dart`)
  - [ ] Verify JWT header is added to all requests
  - [ ] Test GET/POST/PUT/DELETE/PATCH methods
  - [ ] Verify error handling (401, 5xx, etc.)

- [ ] **AuthService** (`lib/core/services/auth_service.dart`)
  - [ ] Review verifyOtp() implementation
  - [ ] Review logout() implementation
  - [ ] Test token refresh logic
  - [ ] Verify JWT token is stored after login

- [ ] **SupabaseAuthService** (`lib/core/services/supabase_service.dart`)
  - [ ] Initialize in main()
  - [ ] Test Supabase connection
  - [ ] Test realtime subscriptions

- [ ] **AdvancedApiService** (`lib/core/services/advanced_api_service.dart`)
  - [ ] Review auto-refresh token logic
  - [ ] Test 401 error handling

## ✅ Repositories & Data Layer

- [ ] Create repositories for each feature:
  - [ ] TransactionRepository
  - [ ] UserRepository
  - [ ] PaymentRepository
  - [ ] etc.

- [ ] Each repository should use ApiService for HTTP calls:
  - [ ] GET requests
  - [ ] POST requests (create)
  - [ ] PUT requests (update)
  - [ ] PATCH requests (partial update)
  - [ ] DELETE requests

- [ ] Implement error handling:
  - [ ] Handle 401 (token expired)
  - [ ] Handle network errors
  - [ ] Handle validation errors (4xx)
  - [ ] Handle server errors (5xx)

## ✅ UI Layer

- [ ] Create login screen:
  - [ ] Phone input field
  - [ ] OTP input field
  - [ ] Login button
  - [ ] Error handling UI

- [ ] Create main app screens:
  - [ ] Dashboard/Home
  - [ ] Transaction list
  - [ ] Payment form
  - [ ] User profile

- [ ] Add state management:
  - [ ] AuthProvider (login/logout state)
  - [ ] UserProvider (current user data)
  - [ ] TransactionProvider (transaction list)

## ✅ Testing

### Manual Testing

- [ ] Test login flow:
  - [ ] [ ] Verify OTP endpoint is called
  - [ ] [ ] Verify JWT token is saved
  - [ ] [ ] Verify user is logged in
  - [ ] [ ] Verify navigation to home screen

- [ ] Test API calls:
  - [ ] [ ] Get user transactions
  - [ ] [ ] Create transaction
  - [ ] [ ] Update transaction
  - [ ] [ ] Delete transaction

- [ ] Test token refresh:
  - [ ] [ ] Wait for token to expire
  - [ ] [ ] Make API call (should auto-refresh)
  - [ ] [ ] Verify new token is saved

- [ ] Test logout:
  - [ ] [ ] Token is cleared from storage
  - [ ] [ ] User redirected to login
  - [ ] [ ] All data is cleared

- [ ] Test error scenarios:
  - [ ] [ ] Network unavailable
  - [ ] [ ] Invalid credentials
  - [ ] [ ] Expired token
  - [ ] [ ] Invalid OTP
  - [ ] [ ] Server down

### Unit Testing

- [ ] Write tests for ApiService
- [ ] Write tests for AuthService
- [ ] Write tests for repositories
- [ ] Write tests for models

### Integration Testing

- [ ] Test full login flow
- [ ] Test transaction creation flow
- [ ] Test logout flow
- [ ] Test auto token refresh

## ✅ Security

- [ ] Verify JWT token is stored in secure storage (NOT shared preferences):
  - [ ] [ ] iOS: Uses Keychain
  - [ ] [ ] Android: Uses KeyStore or EncryptedSharedPreferences

- [ ] Verify JWT token is cleared on logout

- [ ] Verify sensitive data is NOT logged:
  - [ ] [ ] No token in logs
  - [ ] [ ] No passwords in logs
  - [ ] [ ] No OTP in logs (after verification)

- [ ] Implement certificate pinning (for production):
  - [ ] [ ] Pin SSL certificate
  - [ ] [ ] Handle certificate rotation

- [ ] Verify API calls use HTTPS (in production):
  - [ ] [ ] Use https:// URLs
  - [ ] [ ] Valid SSL certificate

## ✅ Performance

- [ ] Implement pagination for lists:
  - [ ] [ ] Limit items per page (e.g., 20)
  - [ ] [ ] Implement "load more" button

- [ ] Optimize API calls:
  - [ ] [ ] Cache data locally (SharedPreferences/Hive)
  - [ ] [ ] Use lazy loading where appropriate

- [ ] Monitor network requests:
  - [ ] [ ] Check request/response times
  - [ ] [ ] Optimize large payloads

## ✅ Monitoring & Logging

- [ ] Setup logging:
  - [ ] [ ] Development: Verbose logging
  - [ ] [ ] Staging: Moderate logging
  - [ ] [ ] Production: Minimal logging (only errors)

- [ ] Monitor errors:
  - [ ] [ ] Setup error tracking service (e.g., Sentry)
  - [ ] [ ] Alert on critical errors

- [ ] Monitor API health:
  - [ ] [ ] Track successful/failed requests
  - [ ] [ ] Track response times

## ✅ Deployment

### Development Build

- [ ] [ ] Debug APK/IPA created
- [ ] [ ] Tested on Android emulator/device
- [ ] [ ] Tested on iOS simulator/device

### Staging Build

- [ ] [ ] Release APK/IPA created
- [ ] [ ] ProGuard rules configured (Android)
- [ ] [ ] Bitcode enabled (iOS)
- [ ] [ ] Code signing configured

### Production Build

- [ ] [ ] Final release APK/IPA created
- [ ] [ ] All optimizations enabled
- [ ] [ ] All logging disabled
- [ ] [ ] Certificate pinning enabled
- [ ] [ ] HTTPS enforced

## ✅ Documentation

- [ ] README.md updated
- [ ] BACKEND_SETUP.md reviewed
- [ ] API endpoints documented
- [ ] Troubleshooting guide created
- [ ] Architecture diagram created

## ✅ Post-Deployment

- [ ] Monitor app analytics
- [ ] Track crash reports
- [ ] Monitor API health
- [ ] Gather user feedback
- [ ] Plan next iterations

---

## 🚀 Quick Start Commands

```bash
# Setup
flutter pub get
flutter pub run build_runner build

# Run development
flutter run --flavor dev -t lib/main_dev.dart

# Run staging
flutter run --flavor staging -t lib/main_staging.dart

# Run production
flutter run --flavor prod -t lib/main_prod.dart

# Build APK
flutter build apk --flavor dev

# Build iOS
flutter build ios --flavor dev

# Run tests
flutter test
```

## 🐛 Common Issues & Solutions

### Issue: "Connection refused to backend"
**Solution:** Verify IP address in AppConstants, ensure backend is running

### Issue: "JWT token invalid/expired"
**Solution:** Check token refresh logic, verify token format, check server time sync

### Issue: "Secure storage returns null"
**Solution:** Verify SecureStorageService initialization, check permissions

### Issue: "Supabase auth fails"
**Solution:** Verify URL and Anon Key, check Supabase project is active

### Issue: "CORS error from backend"
**Solution:** Configure CORS on backend, allow Flutter app origin

---

**Status:** Ready for development ✅

Last Updated: 2024-06-13
