import 'package:cloud_firestore/cloud_firestore.dart';

class TransactionModel {
  final String id;
  final String title;
  final String description;
  final double amount;
  final String type; // 'income' | 'expense'
  final String category;
  final DateTime date;
  final String? walletId;

  const TransactionModel({
    required this.id,
    required this.title,
    required this.description,
    required this.amount,
    required this.type,
    required this.category,
    required this.date,
    this.walletId,
  });

  factory TransactionModel.fromMap(Map<String, dynamic> map, String id) {
    return TransactionModel(
      id: id,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      amount: (map['amount'] ?? 0).toDouble(),
      type: map['type'] ?? 'expense',
      category: map['category'] ?? 'Бусад',
      date: (map['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      walletId: map['walletId'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'amount': amount,
      'type': type,
      'category': category,
      'date': Timestamp.fromDate(date),
      'walletId': walletId,
    };
  }

  bool get isExpense => type == 'expense';
  bool get isIncome => type == 'income';

  TransactionModel copyWith({
    String? id,
    String? title,
    String? description,
    double? amount,
    String? type,
    String? category,
    DateTime? date,
    String? walletId,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      category: category ?? this.category,
      date: date ?? this.date,
      walletId: walletId ?? this.walletId,
    );
  }
}

class BillModel {
  final String id;
  final String service;
  final String description;
  final double amount;
  final DateTime date;
  final String paymentMethod;
  final String status; // 'paid' | 'pending'
  final String qrData;

  const BillModel({
    required this.id,
    required this.service,
    required this.description,
    required this.amount,
    required this.date,
    required this.paymentMethod,
    required this.status,
    required this.qrData,
  });

  factory BillModel.fromMap(Map<String, dynamic> map, String id) {
    return BillModel(
      id: id,
      service: map['service'] ?? '',
      description: map['description'] ?? '',
      amount: (map['amount'] ?? 0).toDouble(),
      date: (map['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      paymentMethod: map['paymentMethod'] ?? '',
      status: map['status'] ?? 'pending',
      qrData: map['qrData'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'service': service,
      'description': description,
      'amount': amount,
      'date': Timestamp.fromDate(date),
      'paymentMethod': paymentMethod,
      'status': status,
      'qrData': qrData,
    };
  }

  BillModel copyWith({
    String? id,
    String? service,
    String? description,
    double? amount,
    DateTime? date,
    String? paymentMethod,
    String? status,
    String? qrData,
  }) {
    return BillModel(
      id: id ?? this.id,
      service: service ?? this.service,
      description: description ?? this.description,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      status: status ?? this.status,
      qrData: qrData ?? this.qrData,
    );
  }
}
