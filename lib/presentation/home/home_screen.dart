import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/services/supabase_service.dart';
import '../../data/models/transaction_model.dart';
import '../../data/models/user_model.dart';
import '../../data/models/wallet_model.dart';
import '../../providers/auth_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<HomeData> _homeDataFuture;

  @override
  void initState() {
    super.initState();
    _homeDataFuture = _loadHomeData();
  }

  Future<HomeData> _loadHomeData() async {
    final user = Provider.of<AuthProvider>(context, listen: false).currentUser;
    if (user == null) {
      throw Exception('User belum terautentikasi');
    }

    final wallet = await SupabaseAuthService().getWallet(user.id);
    final transactions = await SupabaseAuthService().getRecentTransactions(user.id, limit: 5);

    return HomeData(user: user, wallet: wallet, transactions: transactions);
  }

  String _formatCurrency(double value) {
    return NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(value);
  }

  String _formatDate(DateTime dateTime) {
    return DateFormat('dd MMM yyyy, HH:mm', 'id_ID').format(dateTime) + ' WIB';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        actions: [
          IconButton(
            icon: const Icon(Icons.password),
            onPressed: () => Navigator.pushNamed(context, '/pin-setup'),
          ),
        ],
      ),
      body: FutureBuilder<HomeData>(
        future: _homeDataFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Terjadi kesalahan: ${snapshot.error}'));
          }

          final data = snapshot.data!;
          final wallet = data.wallet;
          final transactions = data.transactions;

          return RefreshIndicator(
            onRefresh: () async {
              setState(() {
                _homeDataFuture = _loadHomeData();
              });
              await _homeDataFuture;
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildHeader(data.user),
                const SizedBox(height: 16),
                _buildBalanceCard(wallet),
                const SizedBox(height: 16),
                _buildPointsCard(data.user),
                const SizedBox(height: 16),
                _buildQuickActions(),
                const SizedBox(height: 16),
                _buildTransactionSection(transactions),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(user) {
    return Row(
      children: [
        CircleAvatar(
          radius: 28,
          backgroundImage: user.avatarUrl.isNotEmpty ? NetworkImage(user.avatarUrl) : null,
          child: user.avatarUrl.isEmpty ? const Icon(Icons.person, size: 32) : null,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Halo, ${user.fullName}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(user.phoneNumber, style: const TextStyle(color: Colors.black54)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBalanceCard(WalletModel wallet) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Saldo Tersedia', style: TextStyle(color: Colors.black54)),
            const SizedBox(height: 8),
            Text(
              _formatCurrency(wallet.availableBalance),
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text('Saldo Terkunci: ${_formatCurrency(wallet.lockedBalance)}'),
          ],
        ),
      ),
    );
  }

  Widget _buildPointsCard(user) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Poin Kamu', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('${user.totalPoints} Poin', style: const TextStyle(fontSize: 20)),
                const SizedBox(height: 4),
                Text('Level ${user.level}'),
              ],
            ),
            const Spacer(),
            const Icon(Icons.workspace_premium, color: Colors.green, size: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    final actions = [
      {'label': 'PPOB', 'icon': Icons.power},
      {'label': 'Tarik Dana', 'icon': Icons.savings},
      {'label': 'Transfer', 'icon': Icons.send},
      {'label': 'Profile', 'icon': Icons.person},
    ];

    return GridView.builder(
      padding: EdgeInsets.zero,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: actions.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1,
      ),
      itemBuilder: (context, index) {
        final item = actions[index];
        return GestureDetector(
          onTap: () {
            switch (item['label']) {
              case 'PPOB':
                Navigator.pushNamed(context, '/ppob');
                break;
              case 'Tarik Dana':
                Navigator.pushNamed(context, '/withdrawal');
                break;
              case 'Transfer':
                Navigator.pushNamed(context, '/transfer');
                break;
              case 'Profile':
                Navigator.pushNamed(context, '/profile');
                break;
            }
          },
          child: Container(
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(item['icon'] as IconData, color: Colors.blue),
                const SizedBox(height: 8),
                Text(
                  item['label'] as String,
                  style: const TextStyle(fontSize: 12),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTransactionSection(List<TransactionModel> transactions) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Riwayat Terbaru', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            if (transactions.isEmpty)
              const Center(child: Text('Belum ada transaksi'))
            else
              Column(
                children: transactions.map(_buildTransactionTile).toList(),
              ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => Navigator.pushNamed(context, '/wallet'),
              child: const Text('Lihat Semua'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTransactionTile(TransactionModel transaction) {
    final color = transaction.status.toLowerCase() == 'success'
        ? Colors.green
        : transaction.status.toLowerCase() == 'pending'
            ? Colors.orange
            : Colors.red;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: color.withOpacity(0.16),
        child: Icon(Icons.swap_horiz, color: color),
      ),
      title: Text(transaction.type),
      subtitle: Text(_formatDate(transaction.createdAt)),
      trailing: Text(
        _formatCurrency(transaction.amount),
        style: TextStyle(color: transaction.amount < 0 ? Colors.red : Colors.green),
      ),
      onTap: () => Navigator.pushNamed(context, '/transaction-detail', arguments: transaction),
    );
  }
}

class HomeData {
  final dynamic user;
  final WalletModel wallet;
  final List<TransactionModel> transactions;

  HomeData({
    required this.user,
    required this.wallet,
    required this.transactions,
  });
}
