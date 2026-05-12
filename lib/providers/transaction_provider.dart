import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import '../models/transaction_model.dart';

class TransactionProvider extends ChangeNotifier {
  final FirestoreService _service = FirestoreService();

  Stream<List<TransactionModel>> get transactionsStream =>
      _service.transactionsStream();

  Stream<double> get balanceStream => _service.walletBalanceStream();

  Future<void> addTransaction(TransactionModel txn) async {
    await _service.addTransaction(txn);
  }

  Future<void> deleteTransaction(String id, TransactionModel txn) async {
    await _service.deleteTransaction(id, txn);
  }

  Future<void> topUpWallet(double amount) async {
    await _service.topUpWallet(amount);
  }

  double calcTotal(List<TransactionModel> txns, String type) {
    return txns
        .where((t) => t.type == type)
        .fold(0.0, (sum, t) => sum + t.amount);
  }
}
