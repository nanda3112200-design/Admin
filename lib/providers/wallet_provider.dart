import 'package:flutter/foundation.dart';

import '../data/models/transaction_model.dart';
import '../data/models/wallet_model.dart';
import '../data/repositories/wallet_repository.dart';

class WalletState {
  final WalletModel? wallet;
  final String? error;
  final bool isLoading;

  WalletState({this.wallet, this.error, this.isLoading = false});

  WalletState copyWith({WalletModel? wallet, String? error, bool? isLoading}) {
    return WalletState(
      wallet: wallet ?? this.wallet,
      error: error ?? this.error,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class WalletNotifier extends ChangeNotifier {
  final WalletRepository _repository;
  WalletState _state = WalletState(isLoading: false);

  WalletNotifier({WalletRepository? repository}) : _repository = repository ?? WalletRepository();

  WalletState get state => _state;

  Future<void> refreshBalance() async {
    _state = _state.copyWith(isLoading: true, error: null);
    notifyListeners();

    final result = await _repository.getBalance();
    if (result.success && result.data != null) {
      _state = _state.copyWith(wallet: result.data, isLoading: false);
    } else {
      _state = _state.copyWith(error: result.error, isLoading: false);
    }

    notifyListeners();
  }
}

class TransactionHistoryState {
  final List<TransactionModel> transactions;
  final int page;
  final bool hasMore;
  final String? statusFilter;
  final String? typeFilter;
  final bool isLoading;
  final String? error;

  TransactionHistoryState({
    this.transactions = const [],
    this.page = 1,
    this.hasMore = true,
    this.statusFilter,
    this.typeFilter,
    this.isLoading = false,
    this.error,
  });

  TransactionHistoryState copyWith({
    List<TransactionModel>? transactions,
    int? page,
    bool? hasMore,
    String? statusFilter,
    String? typeFilter,
    bool? isLoading,
    String? error,
  }) {
    return TransactionHistoryState(
      transactions: transactions ?? this.transactions,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      statusFilter: statusFilter ?? this.statusFilter,
      typeFilter: typeFilter ?? this.typeFilter,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

class TransactionHistoryNotifier extends ChangeNotifier {
  final WalletRepository _repository;
  TransactionHistoryState _state = TransactionHistoryState();

  TransactionHistoryNotifier({WalletRepository? repository}) : _repository = repository ?? WalletRepository();

  TransactionHistoryState get state => _state;

  Future<void> loadInitialHistory() async {
    _state = _state.copyWith(isLoading: true, error: null, page: 1, transactions: []);
    notifyListeners();
    await _loadHistory(page: 1);
  }

  Future<void> loadMoreHistory() async {
    if (!_state.hasMore || _state.isLoading) return;
    await _loadHistory(page: _state.page + 1);
  }

  Future<void> applyFilters({String? type, String? status}) async {
    _state = _state.copyWith(
      isLoading: true,
      error: null,
      page: 1,
      typeFilter: type,
      statusFilter: status,
      transactions: [],
      hasMore: true,
    );
    notifyListeners();

    await _loadHistory(page: 1);
  }

  Future<void> _loadHistory({required int page}) async {
    _state = _state.copyWith(isLoading: true, error: null);
    notifyListeners();

    final result = await _repository.getHistory(
      page: page,
      limit: 10,
      type: _state.typeFilter,
      status: _state.statusFilter,
    );

    if (result.success && result.data != null) {
      final newTransactions = List<TransactionModel>.from(_state.transactions)..addAll(result.data!);
      _state = _state.copyWith(
        transactions: newTransactions,
        page: page,
        hasMore: result.data!.length == 10,
        isLoading: false,
      );
    } else {
      _state = _state.copyWith(
        isLoading: false,
        error: result.error,
      );
    }

    notifyListeners();
  }
}
