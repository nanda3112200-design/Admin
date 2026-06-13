import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/wallet_provider.dart';
import '../../data/models/user_model.dart';
import '../../data/models/wallet_model.dart';
import '../../data/models/transaction_model.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;
  final _quickActions = [
    {'label': 'Pulsa', 'icon': Icons.credit_card},
    {'label': 'Data', 'icon': Icons.network_wifi},
    {'label': 'PLN', 'icon': Icons.flash_on},
    {'label': 'TV Kabel', 'icon': Icons.tv},
    {'label': 'Transfer', 'icon': Icons.account_balance},
    {'label': 'Deposit', 'icon': Icons.savings},
    {'label': 'Voucher', 'icon': Icons.confirmation_num},
    {'label': 'Riwayat', 'icon': Icons.history},
  ];

  @override
  void initState() {
    super.initState();
    final walletNotifier = Provider.of<WalletNotifier>(context, listen: false);
    walletNotifier.refreshBalance();
  }

  String _formatCurrency(double value) {
    return NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(value);
  }

  String _formatDate(DateTime dateTime) {
    return DateFormat('dd MMM yyyy, HH:mm', 'id_ID').format(dateTime) + ' WIB';
  }

  Widget _buildHomeTab(UserModel user, WalletState walletState) {
    final wallet = walletState.wallet;
    return RefreshIndicator(
      onRefresh: () async {
        await Provider.of<WalletNotifier>(context, listen: false).refreshBalance();
        await Provider.of<TransactionHistoryNotifier>(context, listen: false).loadInitialHistory();
      },
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildHeader(user),
          const SizedBox(height: 16),
          _buildBalanceCard(wallet),
          const SizedBox(height: 16),
          _buildPremiumCard(user),
          const SizedBox(height: 16),
          _buildPointsCard(user),
          const SizedBox(height: 16),
          _buildQuickActionGrid(),
          const SizedBox(height: 16),
          _buildRecentTransactions(),
        ],
      ),
    );
  }

  Widget _buildHeader(UserModel user) {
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
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text('Level ${user.level}', style: const TextStyle(fontSize: 12, color: Colors.blue)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBalanceCard(WalletModel? wallet) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: wallet == null
            ? const Center(child: CircularProgressIndicator())
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Saldo Tersedia', style: TextStyle(color: Colors.black54)),
                  const SizedBox(height: 8),
                  Text(
                    _formatCurrency(wallet.availableBalance),
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text('Saldo Terkunci: ${_formatCurrency(wallet.lockedBalance)}'),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => Navigator.pushNamed(context, '/deposit'),
                          child: const Text('Deposit'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pushNamed(context, '/withdrawal'),
                          child: const Text('Tarik Dana'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildPremiumCard(UserModel user) {
    if (user.isPremium) {
      final premiumDate = user.premiumUntil != null ? _formatDate(user.premiumUntil!) : 'N/A';
      return Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Premium Aktif', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text('Berakhir: $premiumDate'),
                ],
              ),
              const Icon(Icons.star, color: Colors.amber),
            ],
          ),
        ),
      );
    }

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            const Expanded(
              child: Text('Upgrade ke akun premium untuk fitur eksklusif dan limit lebih tinggi.'),
            ),
            ElevatedButton(
              onPressed: () {},
              child: const Text('Upgrade'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPointsCard(UserModel user) {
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
                Text('${user.totalPoints} Poin'),
                const SizedBox(height: 4),
                Text('Level ${user.level}'),
              ],
            ),
            const Spacer(),
            const Icon(Icons.workspace_premium, color: Colors.green),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionGrid() {
    return GridView.builder(
      padding: EdgeInsets.zero,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _quickActions.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1,
      ),
      itemBuilder: (context, index) {
        final item = _quickActions[index];
        return GestureDetector(
          onTap: () {
            final label = item['label'] as String;
            switch (label) {
              case 'Deposit':
                Navigator.pushNamed(context, '/deposit');
                break;
              case 'Transfer':
                Navigator.pushNamed(context, '/transfer');
                break;
              case 'Riwayat':
                Navigator.pushNamed(context, '/wallet');
                break;
              default:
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

  Widget _buildRecentTransactions() {
    return Consumer<TransactionHistoryNotifier>(
      builder: (context, history, child) {
        final transactions = history.state.transactions;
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
                    children: transactions.take(5).map(_buildTransactionTile).toList(),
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
      },
    );
  }

  Widget _buildTransactionTile(TransactionModel transaction) {
    final color = transaction.status.toLowerCase() == 'success' ? Colors.green : transaction.status.toLowerCase() == 'pending' ? Colors.orange : Colors.red;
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
      onTap: () => Navigator.pushNamed(context, '/wallet', arguments: transaction),
    );
  }

  Widget _buildTabContent(int index, UserModel user, WalletState walletState) {
    switch (index) {
      case 0:
        return _buildHomeTab(user, walletState);
      case 1:
        return const Center(child: Text('PPOB Tab')); // Placeholder
      case 2:
        return const Center(child: Text('Transfer Tab')); // Placeholder
      case 3:
        return const Center(child: Text('Profil Tab')); // Placeholder
      case 4:
        return const Center(child: Text('Notifikasi Tab')); // Placeholder
      default:
        return _buildHomeTab(user, walletState);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = Provider.of<AuthProvider>(context).state;
    final walletState = Provider.of<WalletNotifier>(context).state;

    if (authState is! AuthAuthenticated) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final user = authState.user;

    return Scaffold(
      body: _buildTabContent(_currentIndex, user, walletState),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (value) => setState(() => _currentIndex = value),
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.credit_card), label: 'PPOB'),
          BottomNavigationBarItem(icon: Icon(Icons.sync_alt), label: 'Transfer'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
          BottomNavigationBarItem(icon: Icon(Icons.notifications), label: 'Notifikasi'),
        ],
      ),
    );
  }
}
