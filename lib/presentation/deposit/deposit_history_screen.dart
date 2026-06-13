import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../data/models/deposit_model.dart';
import '../../data/repositories/deposit_repository.dart';

class DepositHistoryScreen extends StatefulWidget {
  const DepositHistoryScreen({Key? key}) : super(key: key);

  @override
  State<DepositHistoryScreen> createState() => _DepositHistoryScreenState();
}

class _DepositHistoryScreenState extends State<DepositHistoryScreen> {
  final DepositRepository _repository = DepositRepository();
  final List<DepositModel> _history = [];
  bool _isLoading = false;
  bool _hasMore = true;
  int _page = 1;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  String _formatCurrency(int value) {
    return NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(value);
  }

  String _formatDate(DateTime dateTime) {
    return DateFormat('dd MMM yyyy, HH:mm', 'id_ID').format(dateTime) + ' WIB';
  }

  Color _statusColor(String status) {
    final lower = status.toLowerCase();
    if (lower.contains('pending')) return Colors.orange;
    if (lower.contains('success') || lower.contains('sukses')) return Colors.green;
    if (lower.contains('expired')) return Colors.grey;
    return Colors.red;
  }

  Future<void> _loadHistory() async {
    if (_isLoading || !_hasMore) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    final result = await _repository.getDepositHistory(page: _page, limit: 10);
    if (result.success && result.data != null) {
      setState(() {
        _history.addAll(result.data!);
        _hasMore = result.data!.length == 10;
        _page += 1;
      });
    } else {
      setState(() {
        _error = result.error;
      });
    }

    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Deposit')),
      body: RefreshIndicator(
        onRefresh: () async {
          setState(() {
            _history.clear();
            _page = 1;
            _hasMore = true;
          });
          await _loadHistory();
        },
        child: _error != null
            ? Center(child: Text(_error!))
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: _history.length + (_hasMore ? 1 : 0),
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  if (index >= _history.length) {
                    _loadHistory();
                    return const Center(child: Padding(
                      padding: EdgeInsets.all(16.0),
                      child: CircularProgressIndicator(),
                    ));
                  }
                  final item = _history[index];
                  return ListTile(
                    tileColor: Colors.grey.shade50,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    title: Text(_formatCurrency(item.amount)),
                    subtitle: Text(_formatDate(item.createdAt)),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: _statusColor(item.status).withOpacity(0.16),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(item.status, style: TextStyle(color: _statusColor(item.status))),
                    ),
                    onTap: null,
                  );
                },
              ),
      ),
    );
  }
}
