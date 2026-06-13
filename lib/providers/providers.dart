import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'auth_provider.dart';
import 'wallet_provider.dart';

class AppProviders {
  static List<SingleChildWidget> all() {
    return [
      ChangeNotifierProvider(create: (_) => AuthProvider()),
      ChangeNotifierProvider(create: (_) => WalletNotifier()),
      ChangeNotifierProvider(create: (_) => TransactionHistoryNotifier()),
    ];
  }
}
