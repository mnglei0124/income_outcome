import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/transaction_model.dart';
import 'package:uuid/uuid.dart';

class FirestoreService {
  static final FirestoreService _instance = FirestoreService._internal();
  factory FirestoreService() => _instance;
  FirestoreService._internal();

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final _uuid = const Uuid();

  // For offline demo
  bool isOffline = false;
  double _mockBalance = 1250000.0;
  final List<TransactionModel> _mockTransactions = [];
  final List<BillModel> _mockBills = [];

  final _balanceController = StreamController<double>.broadcast();
  final _txnController = StreamController<List<TransactionModel>>.broadcast();
  final _billController = StreamController<List<BillModel>>.broadcast();

  String get _uid => _auth.currentUser?.uid ?? 'demo_user';

  void _notify() {
    _balanceController.add(_mockBalance);
    _txnController.add(List.from(_mockTransactions));
    _billController.add(List.from(_mockBills));
  }

  // ── Wallet ──────────────────────────────────────────────────────────────────

  Stream<double> walletBalanceStream() {
    if (isOffline) {
      _notify();
      return _balanceController.stream;
    }
    return _db
        .collection('users')
        .doc(_uid)
        .snapshots()
        .map((s) => (s.data()?['walletBalance'] ?? 0.0).toDouble());
  }

  Future<void> topUpWallet(double amount) async {
    if (isOffline) {
      _mockBalance += amount;
      await addTransaction(TransactionModel(
        id: _uuid.v4(),
        title: 'Түрүүвч цэнэглэлт',
        description: 'Wallet top-up',
        amount: amount,
        type: 'income',
        category: 'Түрүүвч',
        date: DateTime.now(),
      ));
      _notify();
      return;
    }
    await _db
        .collection('users')
        .doc(_uid)
        .update({'walletBalance': FieldValue.increment(amount)});

    await addTransaction(TransactionModel(
      id: _uuid.v4(),
      title: 'Түрүүвч цэнэглэлт',
      description: 'Wallet top-up',
      amount: amount,
      type: 'income',
      category: 'Түрүүвч',
      date: DateTime.now(),
    ));
  }

  Future<void> deductWallet(double amount) async {
    if (isOffline) {
      _mockBalance -= amount;
      _notify();
      return;
    }
    await _db
        .collection('users')
        .doc(_uid)
        .update({'walletBalance': FieldValue.increment(-amount)});
  }

  // ── Transactions ─────────────────────────────────────────────────────────────

  Stream<List<TransactionModel>> transactionsStream() {
    if (isOffline) {
      _notify();
      return _txnController.stream;
    }
    return _db
        .collection('users')
        .doc(_uid)
        .collection('transactions')
        .orderBy('date', descending: true)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => TransactionModel.fromMap(d.data(), d.id)).toList());
  }

  Future<void> addTransaction(TransactionModel txn) async {
    final id = txn.id.isEmpty ? _uuid.v4() : txn.id;

    if (isOffline) {
      _mockTransactions.insert(0, txn.copyWith(id: id));
      if (txn.type == 'income') {
        _mockBalance += txn.amount;
      } else if (txn.type == 'expense') {
        _mockBalance -= txn.amount;
      }
      _notify();
      return;
    }

    await _db
        .collection('users')
        .doc(_uid)
        .collection('transactions')
        .doc(id)
        .set(txn.toMap());

    if (txn.type == 'income') {
      await _db
          .collection('users')
          .doc(_uid)
          .update({'walletBalance': FieldValue.increment(txn.amount)});
    } else if (txn.type == 'expense') {
      await _db
          .collection('users')
          .doc(_uid)
          .update({'walletBalance': FieldValue.increment(-txn.amount)});
    }
  }

  Future<void> deleteTransaction(String txnId, TransactionModel txn) async {
    if (isOffline) {
      _mockTransactions.removeWhere((t) => t.id == txnId);
      if (txn.type == 'income') {
        _mockBalance -= txn.amount;
      } else if (txn.type == 'expense') {
        _mockBalance += txn.amount;
      }
      _notify();
      return;
    }

    await _db
        .collection('users')
        .doc(_uid)
        .collection('transactions')
        .doc(txnId)
        .delete();

    if (txn.type == 'income') {
      await _db
          .collection('users')
          .doc(_uid)
          .update({'walletBalance': FieldValue.increment(-txn.amount)});
    } else if (txn.type == 'expense') {
      await _db
          .collection('users')
          .doc(_uid)
          .update({'walletBalance': FieldValue.increment(txn.amount)});
    }
  }

  // ── Bills ────────────────────────────────────────────────────────────────────

  Stream<List<BillModel>> billsStream() {
    if (isOffline) {
      _notify();
      return _billController.stream;
    }
    return _db
        .collection('users')
        .doc(_uid)
        .collection('bills')
        .orderBy('date', descending: true)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => BillModel.fromMap(d.data(), d.id)).toList());
  }

  Future<String> addBill(BillModel bill) async {
    final id = _uuid.v4();
    if (isOffline) {
      _mockBills.insert(0, bill.copyWith(id: id));
      _notify();
      return id;
    }
    await _db
        .collection('users')
        .doc(_uid)
        .collection('bills')
        .doc(id)
        .set(bill.toMap());
    return id;
  }

  // ── User Profile ─────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> getUserProfile() async {
    if (isOffline) {
      return {
        'name': 'Demo User',
        'email': 'demo@example.com',
        'walletBalance': _mockBalance,
      };
    }
    final doc = await _db.collection('users').doc(_uid).get();
    return doc.data() ?? {};
  }
}
