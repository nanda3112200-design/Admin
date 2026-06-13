import 'package:flutter/material.dart';

import '../../data/models/user_points_model.dart';
import '../../data/repositories/points_admin_repository.dart';

class PointsBonusScreen extends StatefulWidget {
  final UserPointsModel user;

  const PointsBonusScreen({Key? key, required this.user}) : super(key: key);

  @override
  State<PointsBonusScreen> createState() => _PointsBonusScreenState();
}

class _PointsBonusScreenState extends State<PointsBonusScreen> {
  final _pointsController = TextEditingController();
  final _noteController = TextEditingController();
  final PointsAdminRepository _repository = PointsAdminRepository();
  bool _isLoading = false;

  @override
  void dispose() {
    _pointsController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final points = int.tryParse(_pointsController.text.trim()) ?? 0;
    if (points <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Masukkan jumlah poin valid')));
      return;
    }
    setState(() => _isLoading = true);
    final result = await _repository.bonusPoints(widget.user.userId, points, _noteController.text.trim());
    setState(() => _isLoading = false);
    if (result.success) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result.error ?? 'Gagal memberikan bonus poin')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bonus Poin Manual')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('User: ${widget.user.name}', style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            TextField(
              controller: _pointsController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Jumlah Poin', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _noteController,
              decoration: const InputDecoration(labelText: 'Catatan', border: OutlineInputBorder()),
              maxLines: 3,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _isLoading ? null : _submit,
              child: _isLoading ? const CircularProgressIndicator() : const Text('Berikan Bonus'),
            ),
          ],
        ),
      ),
    );
  }
}
