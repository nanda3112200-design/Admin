import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/supabase_service.dart';

final supabaseAuthServiceProvider = Provider<SupabaseAuthService>((ref) {
  return SupabaseAuthService();
});
