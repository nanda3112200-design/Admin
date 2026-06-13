import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../data/repositories/cron_repository.dart';

class CronMonitorScreen extends StatefulWidget {
  const CronMonitorScreen({Key? key}) : super(key: key);

  @override
  State<CronMonitorScreen> createState() => _CronMonitorScreenState();
}

class _CronMonitorScreenState extends State<CronMonitorScreen> {
  final CronRepository _repo = CronRepository();
  bool _loading = false;
  Map<String, Map<String, dynamic>> _lastInfo = {};
  String? _error;

  final List<String> _jobs = [
    'expire_memberships',
    'expire_vouchers',
    'expire_points',
    'cleanup_token',
    'cleanup_otp',
    'cleanup_sessions',
    'remind_kyc_sla',
    'check_pending_ppob',
  ];

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      for (final job in _jobs) {
        final r = await _repo.getCronLogs(job: job, limit: 1);
        if (r.success && r.data != null && r.data!.isNotEmpty) {
          _lastInfo[job] = r.data!.first;
        } else {
          _lastInfo[job] = {'status': 'unknown', 'last_run': null, 'duration': null};
        }
      }
    } catch (e) {
      _error = e.toString();
    }
    setState(() => _loading = false);
  }

  Future<void> _runJob(String job) async {
    setState(() => _loading = true);
    final r = await _repo.runJob(job);
    setState(() => _loading = false);
    if (r.success) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Job $job dijalankan')));
      _loadAll();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(r.error ?? 'Gagal jalankan job')));
    }
  }

  Future<void> _showLogs(String job) async {
    setState(() => _loading = true);
    final r = await _repo.getCronLogs(job: job, limit: 10);
    setState(() => _loading = false);
    if (!r.success || r.data == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(r.error ?? 'Gagal ambil logs')));
      return;
    }
    await showDialog(context: context, builder: (context) => AlertDialog(title: Text('Logs: $job'), content: SizedBox(width: double.maxFinite, child: ListView(children: r.data!.map((log) => ListTile(title: Text(log['status']?.toString() ?? '-'), subtitle: Text('${log['message'] ?? ''}\n${log['started_at'] ?? ''} — ${log['duration'] ?? ''}s'))).toList())), actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))]));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cron Monitor')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? Center(child: Text(_error!))
                : ListView.builder(
                    itemCount: _jobs.length,
                    itemBuilder: (context, idx) {
                      final job = _jobs[idx];
                      final info = _lastInfo[job];
                      final lastRun = info?['started_at'] != null ? DateTime.tryParse(info!['started_at']) : null;
                      final status = info?['status']?.toString() ?? 'unknown';
                      final duration = info?['duration']?.toString() ?? '-';
                      final badgeColor = status == 'success' ? Colors.green : (status == 'failed' ? Colors.red : Colors.grey);
                      return Card(
                        child: ListTile(
                          title: Text(job),
                          subtitle: Text('Last run: ${lastRun != null ? DateFormat('dd/MM/yyyy HH:mm:ss').format(lastRun) : '-'} • Duration: ${duration}s'),
                          trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                            Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4), decoration: BoxDecoration(color: badgeColor, borderRadius: BorderRadius.circular(12)), child: Text(status, style: const TextStyle(color: Colors.white))),
                            IconButton(onPressed: () => _runJob(job), icon: const Icon(Icons.play_arrow)),
                            IconButton(onPressed: () => _showLogs(job), icon: const Icon(Icons.list)),
                          ]),
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}
