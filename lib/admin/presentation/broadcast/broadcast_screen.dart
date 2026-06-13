import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../data/repositories/broadcast_repository.dart';

class BroadcastScreen extends StatefulWidget {
  const BroadcastScreen({Key? key}) : super(key: key);

  @override
  State<BroadcastScreen> createState() => _BroadcastScreenState();
}

class _BroadcastScreenState extends State<BroadcastScreen> {
  final BroadcastRepository _repository = BroadcastRepository();
  List<Map<String, dynamic>> _items = [];
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadBroadcasts();
  }

  Future<void> _loadBroadcasts() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    final result = await _repository.getBroadcasts();
    if (result.success && result.data != null) {
      setState(() => _items = result.data!);
    } else {
      setState(() => _error = result.error);
    }
    setState(() => _isLoading = false);
  }

  void _openCreate() async {
    final sent = await Navigator.push<bool?>(
      context,
      MaterialPageRoute(builder: (_) => const CreateBroadcastScreen()),
    );
    if (sent == true) _loadBroadcasts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Broadcast Messages'),
        actions: [IconButton(onPressed: _loadBroadcasts, icon: const Icon(Icons.refresh))],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? Center(child: Text(_error!))
                : Column(
                    children: [
                      ElevatedButton.icon(onPressed: _openCreate, icon: const Icon(Icons.send), label: const Text('Kirim Broadcast')),
                      const SizedBox(height: 12),
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: DataTable(
                            columns: const [
                              DataColumn(label: Text('Judul')),
                              DataColumn(label: Text('Pesan')),
                              DataColumn(label: Text('Target')),
                              DataColumn(label: Text('Tanggal')),
                              DataColumn(label: Text('Status')),
                            ],
                            rows: _items.map((item) {
                              final createdAt = DateTime.tryParse(item['created_at']?.toString() ?? '') ?? DateTime.now();
                              return DataRow(cells: [
                                DataCell(Text(item['title']?.toString() ?? '-')),
                                DataCell(Text(item['message']?.toString() ?? '-')),
                                DataCell(Text(item['target']?.toString() ?? '-')),
                                DataCell(Text(DateFormat('dd MMM yyyy HH:mm').format(createdAt))),
                                DataCell(Text(item['status']?.toString() ?? '-')),
                              ]);
                            }).toList(),
                          ),
                        ),
                      ),
                    ],
                  ),
      ),
    );
  }
}
