import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../data/models/voucher_model.dart';
import '../../data/repositories/voucher_admin_repository.dart';

class VoucherFormScreen extends StatefulWidget {
  final VoucherModel? voucher;

  const VoucherFormScreen({Key? key, this.voucher}) : super(key: key);

  @override
  State<VoucherFormScreen> createState() => _VoucherFormScreenState();
}

class _VoucherFormScreenState extends State<VoucherFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final VoucherAdminRepository _repository = VoucherAdminRepository();

  late final TextEditingController _codeController;
  late final TextEditingController _nameController;
  late final TextEditingController _discountValueController;
  late final TextEditingController _minTransactionController;
  late final TextEditingController _maxDiscountController;
  late final TextEditingController _maxUsageController;
  late final TextEditingController _maxUsagePerUserController;
  late DateTime _startDate;
  late DateTime _expiryDate;
  String _discountType = 'flat';
  String _category = 'Semua';
  bool _isActive = true;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _codeController = TextEditingController(text: widget.voucher?.code ?? '');
    _nameController = TextEditingController(text: widget.voucher?.name ?? '');
    _discountType = widget.voucher?.discountType ?? 'flat';
    _discountValueController = TextEditingController(text: widget.voucher?.discountValue.toString() ?? '0');
    _minTransactionController = TextEditingController(text: widget.voucher?.minTransaction.toString() ?? '0');
    _maxDiscountController = TextEditingController(text: widget.voucher?.maxDiscount.toString() ?? '0');
    _maxUsageController = TextEditingController(text: widget.voucher?.maxUsage.toString() ?? '1');
    _maxUsagePerUserController = TextEditingController(text: widget.voucher?.maxUsagePerUser.toString() ?? '1');
    _startDate = widget.voucher?.startDate ?? DateTime.now();
    _expiryDate = widget.voucher?.expiryDate ?? DateTime.now().add(const Duration(days: 30));
    _category = widget.voucher?.category ?? 'Semua';
    _isActive = widget.voucher?.isActive ?? true;
  }

  @override
  void dispose() {
    _codeController.dispose();
    _nameController.dispose();
    _discountValueController.dispose();
    _minTransactionController.dispose();
    _maxDiscountController.dispose();
    _maxUsageController.dispose();
    _maxUsagePerUserController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isStart}) async {
    final current = isStart ? _startDate : _expiryDate;
    final selected = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 3)),
    );
    if (selected != null) {
      setState(() {
        if (isStart) {
          _startDate = selected;
          if (_expiryDate.isBefore(_startDate)) {
            _expiryDate = _startDate.add(const Duration(days: 1));
          }
        } else {
          _expiryDate = selected;
        }
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final voucher = VoucherModel(
      id: widget.voucher?.id ?? '',
      code: _codeController.text.trim(),
      name: _nameController.text.trim(),
      discountType: _discountType,
      discountValue: double.tryParse(_discountValueController.text) ?? 0.0,
      minTransaction: double.tryParse(_minTransactionController.text) ?? 0.0,
      maxDiscount: double.tryParse(_maxDiscountController.text) ?? 0.0,
      maxUsage: int.tryParse(_maxUsageController.text) ?? 1,
      maxUsagePerUser: int.tryParse(_maxUsagePerUserController.text) ?? 1,
      usedCount: widget.voucher?.usedCount ?? 0,
      startDate: _startDate,
      expiryDate: _expiryDate,
      category: _category,
      isActive: _isActive,
    );

    final result = widget.voucher == null
        ? await _repository.createVoucher(voucher)
        : await _repository.updateVoucher(widget.voucher!.id, voucher);

    setState(() => _isLoading = false);

    if (result.success && result.data != null) {
      Navigator.pop(context, result.data);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result.error ?? 'Gagal menyimpan voucher')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.voucher == null ? 'Buat Voucher' : 'Edit Voucher'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _codeController,
                decoration: const InputDecoration(labelText: 'Kode Voucher'),
                validator: (value) => value == null || value.isEmpty ? 'Kode voucher wajib diisi' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Nama Voucher'),
                validator: (value) => value == null || value.isEmpty ? 'Nama voucher wajib diisi' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _discountType,
                decoration: const InputDecoration(labelText: 'Tipe Diskon'),
                items: const [
                  DropdownMenuItem(value: 'flat', child: Text('Flat')),
                  DropdownMenuItem(value: 'percent', child: Text('Persentase')),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _discountType = value);
                  }
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _discountValueController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: 'Nilai Diskon ${_discountType == 'percent' ? '(%)' : ''}'),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Nilai diskon wajib diisi';
                  final parsed = double.tryParse(value);
                  if (parsed == null || parsed <= 0) return 'Masukkan angka valid';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _minTransactionController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Minimum Transaksi'),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Minimum transaksi wajib diisi';
                  final parsed = double.tryParse(value);
                  if (parsed == null || parsed < 0) return 'Masukkan angka valid';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              if (_discountType == 'percent')
                TextFormField(
                  controller: _maxDiscountController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Maksimum Diskon'),
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'Maksimum diskon wajib diisi';
                    final parsed = double.tryParse(value);
                    if (parsed == null || parsed < 0) return 'Masukkan angka valid';
                    return null;
                  },
                ),
              if (_discountType == 'percent') const SizedBox(height: 16),
              TextFormField(
                controller: _maxUsageController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Maksimum Penggunaan Total'),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Maksimum penggunaan wajib diisi';
                  final parsed = int.tryParse(value);
                  if (parsed == null || parsed < 1) return 'Masukkan angka valid';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _maxUsagePerUserController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Maksimum Penggunaan per User'),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Maksimum per user wajib diisi';
                  final parsed = int.tryParse(value);
                  if (parsed == null || parsed < 1) return 'Masukkan angka valid';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _category,
                decoration: const InputDecoration(labelText: 'Kategori Berlaku'),
                items: const [
                  DropdownMenuItem(value: 'Semua', child: Text('Semua')),
                  DropdownMenuItem(value: 'PPOB', child: Text('PPOB')),
                  DropdownMenuItem(value: 'Deposit', child: Text('Deposit')),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _category = value);
                  }
                },
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _pickDate(isStart: true),
                      child: Text('Mulai: ${DateFormat('dd MMM yyyy').format(_startDate)}'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _pickDate(isStart: false),
                      child: Text('Expired: ${DateFormat('dd MMM yyyy').format(_expiryDate)}'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SwitchListTile(
                value: _isActive,
                onChanged: (value) => setState(() => _isActive = value),
                title: const Text('Status Aktif'),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isLoading ? null : _submit,
                child: _isLoading ? const CircularProgressIndicator() : const Text('Simpan Voucher'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
