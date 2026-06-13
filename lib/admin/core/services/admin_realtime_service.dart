import 'dart:async';

import '../../../core/services/supabase_service.dart';

class AdminRealtimeService {
  AdminRealtimeService._internal();
  static final AdminRealtimeService instance = AdminRealtimeService._internal();

  final _notifController = StreamController<Map<String, dynamic>>.broadcast();

  void init() {
    final client = SupabaseAuthService().client;

    // notifications table
    final notifChannel = client.realtime.channel('public:notifications')
      ..onPostgresChanges(
        event: RealtimeListenTypes.postgresChanges,
        schema: 'public',
        table: 'notifications',
        callback: (payload, [ref]) {
          _notifController.add(payload.record ?? <String, dynamic>{});
        },
      ).subscribe();

    // kyc_submissions
    final kycChannel = client.realtime.channel('public:kyc_submissions')
      ..onPostgresChanges(
        event: RealtimeListenTypes.postgresChanges,
        schema: 'public',
        table: 'kyc_submissions',
        callback: (payload, [ref]) {
          _notifController.add({'type': 'kyc', 'payload': payload.record ?? <String, dynamic>{}});
        },
      ).subscribe();

    // withdraw_requests
    final withdrawChannel = client.realtime.channel('public:withdraw_requests')
      ..onPostgresChanges(
        event: RealtimeListenTypes.postgresChanges,
        schema: 'public',
        table: 'withdraw_requests',
        callback: (payload, [ref]) {
          _notifController.add({'type': 'withdraw', 'payload': payload.record ?? <String, dynamic>{}});
        },
      ).subscribe();

    // transactions
    final txChannel = client.realtime.channel('public:transactions')
      ..onPostgresChanges(
        event: RealtimeListenTypes.postgresChanges,
        schema: 'public',
        table: 'transactions',
        callback: (payload, [ref]) {
          _notifController.add({'type': 'tx', 'payload': payload.record ?? <String, dynamic>{}});
        },
      ).subscribe();
  }

  void onNotification(void Function(Map<String, dynamic>) cb) {
    _notifController.stream.listen(cb);
  }

  void dispose() {
    _notifController.close();
  }
}
