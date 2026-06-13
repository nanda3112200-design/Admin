import 'package:flutter/material.dart';

import '../../data/repositories/broadcast_repository.dart';
import '../../core/services/admin_realtime_service.dart';

class AdminNotificationScreen extends StatefulWidget {
  const AdminNotificationScreen({Key? key}) : super(key: key);

  @override
  State<AdminNotificationScreen> createState() => _AdminNotificationScreenState();
}

class _AdminNotificationScreenState extends State<AdminNotificationScreen> {
  final _repo = BroadcastRepository();
  final _realtime = AdminRealtimeService.instance;
  List<Map<String, dynamic>> _items = [];
  bool _loading = false;
  String? _filter;

  @override
  void initState() {
    super.initState();
    _load();
    _realtime.onNotification((data) {
      setState(() => _items.insert(0, data));
    });
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    // Using broadcast repo to fetch notifications endpoint `/api/admin/notifications` is optional; adjust as backend provides
    final r = await _repo.getBroadcasts();
    if (r.success && r.data != null) _items = r.data!;
    setState(() => _loading = false);
  }

  Future<void> _markRead(Map<String, dynamic> item) async {
    // placeholder: call api to mark read
    setState(() => item['read'] = true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Admin Notifications')),
      body: RefreshIndicator(
        onRefresh: _load,
        child: _loading ? const Center(child: CircularProgressIndicator()) : ListView.builder(
          itemCount: _items.length,
          itemBuilder: (ctx, idx) {
            final it = _items[idx];
            final type = it['type'] ?? 'system';
            if (_filter != null && _filter != type) return const SizedBox.shrink();
            return ListTile(
              title: Text(it['title'] ?? it['message'] ?? '-'),
              subtitle: Text(it['message']?.toString() ?? '-'),
              trailing: IconButton(icon: const Icon(Icons.done), onPressed: () => _markRead(it)),
            );
          },
        ),
      ),
    );
  }
}
