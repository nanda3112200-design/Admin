import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../data/models/points_summary_model.dart';
import '../../data/models/user_points_model.dart';
import '../../data/repositories/points_admin_repository.dart';
import 'points_bonus_screen.dart';

class PointsAdminScreen extends StatefulWidget {
  const PointsAdminScreen({Key? key}) : super(key: key);

  @override
  State<PointsAdminScreen> createState() => _PointsAdminScreenState();
}

class _PointsAdminScreenState extends State<PointsAdminScreen> {
  final PointsAdminRepository _repository = PointsAdminRepository();
  PointsSummaryModel? _summary;
  List<UserPointsModel> _users = [];
  bool _isLoading = false;
  String? _error;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData({String? search}) async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final summaryResult = await _repository.getSummary();
    final pointsResult = await _repository.getPoints(search: search);

    if (summaryResult.success && summaryResult.data != null && pointsResult.success && pointsResult.data != null) {
      setState(() {
        _summary = summaryResult.data;
        _users = pointsResult.data!;
      });
    } else {
      setState(() {
        _error = summaryResult.error ?? pointsResult.error;
      });
    }

    setState(() {
      _isLoading = false;
    });
  }

  String _formatNumber(int value) => NumberFormat.decimalPattern('id_ID').format(value);

  void _search() {
    _loadData(search: _searchController.text.trim());
  }

  void _openBonus(UserPointsModel user) async {
    final updated = await Navigator.push<bool?>(
      context,
      MaterialPageRoute(builder: (_) => PointsBonusScreen(user: user)),
    );
    if (updated == true) {
      _loadData(search: _searchController.text.trim());
    }
  }

  @override
  Widget dispose() {
    _searchController.dispose();
    return super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manajemen Poin')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            if (_summary != null) _buildSummaryCard(),
            const SizedBox(height: 16),
            _buildSearchBar(),
            const SizedBox(height: 16),
            Expanded(child: _buildUserTable()),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildSummaryItem('Total Poin', _formatNumber(_summary?.totalPoints ?? 0)),
            _buildSummaryItem('Poin Expired', _formatNumber(_summary?.expiredPoints ?? 0)),
            _buildSummaryItem('Total Redeem', _formatNumber(_summary?.redeemedPoints ?? 0)),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text(value, style: const TextStyle(fontSize: 16)),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _searchController,
            decoration: const InputDecoration(
              labelText: 'Cari user',
              border: OutlineInputBorder(),
            ),
            onSubmitted: (_) => _search(),
          ),
        ),
        const SizedBox(width: 12),
        ElevatedButton(onPressed: _search, child: const Text('Cari')),
      ],
    );
  }

  Widget _buildUserTable() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(child: Text(_error!));
    }
    if (_users.isEmpty) {
      return const Center(child: Text('Tidak ada user ditemukan'));
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columns: const [
          DataColumn(label: Text('Nama')),
          DataColumn(label: Text('Level')),
          DataColumn(label: Text('Total Poin')),
          DataColumn(label: Text('Poin Aktif')),
          DataColumn(label: Text('Poin Expired')),
          DataColumn(label: Text('Last Earn')),
          DataColumn(label: Text('Aksi')),
        ],
        rows: _users.map((user) {
          return DataRow(cells: [
            DataCell(Text(user.name)),
            DataCell(Text(user.level)),
            DataCell(Text(_formatNumber(user.totalPoints))),
            DataCell(Text(_formatNumber(user.activePoints))),
            DataCell(Text(_formatNumber(user.expiredPoints))),
            DataCell(Text(user.lastEarnedAt != null ? DateFormat('dd MMM yyyy').format(user.lastEarnedAt!) : '-')),
            DataCell(Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.history, size: 18),
                  onPressed: () {
                    // TODO: Open user poin detail history screen
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline, size: 18),
                  onPressed: () => _openBonus(user),
                ),
              ],
            )),
          ]);
        }).toList(),
      ),
    );
  }
}
