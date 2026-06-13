import 'package:flutter/material.dart';

import '../../../core/services/supabase_service.dart';

class ErrorHandler {
  static void handleHttpStatus(BuildContext context, int status) {
    if (status == 401) {
      // logout and redirect login
      SupabaseAuthService().logout();
      Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
    } else if (status == 403) {
      showDialog(context: context, builder: (c) => const AlertDialog(title: Text('Akses Ditolak'), content: Text('Anda tidak memiliki izin untuk mengakses halaman ini')));
    } else if (status >= 500) {
      showDialog(context: context, builder: (c) => AlertDialog(title: const Text('Server Error'), content: const Text('Terjadi kesalahan server'), actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('Tutup')), TextButton(onPressed: () { Navigator.pop(c); /* TODO: retry logic */}, child: const Text('Retry'))]));
    }
  }
}
