import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../data/repositories/broadcast_repository.dart';

class CreateBroadcastScreen extends StatefulWidget {
  const CreateBroadcastScreen({Key? key}) : super(key: key);

  @override
  State<CreateBroadcastScreen> createState() => _CreateBroadcastScreenState();
}

class _CreateBroadcastScreenState extends State<CreateBroadcastScreen> {
  final _titleController = TextEditingController();
  final _messageController = TextEditingController();
  final _targetController = TextEditingController();
  final BroadcastRepository _repository = BroadcastRepository();
  String _target = 'all';
  bool _schedule = false;
  DateTime _scheduledAt = DateTime.now().add(const Duration(minutes: 10));
  bool _isLoading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _messageController.dispose();
    _targetController.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _scheduledAt,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date == null) return;
    final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_scheduledAt));
    if (time == null) return;
    setState(() => _scheduledAt = DateTime(date.year, date.month, date.day, time.hour, time.minute));
  }

  Future<void> _previewAndSend() async {
    final title = _titleController.text.trim();
    final message = _messageController.text.trim();
    if (title.isEmpty || message.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Judul dan pesan wajib diisi')));
      return;
    }

    final payload = {
      'title': title,
      'message': message,
      'target': _target,
      'target_ids': _target == 'user_specific' ? _targetController.text.split(',').map((s) => s.trim()).toList() : null,
      'scheduled_at': _schedule ? _scheduledAt.toIso8601String() : null,
    };

    // Optional: show confirmation and estimated recipients (backend needed to estimate)
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Broadcast'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Judul: $title'),
            const SizedBox(height: 8),
            Text('Pesan: $message'),
            const SizedBox(height: 8),
            Text('Target: $_target'),
            if (_target == 'user_specific') ...[
              const SizedBox(height: 8),
              Text('User IDs: ${_targetController.text}'),
            ],
            if (_schedule) ...[
              const SizedBox(height: 8),
              Text('Jadwal: ${DateFormat('dd MMM yyyy HH:mm').format(_scheduledAt)}'),
            ]
          ],
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')), ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Kirim'))],
      ),
    );

    if (confirmed != true) return;

    setState(() => _isLoading = true);
    final result = await _repository.sendBroadcast(payload as Map<String, dynamic>);
    setState(() => _isLoading = false);
    if (result.success) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Broadcast terkirim')));
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result.error ?? 'Gagal mengirim broadcast')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buat Broadcast')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            TextField(controller: _titleController, decoration: const InputDecoration(labelText: 'Judul', border: OutlineInputBorder())),
            const SizedBox(height: 12),
            TextField(controller: _messageController, decoration: const InputDecoration(labelText: 'Pesan', border: OutlineInputBorder()), maxLines: 5),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _target,
              decoration: const InputDecoration(labelText: 'Target'),
              items: const [
                DropdownMenuItem(value: 'all', child: Text('Semua User')),
                DropdownMenuItem(value: 'premium', child: Text('User Premium')),
                DropdownMenuItem(value: 'by_level', child: Text('User by Level')),
                DropdownMenuItem(value: 'user_specific', child: Text('User Tertentu (IDs)')),
              ],
              onChanged: (v) => setState(() => _target = v ?? 'all'),
            ),
            if (_target == 'user_specific') ...[
              const SizedBox(height: 8),
              TextField(controller: _targetController, decoration: const InputDecoration(labelText: 'User IDs (comma separated)', border: OutlineInputBorder())),
            ],
            const SizedBox(height: 12),
            SwitchListTile(
              title: const Text('Jadwalkan kirim'),
              value: _schedule,
              onChanged: (v) => setState(() => _schedule = v),
            ),
            if (_schedule) ...[
              OutlinedButton(onPressed: _pickDateTime, child: Text('Pilih waktu: ${DateFormat('dd MMM yyyy HH:mm').format(_scheduledAt)}')),
            ],
            const SizedBox(height: 16),
            ElevatedButton(onPressed: _isLoading ? null : _previewAndSend, child: _isLoading ? const CircularProgressIndicator() : const Text('Preview & Kirim')),
          ],
        ),
      ),
    );
  }
}
