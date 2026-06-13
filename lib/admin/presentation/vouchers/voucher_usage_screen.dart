import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../data/models/voucher_usage_model.dart';
import '../../data/repositories/voucher_admin_repository.dart';

class VoucherUsageScreen extends StatefulWidget {
  final String voucherId;
  final String voucherCode;

  const VoucherUsageScreen({Key? key, required this.voucherId, required this.voucherCode}) : super(key: key);

  @override
  State<VoucherUsageScreen> createState() => _VoucherUsageScreenState();
}

class _VoucherUsageScreenState extends State<VoucherUsageScreen> {
  final VoucherAdminRepository _repository = VoucherAdminRepository();
  List<VoucherUsageModel> _usages = [];
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadUsages();
  }

  Future<void> _loadUsages() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final result = await _repository.getVoucherUsages(widget.voucherId);
    if (result.success && result.data != null) {
      setState(() {
        _usages = result.data!;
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
      appBar: AppBar(title: Text('Penggunaan Voucher ${widget.voucherCode}')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? Center(child: Text(_error!))
                : _usages.isEmpty
                    ? const Center(child: Text('Belum ada penggunaan voucher'))
                    : ListView.separated(
                        itemCount: _usages.length,
                        separatorBuilder: (_, __) => const Divider(),
                        itemBuilder: (context, index) {
                          final usage = _usages[index];
                          return ListTile(
                            title: Text(usage.userName),
                            subtitle: Text('Order: ${usage.orderId}\n${DateFormat('dd MMM yyyy HH:mm').format(usage.usedAt)}'),
                            trailing: Text(NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(usage.savedAmount)),
                          );
                        },
                      ),
      ),
    );
  }
}
