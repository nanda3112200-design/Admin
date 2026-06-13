import 'package:flutter/material.dart';
import '../../data/models/level_config_model.dart';
import '../../data/repositories/points_admin_repository.dart';

class LevelConfigScreen extends StatefulWidget {
  const LevelConfigScreen({Key? key}) : super(key: key);

  @override
  State<LevelConfigScreen> createState() => _LevelConfigScreenState();
}

class _LevelConfigScreenState extends State<LevelConfigScreen> {
  final PointsAdminRepository _repository = PointsAdminRepository();
  bool _isLoading = false;
  List<LevelConfigModel> _configs = [
    LevelConfigModel(level: 'Bronze', minTransaction: 0, cashbackPercent: 0, maxCashback: 0, multiplier: 1),
    LevelConfigModel(level: 'Silver', minTransaction: 0, cashbackPercent: 0, maxCashback: 0, multiplier: 1),
    LevelConfigModel(level: 'Gold', minTransaction: 0, cashbackPercent: 0, maxCashback: 0, multiplier: 1),
    LevelConfigModel(level: 'Platinum', minTransaction: 0, cashbackPercent: 0, maxCashback: 0, multiplier: 1),
  ];
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadConfigs();
  }

  Future<void> _loadConfigs() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    // TODO: sync endpoint admin untuk member_levels jika tersedia
    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _saveConfig(LevelConfigModel config) async {
    // TODO: panggil endpoint backend untuk menyimpan config level
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Fitur sinkronisasi level belum diimplementasikan')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Konfigurasi Level')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: ListView.builder(
                itemCount: _configs.length,
                itemBuilder: (context, index) {
                  final config = _configs[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 16),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(config.level, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 12),
                          _buildNumberField('Minimum Transaksi', config.minTransaction.toString(), (value) {
                            config.minTransaction = double.tryParse(value) ?? config.minTransaction;
                          }),
                          const SizedBox(height: 12),
                          _buildNumberField('Cashback %', config.cashbackPercent.toString(), (value) {
                            config.cashbackPercent = double.tryParse(value) ?? config.cashbackPercent;
                          }),
                          const SizedBox(height: 12),
                          _buildNumberField('Max Cashback', config.maxCashback.toString(), (value) {
                            config.maxCashback = double.tryParse(value) ?? config.maxCashback;
                          }),
                          const SizedBox(height: 12),
                          _buildNumberField('Multiplier Poin', config.multiplier.toString(), (value) {
                            config.multiplier = double.tryParse(value) ?? config.multiplier;
                          }),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () => _saveConfig(config),
                            child: const Text('Simpan Konfigurasi'),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }

  Widget _buildNumberField(String label, String initialValue, ValueChanged<String> onChanged) {
    return TextFormField(
      initialValue: initialValue,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
      onChanged: onChanged,
    );
  }
}
