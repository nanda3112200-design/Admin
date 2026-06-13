/// Environment Configuration
/// Gunakan ini untuk switch antara dev/staging/production

enum Environment {
  development,
  staging,
  production,
}

class EnvironmentConfig {
  static Environment environment = Environment.development;

  // Supabase Configuration
  static const Map<Environment, String> supabaseUrls = {
    Environment.development:
        'https://ekbescwqymtqvbjmxxhu.supabase.co',
    Environment.staging:
        'https://ekbescwqymtqvbjmxxhu.supabase.co',
    Environment.production:
        'https://ekbescwqymtqvbjmxxhu.supabase.co',
  };

  static const Map<Environment, String> supabaseAnonKeys = {
    Environment.development:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImVrYmVzY3dxeW10cXZiam14eGh1Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODEwNTMzMDYsImV4cCI6MjA5NjYyOTMwNn0.BVPbT8M6DX0wf-7UX1ftdLNznKtgkys-_Qu5kXcLx4Q',
    Environment.staging:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImVrYmVzY3dxeW10cXZiam14eGh1Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODEwNTMzMDYsImV4cCI6MjA5NjYyOTMwNn0.BVPbT8M6DX0wf-7UX1ftdLNznKtgkys-_Qu5kXcLx4Q',
    Environment.production:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImVrYmVzY3dxeW10cXZiam14eGh1Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODEwNTMzMDYsImV4cCI6MjA5NjYyOTMwNn0.BVPbT8M6DX0wf-7UX1ftdLNznKtgkys-_Qu5kXcLx4Q',
  };

  // Node.js Backend API URLs
  static const Map<Environment, String> apiUrls = {
    Environment.development: 'http://192.168.1.100:3000',
    // Ganti 192.168.1.100 dengan IP Termux/Server Anda
    Environment.staging: 'http://staging-api.example.com:3000',
    Environment.production: 'http://api.example.com:3000',
  };

  // Timeout configurations (ms)
  static const Map<Environment, int> connectTimeouts = {
    Environment.development: 30000,
    Environment.staging: 30000,
    Environment.production: 45000,
  };

  static const Map<Environment, int> requestTimeouts = {
    Environment.development: 60000,
    Environment.staging: 60000,
    Environment.production: 120000,
  };

  // Enable logging
  static const Map<Environment, bool> enableLogging = {
    Environment.development: true,
    Environment.staging: true,
    Environment.production: false,
  };

  // Debug mode
  static const Map<Environment, bool> debugMode = {
    Environment.development: true,
    Environment.staging: true,
    Environment.production: false,
  };

  // Getter untuk current config
  static String get supabaseUrl =>
      supabaseUrls[environment] ?? supabaseUrls[Environment.development]!;

  static String get supabaseAnonKey =>
      supabaseAnonKeys[environment] ??
      supabaseAnonKeys[Environment.development]!;

  static String get apiUrl =>
      apiUrls[environment] ?? apiUrls[Environment.development]!;

  static int get connectTimeout =>
      connectTimeouts[environment] ??
      connectTimeouts[Environment.development]!;

  static int get requestTimeout =>
      requestTimeouts[environment] ??
      requestTimeouts[Environment.development]!;

  static bool get isLogging =>
      enableLogging[environment] ??
      enableLogging[Environment.development]!;

  static bool get isDebug =>
      debugMode[environment] ?? debugMode[Environment.development]!;

  static String get environmentName => environment.name.toUpperCase();

  /// Print current configuration
  static void printConfig() {
    print('''
╔═══════════════════════════════════════════════════════════════╗
║                  Environment Configuration                   ║
╠═══════════════════════════════════════════════════════════════╣
║ Environment:         $environmentName
║ API URL:             $apiUrl
║ Supabase URL:        $supabaseUrl
║ Debug Mode:          $isDebug
║ Logging Enabled:     $isLogging
║ Connect Timeout:     $connectTimeout ms
║ Request Timeout:     $requestTimeout ms
╚═══════════════════════════════════════════════════════════════╝
    ''');
  }
}

/// Usage in main.dart:
/// 
/// ```dart
/// void main() async {
///   WidgetsFlutterBinding.ensureInitialized();
///   
///   // Set environment (usually from build flavor or environment variable)
///   EnvironmentConfig.environment = Environment.development;
///   EnvironmentConfig.printConfig();
///   
///   await SupabaseAuthService.initialize();
///   runApp(const MyApp());
/// }
/// ```

/// Build flavors in pubspec.yaml:
/// 
/// flutter:
///   flavors:
///     dev:
///       - development
///     staging:
///       - staging
///     prod:
///       - production
///
/// Run dengan:
/// - Development: flutter run --flavor dev -t lib/main_dev.dart
/// - Staging: flutter run --flavor staging -t lib/main_staging.dart
/// - Production: flutter run --flavor prod -t lib/main_prod.dart
