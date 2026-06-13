import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../data/repositories/ticket_repository.dart';

class TicketListScreen extends StatefulWidget {
  const TicketListScreen({Key? key}) : super(key: key);

  @override
  State<TicketListScreen> createState() => _TicketListScreenState();
}

class _TicketListScreenState extends State<TicketListScreen> with SingleTickerProviderStateMixin {
  final TicketRepository _repo = TicketRepository();
  TabController? _tabController;
  List<Map<String, dynamic>> _items = [];
  bool _loading = false;
  String? _error;
  String? _priorityFilter;

  final List<String> _tabs = ['open', 'in_progress', 'closed'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
    _tabController!.addListener(_onTabChanged);
    _load();
  }

  void _onTabChanged() {
    if (!_tabController!.indexIsChanging) _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final status = _tabs[_tabController!.index];
    final result = await _repo.listTickets(status: status, priority: _priorityFilter);
    if (result.success && result.data != null) {
      setState(() => _items = result.data!);
    } else {
      setState(() => _error = result.error);
    }
    setState(() => _loading = false);
  }

  Future<void> _assignTicket(Map<String, dynamic> ticket) async {
    final adminId = await showDialog<String>(
      context: context,
      builder: (context) {
        final ctrl = TextEditingController(text: ticket['assigned_to']?.toString() ?? '');
        return AlertDialog(
          title: const Text('Assign ke admin'),
          content: TextField(controller: ctrl, decoration: const InputDecoration(labelText: 'Admin ID')),
          actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')), ElevatedButton(onPressed: () => Navigator.pop(context, ctrl.text.trim()), child: const Text('Assign'))],
        );
      },
    );
    if (adminId == null || adminId.isEmpty) return;
    final res = await _repo.assignTicket(ticket['id'].toString(), adminId);
    if (res.success) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tiket diassign')));
      _load();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res.error ?? 'Gagal assign')));
    }
  }

  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final openCount = _items.where((i) => i['status'] == 'open').length;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ticket Center'),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [const Text('Open'), const SizedBox(width: 6), Chip(label: Text(openCount.toString()), backgroundColor: Colors.redAccent,)])),
            const Tab(text: 'In Progress'),
            const Tab(text: 'Closed'),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Row(
              children: [
                const Text('Filter Prioritas:'),
                const SizedBox(width: 8),
                ChoiceChip(label: const Text('All'), selected: _priorityFilter == null, onSelected: (_) => setState(() => _priorityFilter = null..also(() => _load()))),
                const SizedBox(width: 6),
                ChoiceChip(label: const Text('Low'), selected: _priorityFilter == 'low', onSelected: (_) => setState(() => _priorityFilter = 'low'..also(() => _load()))),
                const SizedBox(width: 6),
                ChoiceChip(label: const Text('Medium'), selected: _priorityFilter == 'medium', onSelected: (_) => setState(() => _priorityFilter = 'medium'..also(() => _load()))),
                const SizedBox(width: 6),
                ChoiceChip(label: const Text('High'), selected: _priorityFilter == 'high', onSelected: (_) => setState(() => _priorityFilter = 'high'..also(() => _load()))),
                const SizedBox(width: 6),
                ChoiceChip(label: const Text('Urgent'), selected: _priorityFilter == 'urgent', onSelected: (_) => setState(() => _priorityFilter = 'urgent'..also(() => _load()))),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _error != null
                      ? Center(child: Text(_error!))
                      : SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: DataTable(
                            columns: const [
                              DataColumn(label: Text('ID')),
                              DataColumn(label: Text('User')),
                              DataColumn(label: Text('Subjek')),
                              DataColumn(label: Text('Prioritas')),
                              DataColumn(label: Text('Assigned To')),
                              DataColumn(label: Text('Tanggal')),
                              DataColumn(label: Text('Last Reply')),
                              DataColumn(label: Text('Status')),
                              DataColumn(label: Text('Aksi')),
                            ],
                            rows: _items.map((t) {
                              final created = DateTime.tryParse(t['created_at'] ?? '') ?? DateTime.now();
                              final lastReply = DateTime.tryParse(t['last_reply_at'] ?? '') ?? DateTime.now();
                              return DataRow(cells: [
                                DataCell(Text(t['id'].toString()), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TicketDetailScreen(ticketId: t['id'].toString())).then((_) => _load()))),
                                DataCell(Text(t['user_name']?.toString() ?? '-')),
                                DataCell(Text(t['subject']?.toString() ?? '-')),
                                DataCell(Text(t['priority']?.toString() ?? '-')),
                                DataCell(Text(t['assigned_to']?.toString() ?? '-')),
                                DataCell(Text(DateFormat('dd/MM/yyyy').format(created))),
                                DataCell(Text(DateFormat('dd/MM/yyyy').format(lastReply))),
                                DataCell(Text(t['status']?.toString() ?? '-')),
                                DataCell(Row(children: [IconButton(onPressed: () => _assignTicket(t), icon: const Icon(Icons.person_add)), IconButton(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TicketDetailScreen(ticketId: t['id'].toString())).then((_) => _load())), icon: const Icon(Icons.open_in_new))])),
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

// Helper to mimic Kotlin-style also for inline setState chained calls
extension _Also<T> on T {
  T also(void Function() fn) {
    fn();
    return this;
  }
}

class TicketDetailScreen extends StatelessWidget {
  final String ticketId;
  const TicketDetailScreen({Key? key, required this.ticketId}) : super(key: key);

  @override
  Widget build(BuildContext context) => Scaffold(body: Center(child: Text('Open ticket $ticketId')));
}
