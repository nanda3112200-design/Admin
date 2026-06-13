import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../providers/wallet_provider.dart';
import '../../data/models/transaction_model.dart';

class TransactionHistoryScreen extends StatefulWidget {
  const TransactionHistoryScreen({Key? key}) : super(key: key);

  @override
  State<TransactionHistoryScreen> createState() => _TransactionHistoryScreenState();
}

class _TransactionHistoryScreenState extends State<TransactionHistoryScreen> {
  final _statusOptions = ['Semua', 'Pending', 'Sukses', 'Gagal'];
  final _typeOptions = ['Semua', 'Deposit', 'Transfer', 'PPOB', 'Withdrawal'];
  String _selectedStatus = 'Semua';
  String _selectedType = 'Semua';

  @override
  void initState() {
    super.initState();
    Provider.of<TransactionHistoryNotifier>(context, listen: false).loadInitialHistory();
  }

  String _formatCurrency(double value) {
    return NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(value);
  }

  String _formatDate(DateTime dateTime) {
    return DateFormat('dd MMM yyyy, HH:mm', 'id_ID').format(dateTime) + ' WIB';
  }

  void _applyFilters() {
    final type = _selectedType == 'Semua' ? null : _selectedType;
    final status = _selectedStatus == 'Semua' ? null : _selectedStatus.toLowerCase();
    Provider.of<TransactionHistoryNotifier>(context, listen: false).applyFilters(type: type, status: status);
  }

  Widget _buildFilterChips() {
    return Wrap(
      spacing: 8,
      children: _typeOptions.map((option) {
        final selected = option == _selectedType;
        return ChoiceChip(
          label: Text(option),
          selected: selected,
          onSelected: (value) {
            setState(() {
              _selectedType = option;
            });
            _applyFilters();
          },
        );
      }).toList(),
    );
  }

  Widget _buildStatusChips() {
    return Wrap(
      spacing: 8,
      children: _statusOptions.map((option) {
        final selected = option == _selectedStatus;
        return ChoiceChip(
          label: Text(option),
          selected: selected,
          onSelected: (value) {
            setState(() {
              _selectedStatus = option;
            });
            _applyFilters();
          },
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Transaksi'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {},
          ),
        ],
      ),
      body: Consumer<TransactionHistoryNotifier>(
        builder: (context, history, child) {
          final state = history.state;
          return Column(
            children: [
              const SizedBox(height: 12),
              Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: _buildFilterChips()),
              const SizedBox(height: 8),
              Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: _buildStatusChips()),
              const SizedBox(height: 12),
              Expanded(
                child: NotificationListener<ScrollNotification>(
                  onNotification: (notification) {
                    if (notification is ScrollEndNotification && notification.metrics.pixels >= notification.metrics.maxScrollExtent - 100) {
                      history.loadMoreHistory();
                    }
                    return false;
                  },
                  child: ListView.separated(
                    itemCount: state.transactions.length + (state.hasMore ? 1 : 0),
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      if (index >= state.transactions.length) {
                        return const Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Center(child: CircularProgressIndicator()),
                        );
                      }
                      final transaction = state.transactions[index];
                      return _buildTransactionTile(transaction);
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTransactionTile(TransactionModel transaction) {
    final isSuccess = transaction.status.toLowerCase() == 'sukses' || transaction.status.toLowerCase() == 'success';
    final isPending = transaction.status.toLowerCase() == 'pending';
    final color = isSuccess ? Colors.green : isPending ? Colors.orange : Colors.red;

    return ListTile(
      leading: CircleAvatar(backgroundColor: color.withOpacity(0.16), child: Icon(Icons.swap_horiz, color: color)),
      title: Text(transaction.type),
      subtitle: Text('${_formatDate(transaction.createdAt)} • Ref: ${transaction.refNumber}'),
      trailing: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            _formatCurrency(transaction.amount),
            style: TextStyle(color: isSuccess ? Colors.green : Colors.red),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(transaction.status, style: TextStyle(color: color, fontSize: 12)),
          ),
        ],
      ),
      onTap: () => Navigator.pushNamed(context, '/transaction-detail', arguments: transaction),
    );
  }
}
