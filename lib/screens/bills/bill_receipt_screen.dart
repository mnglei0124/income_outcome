import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';
import '../../core/theme.dart';

class BillReceiptScreen extends StatelessWidget {
  final Map<String, dynamic> billData;
  const BillReceiptScreen({super.key, required this.billData});

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat('#,###.##', 'en_US');
    final amount = (billData['amount'] ?? 0.0).toDouble();
    final service = billData['service'] ?? 'Төлбөр';
    final paymentMethod = billData['paymentMethod'] ?? 'Түрүүвч';
    final date = billData['date'] != null
        ? (billData['date'] as DateTime)
        : DateTime.now();
    final qrData = billData['qrData'] ??
        'BILL:${billData['id'] ?? 'unknown'}:$service:$amount:$date';
    final billId = billData['id'] ?? 'TXN${DateTime.now().millisecondsSinceEpoch}';
    final dateFmt = DateFormat('yyyy.MM.dd HH:mm');

    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => context.go('/home'),
          child: const Icon(Icons.arrow_back_rounded, color: Colors.white),
        ),
        title: Text('Баримт',
            style: GoogleFonts.inter(
                color: Colors.white, fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            onPressed: () {
              Share.share(
                'Төлбөрийн баримт\n'
                    'Үйлчилгэ: $service\n'
                    'Дүн: ₮${fmt.format(amount)}\n'
                    'Огноо: ${dateFmt.format(date)}\n'
                    'Дугаар: $billId',
              );
            },
            icon: const Icon(Icons.share_rounded, color: Colors.white),
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              // Success animation
              Container(
                width: 80,
                height: 80,
                decoration: const BoxDecoration(
                  color: AppColors.income,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_rounded,
                    color: Colors.white, size: 44),
              ),
              const SizedBox(height: 16),
              Text(
                'Амжилттай!',
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                'Таны төлбөр амжилттай төлөгдлөө',
                style: GoogleFonts.inter(
                    color: Colors.white60, fontSize: 14),
              ),
              const SizedBox(height: 32),

              // Receipt card
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  children: [
                    // Top receipt section
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          Text(service,
                              style: GoogleFonts.inter(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              )),
                          const SizedBox(height: 8),
                          Text(
                            '₮${fmt.format(amount)}',
                            style: GoogleFonts.inter(
                              fontSize: 36,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.incomeLight,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text('Амжилттай төлөгдсөн',
                                style: GoogleFonts.inter(
                                    color: AppColors.income,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600)),
                          ),
                        ],
                      ),
                    ),

                    // Dotted divider
                    _DottedDivider(),

                    // QR Code
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          Text('QR Баримт',
                              style: GoogleFonts.inter(
                                  fontSize: 14,
                                  color: AppColors.textSecondary,
                                  fontWeight: FontWeight.w500)),
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                  color: AppColors.border, width: 1),
                            ),
                            child: QrImageView(
                              data: qrData,
                              version: QrVersions.auto,
                              size: 180,
                              eyeStyle: const QrEyeStyle(
                                eyeShape: QrEyeShape.square,
                                color: AppColors.textPrimary,
                              ),
                              dataModuleStyle: const QrDataModuleStyle(
                                dataModuleShape: QrDataModuleShape.square,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'QR кодыг скан хийж баримтаа шалгана уу',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.inter(
                                color: AppColors.textSecondary,
                                fontSize: 12),
                          ),
                        ],
                      ),
                    ),

                    // Dotted divider
                    _DottedDivider(),

                    // Details
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          _ReceiptRow(label: 'Дугаар', value: billId.length > 12 ? billId.substring(0, 12) + '...' : billId),
                          const SizedBox(height: 10),
                          _ReceiptRow(label: 'Огноо', value: dateFmt.format(date)),
                          const SizedBox(height: 10),
                          _ReceiptRow(
                              label: 'Төлбөрийн хэрэгсэл',
                              value: paymentMethod),
                          const SizedBox(height: 10),
                          _ReceiptRow(
                              label: 'Дүн',
                              value: '₮${fmt.format(amount)}',
                              valueColor: AppColors.primary),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // Actions
              ElevatedButton.icon(
                onPressed: () {
                  Share.share(
                    'Төлбөрийн баримт\n'
                    'Үйлчилгэ: $service\n'
                    'Дүн: ₮${fmt.format(amount)}\n'
                    'Огноо: ${dateFmt.format(date)}\n'
                    'Дугаар: $billId',
                  );
                },
                icon: const Icon(Icons.share_rounded),
                label: const Text('Баримт хуваалцах'),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () => context.go('/home'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white38),
                ),
                child: const Text('Нүүр хуудас руу буцах'),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReceiptRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _ReceiptRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: GoogleFonts.inter(
                color: AppColors.textSecondary, fontSize: 14)),
        Text(value,
            style: GoogleFonts.inter(
              fontWeight: FontWeight.w600,
              fontSize: 14,
              color: valueColor ?? AppColors.textPrimary,
            )),
      ],
    );
  }
}

class _DottedDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const SizedBox(
          width: 12,
          height: 24,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Color(0xFF1A1A2E),
              borderRadius: BorderRadius.only(
                topRight: Radius.circular(12),
                bottomRight: Radius.circular(12),
              ),
            ),
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              const dashWidth = 8.0;
              const dashSpace = 5.0;
              final dashCount =
                  (constraints.constrainWidth() / (dashWidth + dashSpace))
                      .floor();
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(
                  dashCount,
                  (_) => Container(
                    width: dashWidth,
                    height: 1.5,
                    color: AppColors.border,
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(
          width: 12,
          height: 24,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Color(0xFF1A1A2E),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(12),
                bottomLeft: Radius.circular(12),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
