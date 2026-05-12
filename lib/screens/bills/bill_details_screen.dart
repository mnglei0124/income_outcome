import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../core/theme.dart';

class BillDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> billData;
  const BillDetailsScreen({super.key, required this.billData});

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat('#,###.##', 'en_US');
    final amount = (billData['amount'] ?? 0.0).toDouble();
    final service = billData['service'] ?? 'Төлбөр';
    final date = billData['date'] != null
        ? (billData['date'] as DateTime)
        : DateTime.now();
    final paymentMethod = billData['paymentMethod'] ?? 'Түрүүвч';
    final status = billData['status'] ?? 'pending';
    final isPaid = status == 'paid';
    final dateFmt = DateFormat('yyyy.MM.dd HH:mm');

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Баримтын дэлгэрэнгүй'),
        leading: GestureDetector(
          onTap: () => context.go('/wallet'),
          child: const Icon(Icons.arrow_back_rounded),
        ),
        actions: [
          if (isPaid)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: GestureDetector(
                onTap: () => context.go('/bills/receipt', extra: billData),
                child: const Icon(Icons.qr_code_rounded,
                    color: AppColors.primary),
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Status badge
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isPaid
                      ? [const Color(0xFF00A86B), const Color(0xFF00875A)]
                      : [const Color(0xFF7F3DFF), const Color(0xFF4B0FD4)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isPaid
                          ? Icons.check_circle_outline_rounded
                          : Icons.pending_outlined,
                      color: Colors.white,
                      size: 40,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    isPaid ? 'Төлсөн' : 'Хүлээгдэж буй',
                    style: GoogleFonts.inter(
                        color: Colors.white70, fontSize: 14),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '₮${fmt.format(amount)}',
                    style: GoogleFonts.inter(
                      color: Colors.white,
                      fontSize: 36,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Details card
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                children: [
                  _DetailRow(
                    icon: Icons.store_outlined,
                    label: 'Үйлчилгэ',
                    value: service,
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  _DetailRow(
                    icon: Icons.calendar_today_outlined,
                    label: 'Огноо',
                    value: dateFmt.format(date),
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  _DetailRow(
                    icon: Icons.account_balance_wallet_outlined,
                    label: 'Төлбөрийн хэрэгсэл',
                    value: paymentMethod,
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  _DetailRow(
                    icon: Icons.tag_rounded,
                    label: 'Гүйлгээний дугаар',
                    value: billData['id'] ??
                        '#${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
                  ),
                  const Divider(height: 1, indent: 16, endIndent: 16),
                  _DetailRow(
                    icon: Icons.info_outline_rounded,
                    label: 'Төлөв',
                    value: isPaid ? 'Амжилттай' : 'Хүлээгдэж буй',
                    valueColor: isPaid ? AppColors.income : AppColors.yellowDark,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            if (!isPaid) ...[
              ElevatedButton.icon(
                onPressed: () => context.go('/bills/payment', extra: billData),
                icon: const Icon(Icons.payment_rounded),
                label: const Text('Төлбөр төлөх'),
              ),
              const SizedBox(height: 12),
            ],

            if (isPaid)
              OutlinedButton.icon(
                onPressed: () => context.go('/bills/receipt', extra: billData),
                icon: const Icon(Icons.qr_code_rounded),
                label: const Text('QR баримт харах'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary),
                ),
              ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          Icon(icon, color: AppColors.textSecondary, size: 20),
          const SizedBox(width: 12),
          Text(label,
              style: GoogleFonts.inter(
                  color: AppColors.textSecondary, fontSize: 14)),
          const Spacer(),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: GoogleFonts.inter(
                fontWeight: FontWeight.w600,
                color: valueColor ?? AppColors.textPrimary,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
