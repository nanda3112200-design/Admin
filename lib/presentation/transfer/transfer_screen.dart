import 'package:flutter/material.dart';

import '../../data/repositories/transfer_repository.dart';
import '../../widgets/pin_input_widget.dart';

class TransferScreen extends StatefulWidget {
  const TransferScreen({Key? key}) : super(key: key);

  @override
  State<TransferScreen> createState() => _TransferScreenState();
}

class _TransferScreenState extends State<TransferScreen> {
  final _phoneController = TextEditingController();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  int _step = 1;
  String _recipientName = 'Penerima';
  String _error = '';
  bool _isLoading = false;
  String _pin = '';
  bool _success = false;
  String _resultMessage = '';

  int get _amount {
    return int.tryParse(_amountController.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
  }

  void _nextStep() {
    if (_step == 1) {
      if (_phoneController.text.isEmpty) {
        setState(() => _error = 'Masukkan nomor HP tujuan');
        return;
      }
      if (_amount < 1000) {
        setState(() => _error = 'Nominal minimal Rp 1.000');
        return;
      }
      setState(() {
        _error = '';
        _step = 2;
      });
      return;
    }

    if (_step == 2) {
      setState(() => _step = 3);
      return;
    }
  }

  void _submitPin(String pin) async {
    setState(() {
      _pin = pin;
      _isLoading = true;
      _error = '';
    });

    final repository = TransferRepository();
    final result = await repository.transferUser(
      _phoneController.text.trim(),
      _amount,
      _noteController.text.trim(),
      pin,
    );

    if (result.success) {
      setState(() {
        _step = 4;
        _success = true;
        _resultMessage = 'Transfer berhasil ke ${_phoneController.text.trim()}';
        _isLoading = false;
      });
    } else {
      setState(() {
        _step = 4;
        _success = false;
        _resultMessage = result.error ?? 'Transfer gagal';
        _isLoading = false;
      });
    }
  }

  Widget _buildStep1() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFormField(
          controller: _phoneController,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(labelText: 'Nomor HP Tujuan', border: OutlineInputBorder()),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _amountController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Nominal', border: OutlineInputBorder()),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _noteController,
          decoration: const InputDecoration(labelText: 'Catatan (opsional)', border: OutlineInputBorder()),
        ),
        const SizedBox(height: 16),
        const Text('Limit harian untuk user free: Rp 5.000.000'),
        const SizedBox(height: 24),
        ElevatedButton(onPressed: _nextStep, child: const Text('Lanjut')),
      ],
    );
  }

  Widget _buildStep2() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Nama penerima: $_recipientName'),
        const SizedBox(height: 8),
        Text('Nominal: Rp $_amount'),
        const SizedBox(height: 8),
        Text('Catatan: ${_noteController.text.isEmpty ? '-' : _noteController.text}'),
        const SizedBox(height: 24),
        ElevatedButton(onPressed: _nextStep, child: const Text('Konfirmasi')),
      ],
    );
  }

  Widget _buildStep3() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Masukkan PIN 6 digit'),
        const SizedBox(height: 24),
        PinInputWidget(
          onCompleted: _submitPin,
          errorMessage: _error,
        ),
        if (_isLoading) const Center(child: CircularProgressIndicator()),
      ],
    );
  }

  Widget _buildStep4() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(_success ? Icons.check_circle : Icons.error, size: 72, color: _success ? Colors.green : Colors.red),
          const SizedBox(height: 16),
          Text(_resultMessage, textAlign: TextAlign.center),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              if (_success) {
                Navigator.pop(context);
              } else {
                setState(() {
                  _step = 1;
                  _error = '';
                  _pin = '';
                });
              }
            },
            child: Text(_success ? 'Selesai' : 'Coba Lagi'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget body;
    switch (_step) {
      case 1:
        body = _buildStep1();
        break;
      case 2:
        body = _buildStep2();
        break;
      case 3:
        body = _buildStep3();
        break;
      default:
        body = _buildStep4();
        break;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Transfer')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: body,
      ),
    );
  }
}
