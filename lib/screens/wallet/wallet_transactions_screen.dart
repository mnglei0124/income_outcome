import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/theme.dart';
import '../../providers/transaction_provider.dart';
import '../../models/transaction_model.dart';

class WalletTransactionsScreen extends StatefulWidget {
  const WalletTransactionsScreen({super.key});

  @override
  State<WalletTransactionsScreen> createState() =>
      _WalletTransactionsScreenState();
}

class _WalletTransactionsScreenState extends State<WalletTransactionsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  final fmt = NumberFormat('#,###', 'en_US');
  final dateFmt = DateFormat('yyyy.MM.dd');

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final txnProvider = context.read<TransactionProvider>();
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Гүйлгээний түүх'),
        leading: GestureDetector(
          onTap: () => context.go('/wallet'),
          child: const Icon(Icons.arrow_back_rounded),
        ),
        bottom: TabBar(
          controller: _tabCtrl,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.primary,
          indicatorSize: TabBarIndicatorSize.label,
          labelStyle:
              GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 14),
          tabs: const [
            Tab(text: 'Бүгд'),
            Tab(text: 'Орлого'),
            Tab(text: 'Зарлага'),
          ],
        ),
      ),
      body: StreamBuilder<List<TransactionModel>>(
        stream: txnProvider.transactionsStream,
        builder: (context, snap) {
          final all = snap.data ?? [];
          final income = all.where((t) => t.isIncome).toList();
          final expense = all.where((t) => t.isExpense).toList();

          return TabBarView(
            controller: _tabCtrl,
            children: [
              _buildList(all),
              _buildList(income),
              _buildList(expense),
            ],
          );
        },
      ),
    );
  }

  Widget _buildList(List<TransactionModel> txns) {
    if (txns.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.receipt_long_outlined,
                size: 64, color: AppColors.border),
            const SizedBox(height: 16),
            Text('Гүйлгээ байхгүй байна',
                style:
                    GoogleFonts.inter(color: AppColors.textSecondary)),
          ],
        ),
      );
    }

    // Group by date
    final grouped = <String, List<TransactionModel>>{};
    for (final t in txns) {
      final key = dateFmt.format(t.date);
      grouped.putIfAbsent(key, () => []).add(t);
    }

    final entries = grouped.entries.toList();
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: entries.length,
      itemBuilder: (context, i) {
        final entry = entries[i];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                entry.key,
                style: GoogleFonts.inter(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
            ...entry.value.map((txn) => _buildTile(txn)),
          ],
        );
      },
    );
  }

  Widget _buildTile(TransactionModel txn) {
    final isExpense = txn.isExpense;
    final color = isExpense ? AppColors.expense : AppColors.income;
    final bgColor = isExpense ? AppColors.red10 : AppColors.incomeLight;
    final icon = isExpense
        ? Icons.arrow_upward_rounded
        : Icons.arrow_downward_rounded;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration:
                BoxDecoration(color: bgColor, shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(txn.title,
                    style: GoogleFonts.inter(
                        fontWeight: FontWeight.w600, fontSize: 15)),
                const SizedBox(height: 2),
                Text(txn.category,
                    style: GoogleFonts.inter(
                        color: AppColors.textSecondary, fontSize: 13)),
              ],
            ),
          ),
          Text(
            '${isExpense ? '-' : '+'}₮${fmt.format(txn.amount)}',
            style: GoogleFonts.inter(
                color: color, fontWeight: FontWeight.w700, fontSize: 15),
          ),
        ],
      ),
    );
  }
}
