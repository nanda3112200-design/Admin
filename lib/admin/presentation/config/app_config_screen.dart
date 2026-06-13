import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../data/repositories/config_repository.dart';

class AppConfigScreen extends StatefulWidget {
  const AppConfigScreen({Key? key}) : super(key: key);

  @override
  State<AppConfigScreen> createState() => _AppConfigScreenState();
}

class _AppConfigScreenState extends State<AppConfigScreen> {
  final ConfigRepository _repository = ConfigRepository();
  Map<String, dynamic> _config = {};
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadConfig();
  }

  Future<void> _loadConfig() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    final result = await _repository.getConfig();
    if (result.success && result.data != null) {
      setState(() => _config = result.data!);
    } else {
      setState(() => _error = result.error);
    }
    setState(() => _isLoading = false);
  }

  Future<void> _saveGroup(Map<String, dynamic> groupPayload) async {
    setState(() => _isLoading = true);
    final result = await _repository.updateConfig(groupPayload);
    setState(() => _isLoading = false);
    if (result.success) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Konfigurasi disimpan')));
      _loadConfig();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result.error ?? 'Gagal menyimpan')));
    }
  }

  Future<void> _resetDefaults() async {
    setState(() => _isLoading = true);
    final result = await _repository.seedDefaults();
    setState(() => _isLoading = false);
    if (result.success) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Konfigurasi direset ke default')));
      _loadConfig();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result.error ?? 'Gagal reset')));
    }
  }

  Widget _buildNumberField(String key, String label) {
    final value = _config[key]?.toString() ?? '';
    final controller = TextEditingController(text: value);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: controller,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
        onChanged: (v) => _config[key] = num.tryParse(v) ?? v,
      ),
    );
  }

  Widget _buildGroup(String title, List<Map<String, String>> fields, VoidCallback onSave) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
                Row(children: [
                  TextButton(onPressed: _loadConfig, child: const Text('Reload')),
                  TextButton(onPressed: _resetDefaults, child: const Text('Reset Default')),
                ])
              ],
            ),
            const SizedBox(height: 8),
            ...fields.map((f) => _buildNumberField(f['key']!, f['label']!)),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: onSave, child: const Text('Simpan Grup')),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Konfigurasi Aplikasi')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: ListView(
                children: [
                  _error != null ? Text(_error!, style: const TextStyle(color: Colors.red)) : const SizedBox.shrink(),
                  _buildGroup('Transaksi', [
                    {'key': 'min_deposit', 'label': 'Min deposit (Rp)'},
                    {'key': 'max_deposit', 'label': 'Max deposit (Rp)'},
                    {'key': 'min_transfer', 'label': 'Min transfer (Rp)'},
                    {'key': 'transfer_fee', 'label': 'Transfer fee (Rp)'},
                    {'key': 'min_withdrawal', 'label': 'Min withdrawal (Rp)'},
                    {'key': 'withdrawal_fee', 'label': 'Withdrawal fee (Rp)'},
                  ], () async {
                    final payload = {
                      'min_deposit': _config['min_deposit'],
                      'max_deposit': _config['max_deposit'],
                      'min_transfer': _config['min_transfer'],
                      'transfer_fee': _config['transfer_fee'],
                      'min_withdrawal': _config['min_withdrawal'],
                      'withdrawal_fee': _config['withdrawal_fee'],
                    };
                    await _saveGroup(payload);
                  }),

                  _buildGroup('Membership', [
                    {'key': 'membership_price_month', 'label': 'Harga membership/bulan (Rp)'},
                    {'key': 'trial_duration_days', 'label': 'Durasi free trial (hari)'},
                  ], () async {
                    final payload = {
                      'membership_price_month': _config['membership_price_month'],
                      'trial_duration_days': _config['trial_duration_days'],
                    };
                    await _saveGroup(payload);
                  }),

                  _buildGroup('Poin', [
                    {'key': 'points_per_1000', 'label': 'Poin per Rp 1.000'},
                    {'key': 'min_redeem_points', 'label': 'Min redeem poin'},
                    {'key': 'value_per_point', 'label': 'Nilai per poin (Rp)'},
                  ], () async {
                    final payload = {
                      'points_per_1000': _config['points_per_1000'],
                      'min_redeem_points': _config['min_redeem_points'],
                      'value_per_point': _config['value_per_point'],
                    };
                    await _saveGroup(payload);
                  }),

                  _buildGroup('Keamanan', [
                    {'key': 'max_otp_attempts', 'label': 'Max OTP attempts'},
                    {'key': 'otp_expires_minutes', 'label': 'OTP expires (menit)'},
                    {'key': 'pin_lockout_minutes', 'label': 'PIN lockout duration (menit)'},
                    {'key': 'jwt_expires_minutes', 'label': 'JWT expires (menit)'},
                  ], () async {
                    final payload = {
                      'max_otp_attempts': _config['max_otp_attempts'],
                      'otp_expires_minutes': _config['otp_expires_minutes'],
                      'pin_lockout_minutes': _config['pin_lockout_minutes'],
                      'jwt_expires_minutes': _config['jwt_expires_minutes'],
                    };
                    await _saveGroup(payload);
                  }),
                ],
              ),
            ),
    );
  }
}
