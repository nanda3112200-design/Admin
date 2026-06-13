import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../data/models/voucher_model.dart';
import '../../data/repositories/voucher_admin_repository.dart';
import 'voucher_form_screen.dart';

class VoucherListScreen extends StatefulWidget {
  const VoucherListScreen({Key? key}) : super(key: key);

  @override
  State<VoucherListScreen> createState() => _VoucherListScreenState();
}

class _VoucherListScreenState extends State<VoucherListScreen> {
  final VoucherAdminRepository _repository = VoucherAdminRepository();
  List<VoucherModel> _vouchers = [];
  bool _isLoading = false;
  String _filter = 'all';
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadVouchers();
  }

  Future<void> _loadVouchers() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final status = _filter == 'all' ? null : _filter;
    final result = await _repository.getVouchers(status: status);
    if (result.success && result.data != null) {
      setState(() {
        _vouchers = result.data!;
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

  String _formatCurrency(double value) {
    return NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(value);
  }

  void _openForm({VoucherModel? voucher}) async {
    final updated = await Navigator.push<VoucherModel?>(
      context,
      MaterialPageRoute(
        builder: (_) => VoucherFormScreen(voucher: voucher),
      ),
    );
    if (updated != null) {
      _loadVouchers();
    }
  }

  void _confirmDelete(VoucherModel voucher) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Voucher'),
        content: const Text('Apakah Anda yakin ingin menghapus voucher ini?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Hapus')),
        ],
      ),
    );
    if (confirmed == true) {
      final result = await _repository.deleteVoucher(voucher.id);
      if (result.success) {
        _loadVouchers();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result.error ?? 'Gagal menghapus voucher')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manajemen Voucher'),
        actions: [
          IconButton(onPressed: _loadVouchers, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: () => _openForm(),
                  icon: const Icon(Icons.add),
                  label: const Text('Buat Voucher Baru'),
                ),
                const SizedBox(width: 12),
                Expanded(child: _buildFilterChips()),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(child: _buildContent()),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    final options = [
      {'value': 'all', 'label': 'Semua'},
      {'value': 'active', 'label': 'Aktif'},
      {'value': 'expired', 'label': 'Expired'},
      {'value': 'used_up', 'label': 'Habis'},
    ];
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: options.map((option) {
        final selected = _filter == option['value'];
        return ChoiceChip(
          label: Text(option['label']!),
          selected: selected,
          onSelected: (_) {
            setState(() {
              _filter = option['value']!;
            });
            _loadVouchers();
          },
        );
      }).toList(),
    );
  }

  Widget _buildContent() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(child: Text(_error!));
    }
    if (_vouchers.isEmpty) {
      return const Center(child: Text('Tidak ada voucher')); 
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columns: const [
          DataColumn(label: Text('Kode')),
          DataColumn(label: Text('Nama')),
          DataColumn(label: Text('Tipe')),
          DataColumn(label: Text('Nilai')),
          DataColumn(label: Text('Min Transaksi')),
          DataColumn(label: Text('Max Penggunaan')),
          DataColumn(label: Text('Terpakai')),
          DataColumn(label: Text('Expired')),
          DataColumn(label: Text('Status')),
          DataColumn(label: Text('Aksi')),
        ],
        rows: _vouchers.map((voucher) {
          return DataRow(cells: [
            DataCell(Text(voucher.code)),
            DataCell(Text(voucher.name)),
            DataCell(Text(voucher.discountType)),
            DataCell(Text(voucher.discountType == 'percent'
                ? '${voucher.discountValue.toInt()}%'
                : _formatCurrency(voucher.discountValue))),
            DataCell(Text(_formatCurrency(voucher.minTransaction))),
            DataCell(Text(voucher.maxUsage.toString())),
            DataCell(Text(voucher.usedCount.toString())),
            DataCell(Text(DateFormat('dd MMM yyyy').format(voucher.expiryDate))),
            DataCell(Text(voucher.status)),
            DataCell(Row(
              children: [
                IconButton(
                  onPressed: () => _openForm(voucher: voucher),
                  icon: const Icon(Icons.edit, size: 18),
                ),
                IconButton(
                  onPressed: () => _confirmDelete(voucher),
                  icon: const Icon(Icons.delete, size: 18),
                ),
              ],
            )),
          ]);
        }).toList(),
      ),
    );
  }
}
