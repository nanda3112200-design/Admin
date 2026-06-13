import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../data/models/deposit_model.dart';
import '../../data/models/payment_method_model.dart';
import '../../data/repositories/deposit_repository.dart';
import 'deposit_confirmation_screen.dart';

class DepositScreen extends StatefulWidget {
  const DepositScreen({Key? key}) : super(key: key);

  @override
  State<DepositScreen> createState() => _DepositScreenState();
}

class _DepositScreenState extends State<DepositScreen> {
  final _amountController = TextEditingController();
  final _quickAmounts = [50000, 100000, 200000, 500000];
  List<PaymentMethodModel> _paymentMethods = [];
  PaymentMethodModel? _selectedMethod;
  bool _isLoading = false;
  String? _error;
  String? _snapUrl;

  @override
  void initState() {
    super.initState();
    _loadPaymentMethods();
  }

  String _formatCurrency(int value) {
    return NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(value);
  }

  int? get _amount {
    return int.tryParse(_amountController.text.replaceAll(RegExp(r'[^0-9]'), ''));
  }

  Future<void> _loadPaymentMethods() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final result = await DepositRepository().getPaymentMethods();
    if (result.success && result.data != null) {
      setState(() {
        _paymentMethods = result.data!;
        if (_paymentMethods.isNotEmpty) {
          _selectedMethod = _paymentMethods.first;
        }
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

  Future<void> _createDeposit() async {
    final amount = _amount;
    if (amount == null || amount <= 0) {
      _showMessage('Masukkan nominal yang valid');
      return;
    }
    if (_selectedMethod == null) {
      _showMessage('Pilih metode pembayaran');
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    final result = await DepositRepository().createDeposit(amount, _selectedMethod!.id);
    if (result.success && result.data != null) {
      final deposit = result.data!;
      if (deposit.snapUrl != null && deposit.snapUrl!.isNotEmpty) {
        setState(() {
          _snapUrl = deposit.snapUrl;
        });
      } else {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DepositConfirmationScreen(
              message: 'Deposit berhasil dibuat. Periksa riwayat untuk detail.',
              successful: true,
            ),
          ),
        );
      }
    } else {
      _showMessage(result.error ?? 'Gagal membuat deposit');
    }

    setState(() {
      _isLoading = false;
    });
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    if (_snapUrl != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Bayar Deposit')),
        body: WebView(
          initialUrl: _snapUrl,
          javascriptMode: JavascriptMode.unrestricted,
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Deposit')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Nominal Deposit',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: _quickAmounts.map((value) {
                return ActionChip(
                  label: Text(_formatCurrency(value)),
                  onPressed: () {
                    _amountController.text = value.toString();
                    setState(() {});
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<PaymentMethodModel>(
              value: _selectedMethod,
              decoration: const InputDecoration(
                labelText: 'Metode Pembayaran',
                border: OutlineInputBorder(),
              ),
              items: _paymentMethods.map((method) {
                return DropdownMenuItem(
                  value: method,
                  child: Text('${method.name} (+${_formatCurrency(method.fee.toInt())})'),
                );
              }).toList(),
              onChanged: (value) => setState(() => _selectedMethod = value),
            ),
            const SizedBox(height: 16),
            Card(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Nominal: ${_amount != null ? _formatCurrency(_amount!) : '-'}'),
                    const SizedBox(height: 8),
                    Text('Fee: ${_selectedMethod != null ? _formatCurrency(_selectedMethod!.fee.toInt()) : '-'}'),
                    const SizedBox(height: 8),
                    Text(
                      'Total: ${_amount != null && _selectedMethod != null ? _formatCurrency(_amount! + _selectedMethod!.fee.toInt()) : '-'}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _isLoading
                        ? null
                        : () => Navigator.pushNamed(context, '/deposit-history'),
                    child: const Text('Riwayat Deposit'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _createDeposit,
                    child: _isLoading ? const CircularProgressIndicator() : const Text('Bayar'),
                  ),
                ),
              ],
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: const TextStyle(color: Colors.red)),
            ]
          ],
        ),
      ),
    );
  }
}
