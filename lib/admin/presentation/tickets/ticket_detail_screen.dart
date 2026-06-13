import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../data/repositories/ticket_repository.dart';

class TicketDetailScreen extends StatefulWidget {
  final String ticketId;
  const TicketDetailScreen({Key? key, required this.ticketId}) : super(key: key);

  @override
  State<TicketDetailScreen> createState() => _TicketDetailScreenState();
}

class _TicketDetailScreenState extends State<TicketDetailScreen> {
  final TicketRepository _repo = TicketRepository();
  Map<String, dynamic>? _ticket;
  List<dynamic> _thread = [];
  bool _loading = false;
  final TextEditingController _replyCtrl = TextEditingController();
  String? _selectedPriority;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final res = await _repo.getTicket(widget.ticketId);
    if (res.success && res.data != null) {
      setState(() {
        _ticket = res.data!;
        _thread = res.data!['thread'] as List<dynamic>? ?? [];
        _selectedPriority = res.data!['priority']?.toString();
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res.error ?? 'Gagal memuat tiket')));
    }
    setState(() => _loading = false);
  }

  Future<void> _sendReply() async {
    final msg = _replyCtrl.text.trim();
    if (msg.isEmpty) return;
    setState(() => _loading = true);
    final res = await _repo.replyTicket(widget.ticketId, msg);
    setState(() => _loading = false);
    if (res.success) {
      _replyCtrl.clear();
      _load();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res.error ?? 'Gagal mengirim balasan')));
    }
  }

  Future<void> _closeTicket() async {
    final confirm = await showDialog<bool>(context: context, builder: (context) => AlertDialog(title: const Text('Tutup tiket?'), actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')), ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Tutup'))]));
    if (confirm != true) return;
    setState(() => _loading = true);
    final res = await _repo.closeTicket(widget.ticketId);
    setState(() => _loading = false);
    if (res.success) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tiket ditutup')));
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res.error ?? 'Gagal menutup tiket')));
    }
  }

  Future<void> _changePriority(String? p) async {
    if (p == null) return;
    setState(() => _loading = true);
    final res = await _repo.updatePriority(widget.ticketId, p);
    setState(() => _loading = false);
    if (res.success) {
      setState(() => _selectedPriority = p);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Prioritas diubah')));
      _load();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res.error ?? 'Gagal ubah prioritas')));
    }
  }

  Future<void> _assign() async {
    final adminId = await showDialog<String>(context: context, builder: (context) {final ctrl = TextEditingController(text: _ticket?['assigned_to']?.toString() ?? ''); return AlertDialog(title: const Text('Assign ke admin'), content: TextField(controller: ctrl, decoration: const InputDecoration(labelText: 'Admin ID')), actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')), ElevatedButton(onPressed: () => Navigator.pop(context, ctrl.text.trim()), child: const Text('Assign'))]);});
    if (adminId == null || adminId.isEmpty) return;
    setState(() => _loading = true);
    final res = await _repo.assignTicket(widget.ticketId, adminId);
    setState(() => _loading = false);
    if (res.success) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tiket diassign')));
      _load();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res.error ?? 'Gagal assign')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Ticket #${widget.ticketId}')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _ticket == null
              ? const Center(child: Text('Tiket tidak ditemukan'))
              : Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(_ticket!['subject']?.toString() ?? '-', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 8),
                            Text('Dikirim oleh: ${_ticket!['user_name'] ?? '-'}'),
                            const SizedBox(height: 4),
                            Text('Email: ${_ticket!['user_email'] ?? '-'}'),
                            const SizedBox(height: 4),
                            Text('Status: ${_ticket!['status'] ?? '-'}'),
                            const SizedBox(height: 8),
                            Row(children: [
                              ElevatedButton(onPressed: _closeTicket, child: const Text('Tutup Tiket')),
                              const SizedBox(width: 8),
                              ElevatedButton(onPressed: _assign, child: const Text('Assign')),
                              const SizedBox(width: 8),
                              DropdownButton<String>(value: _selectedPriority, hint: const Text('Ubah Prioritas'), items: const [DropdownMenuItem(value: 'low', child: Text('Low')), DropdownMenuItem(value: 'medium', child: Text('Medium')), DropdownMenuItem(value: 'high', child: Text('High')), DropdownMenuItem(value: 'urgent', child: Text('Urgent'))], onChanged: _changePriority),
                            ])
                          ]),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: ListView.builder(
                          itemCount: _thread.length,
                          itemBuilder: (context, idx) {
                            final row = _thread[idx] as Map<String, dynamic>;
                            final ts = DateTime.tryParse(row['created_at']?.toString() ?? '') ?? DateTime.now();
                            final isAdmin = row['sender_role'] == 'admin';
                            return Align(
                              alignment: isAdmin ? Alignment.centerRight : Alignment.centerLeft,
                              child: Card(
                                color: isAdmin ? Colors.blue.shade50 : Colors.grey.shade100,
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                    Text(row['message']?.toString() ?? '-'),
                                    const SizedBox(height: 6),
                                    Text('${row['sender_name'] ?? (isAdmin ? 'Admin' : 'User')} • ${DateFormat('dd/MM/yyyy HH:mm').format(ts)}', style: const TextStyle(fontSize: 11, color: Colors.black54)),
                                  ]),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(children: [Expanded(child: TextField(controller: _replyCtrl, decoration: const InputDecoration(hintText: 'Tulis balasan...', border: OutlineInputBorder()))), const SizedBox(width: 8), ElevatedButton(onPressed: _sendReply, child: const Text('Kirim'))])
                    ],
                  ),
                ),
    );
  }
}
