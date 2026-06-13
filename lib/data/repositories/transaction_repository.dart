/// Example Repository untuk Payment/Transaction
/// Demonstrasi penggunaan ApiService dengan JWT token

import 'package:logger/logger.dart';
import '../services/api_service.dart';

class Transaction {
  final String id;
  final String userId;
  final String type;
  final double amount;
  final String status;
  final DateTime createdAt;

  Transaction({
    required this.id,
    required this.userId,
    required this.type,
    required this.amount,
    required this.status,
    required this.createdAt,
  });

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      type: json['type'] as String,
      amount: (json['amount'] as num).toDouble(),
      status: json['status'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'type': type,
      'amount': amount,
      'status': status,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

/// Repository untuk mengelola transactions
/// Semua request ke backend akan otomatis menambahkan JWT token
class TransactionRepository {
  final ApiService _apiService = ApiService();
  final Logger _logger = Logger();

  /// Ambil semua transactions user
  /// GET /api/transactions
  Future<List<Transaction>> getTransactions() async {
    try {
      _logger.i('Fetching transactions');
      
      final response = await _apiService.get('/api/transactions');

      if (ApiService.isSuccessResponse(response)) {
        final responseData = ApiService.parseJson(response);
        final transactions = responseData['data'] as List?;

        if (transactions != null) {
          return transactions
              .map((tx) => Transaction.fromJson(tx as Map<String, dynamic>))
              .toList();
        }
        return [];
      } else if (ApiService.isUnauthorized(response)) {
        _logger.e('Unauthorized - Token might be expired');
        throw Exception('Session expired. Please login again.');
      } else {
        throw Exception('Failed to fetch transactions');
      }
    } catch (e) {
      _logger.e('Error fetching transactions: $e');
      rethrow;
    }
  }

  /// Ambil detail transaction
  /// GET /api/transactions/{id}
  Future<Transaction> getTransactionById(String id) async {
    try {
      _logger.i('Fetching transaction: $id');
      
      final response = await _apiService.get('/api/transactions/$id');

      if (ApiService.isSuccessResponse(response)) {
        final responseData = ApiService.parseJson(response);
        return Transaction.fromJson(responseData['data'] as Map<String, dynamic>);
      } else if (ApiService.isUnauthorized(response)) {
        throw Exception('Session expired. Please login again.');
      } else {
        throw Exception('Failed to fetch transaction');
      }
    } catch (e) {
      _logger.e('Error fetching transaction: $e');
      rethrow;
    }
  }

  /// Buat transaction baru
  /// POST /api/transactions
  /// Header otomatis menambahkan: Authorization: Bearer {token}
  Future<Transaction> createTransaction({
    required String type,
    required double amount,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      _logger.i('Creating transaction: type=$type, amount=$amount');
      
      final response = await _apiService.post(
        '/api/transactions',
        body: {
          'type': type,
          'amount': amount,
          'metadata': metadata ?? {},
        },
      );

      if (ApiService.isSuccessResponse(response)) {
        final responseData = ApiService.parseJson(response);
        return Transaction.fromJson(responseData['data'] as Map<String, dynamic>);
      } else if (ApiService.isUnauthorized(response)) {
        throw Exception('Session expired. Please login again.');
      } else {
        final errorData = ApiService.parseJson(response);
        throw Exception(errorData['message'] ?? 'Failed to create transaction');
      }
    } catch (e) {
      _logger.e('Error creating transaction: $e');
      rethrow;
    }
  }

  /// Update transaction status
  /// PUT /api/transactions/{id}
  Future<Transaction> updateTransaction(
    String id, {
    required String status,
  }) async {
    try {
      _logger.i('Updating transaction: $id, status=$status');
      
      final response = await _apiService.put(
        '/api/transactions/$id',
        body: {
          'status': status,
        },
      );

      if (ApiService.isSuccessResponse(response)) {
        final responseData = ApiService.parseJson(response);
        return Transaction.fromJson(responseData['data'] as Map<String, dynamic>);
      } else if (ApiService.isUnauthorized(response)) {
        throw Exception('Session expired. Please login again.');
      } else {
        throw Exception('Failed to update transaction');
      }
    } catch (e) {
      _logger.e('Error updating transaction: $e');
      rethrow;
    }
  }

  /// Cancel transaction
  /// PATCH /api/transactions/{id}/cancel
  Future<Transaction> cancelTransaction(String id) async {
    try {
      _logger.i('Cancelling transaction: $id');
      
      final response = await _apiService.patch(
        '/api/transactions/$id/cancel',
      );

      if (ApiService.isSuccessResponse(response)) {
        final responseData = ApiService.parseJson(response);
        return Transaction.fromJson(responseData['data'] as Map<String, dynamic>);
      } else if (ApiService.isUnauthorized(response)) {
        throw Exception('Session expired. Please login again.');
      } else {
        throw Exception('Failed to cancel transaction');
      }
    } catch (e) {
      _logger.e('Error cancelling transaction: $e');
      rethrow;
    }
  }

  /// Delete transaction
  /// DELETE /api/transactions/{id}
  Future<void> deleteTransaction(String id) async {
    try {
      _logger.i('Deleting transaction: $id');
      
      final response = await _apiService.delete('/api/transactions/$id');

      if (!ApiService.isSuccessResponse(response)) {
        if (ApiService.isUnauthorized(response)) {
          throw Exception('Session expired. Please login again.');
        } else {
          throw Exception('Failed to delete transaction');
        }
      }
      
      _logger.i('Transaction deleted successfully');
    } catch (e) {
      _logger.e('Error deleting transaction: $e');
      rethrow;
    }
  }

  /// Ambil summary transactions user
  /// GET /api/transactions/summary
  Future<Map<String, dynamic>> getTransactionSummary() async {
    try {
      _logger.i('Fetching transaction summary');
      
      final response = await _apiService.get('/api/transactions/summary');

      if (ApiService.isSuccessResponse(response)) {
        final responseData = ApiService.parseJson(response);
        return responseData['data'] as Map<String, dynamic>;
      } else if (ApiService.isUnauthorized(response)) {
        throw Exception('Session expired. Please login again.');
      } else {
        throw Exception('Failed to fetch summary');
      }
    } catch (e) {
      _logger.e('Error fetching summary: $e');
      rethrow;
    }
  }
}

/// Contoh Usage:
/// 
/// ```dart
/// class TransactionScreen extends StatefulWidget {
///   @override
///   State<TransactionScreen> createState() => _TransactionScreenState();
/// }
/// 
/// class _TransactionScreenState extends State<TransactionScreen> {
///   final _repository = TransactionRepository();
///   late Future<List<Transaction>> _transactionsFuture;
/// 
///   @override
///   void initState() {
///     super.initState();
///     _transactionsFuture = _repository.getTransactions();
///   }
/// 
///   @override
///   Widget build(BuildContext context) {
///     return FutureBuilder<List<Transaction>>(
///       future: _transactionsFuture,
///       builder: (context, snapshot) {
///         if (snapshot.connectionState == ConnectionState.waiting) {
///           return const Center(child: CircularProgressIndicator());
///         }
/// 
///         if (snapshot.hasError) {
///           return Center(child: Text('Error: ${snapshot.error}'));
///         }
/// 
///         final transactions = snapshot.data ?? [];
///         return ListView.builder(
///           itemCount: transactions.length,
///           itemBuilder: (context, index) {
///             final tx = transactions[index];
///             return ListTile(
///               title: Text(tx.type),
///               subtitle: Text('Rp. ${tx.amount}'),
///               trailing: Text(tx.status),
///             );
///           },
///         );
///       },
///     );
///   }
/// }
/// ```
