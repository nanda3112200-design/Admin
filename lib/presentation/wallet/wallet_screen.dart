import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/wallet_provider.dart';
import 'transaction_history_screen.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({Key? key}) : super(key: key);

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<WalletNotifier>(context, listen: false).refreshBalance();
      Provider.of<TransactionHistoryNotifier>(context, listen: false).loadInitialHistory();
    });
  }

  @override
  Widget build(BuildContext context) {
    return const TransactionHistoryScreen();
  }
}
