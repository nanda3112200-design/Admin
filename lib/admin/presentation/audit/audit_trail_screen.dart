import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/services/api_client.dart';

class AuditTrailScreen extends StatefulWidget {
  const AuditTrailScreen({Key? key}) : super(key: key);

  @override
  State<AuditTrailScreen> createState() => _AuditTrailScreenState();
}

class _AuditTrailScreenState extends State<AuditTrailScreen> {
  final ApiClient _api = ApiClient();
  List<Map<String, dynamic>> _items = [];
  bool _loading = false;
  String? _error;
  final _adminCtrl = TextEditingController();
  final _actionCtrl = TextEditingController();
  DateTimeRange? _range;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final qp = <String, dynamic>{};
    if (_adminCtrl.text.isNotEmpty) qp['admin'] = _adminCtrl.text.trim();
    if (_actionCtrl.text.isNotEmpty) qp['action'] = _actionCtrl.text.trim();
    if (_range != null) {
      qp['from'] = _range!.start.toIso8601String();
      qp['to'] = _range!.end.toIso8601String();
    }
    final res = await _api.get('/api/admin/audit', queryParameters: qp);
    if (res.success && res.data != null) {
      final items = (res.data!['data'] as List<dynamic>?) ?? [];
      setState(() => _items = items.map((e) => e as Map<String, dynamic>).toList());
    } else {
      setState(() => _error = res.error);
    }
    setState(() => _loading = false);
  }

  void _exportCsv() {
    final rows = <List<String>>[];
    rows.add(['Admin', 'Action', 'Target', 'IP', 'Time']);
    for (final r in _items) {
      rows.add([
        r['admin']?.toString() ?? '',
        r['action']?.toString() ?? '',
        r['target']?.toString() ?? '',
        r['ip']?.toString() ?? '',
        r['created_at']?.toString() ?? '',
      ]);
    }
    final csv = const ListToCsvConverter().convert(rows);
    showDialog(context: context, builder: (context) => AlertDialog(title: const Text('Export CSV'), content: SelectableText(csv), actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))]));
  }

  Future<void> _pickRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(context: context, firstDate: DateTime(now.year - 2), lastDate: now, initialDateRange: _range);
    if (picked != null) setState(() => _range = picked);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Audit Trail'), actions: [IconButton(onPressed: _exportCsv, icon: const Icon(Icons.download))]),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(children: [
          Row(children: [Expanded(child: TextField(controller: _adminCtrl, decoration: const InputDecoration(labelText: 'Admin'))), const SizedBox(width: 8), Expanded(child: TextField(controller: _actionCtrl, decoration: const InputDecoration(labelText: 'Action'))), const SizedBox(width: 8), ElevatedButton(onPressed: _pickRange, child: const Text('Pilih Range'))]),
          const SizedBox(height: 8),
          Row(children: [ElevatedButton(onPressed: _load, child: const Text('Filter')), const SizedBox(width: 8), ElevatedButton(onPressed: () {setState(() { _adminCtrl.clear(); _actionCtrl.clear(); _range = null;}); _load();}, child: const Text('Reset'))]),
          const SizedBox(height: 12),
          Expanded(child: _loading ? const Center(child: CircularProgressIndicator()) : _error != null ? Center(child: Text(_error!)) : SingleChildScrollView(scrollDirection: Axis.horizontal, child: DataTable(columns: const [DataColumn(label: Text('Admin')), DataColumn(label: Text('Action')), DataColumn(label: Text('Target')), DataColumn(label: Text('IP')), DataColumn(label: Text('Waktu'))], rows: _items.map((r) {final ts = DateTime.tryParse(r['created_at']?.toString() ?? '') ?? DateTime.now(); return DataRow(cells: [DataCell(Text(r['admin']?.toString() ?? '-')), DataCell(Text(r['action']?.toString() ?? '-')), DataCell(Text(r['target']?.toString() ?? '-')), DataCell(Text(r['ip']?.toString() ?? '-')), DataCell(Text(DateFormat('dd/MM/yyyy HH:mm').format(ts)))]);} ).toList()))),
        ]),
      ),
    );
  }
}

class ListToCsvConverter {
  const ListToCsvConverter();
  String convert(List<List<String>> rows) {
    final buf = StringBuffer();
    for (final r in rows) {
      buf.writeln(r.map((c) => '"${c.replaceAll('"', '""')}"').join(','));
    }
    return buf.toString();
  }
}
