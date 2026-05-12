import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../../core/theme.dart';
import '../../providers/transaction_provider.dart';
import '../../models/transaction_model.dart';
import '../../services/firestore_service.dart';

class BillPaymentScreen extends StatefulWidget {
  final Map<String, dynamic> billData;
  const BillPaymentScreen({super.key, required this.billData});

  @override
  State<BillPaymentScreen> createState() => _BillPaymentScreenState();
}

class _BillPaymentScreenState extends State<BillPaymentScreen> {
  final _serviceCtrl = TextEditingController();
  final _amountCtrl = TextEditingController();
  String _paymentMethod = 'Түрүүвч';
  bool _isProcessing = false;
  final fmt = NumberFormat('#,###', 'en_US');

  final _paymentMethods = [
    _PayMethod('Түрүүвч', Icons.account_balance_wallet_rounded, AppColors.primary),
    _PayMethod('Дебит карт', Icons.credit_card_rounded, const Color(0xFF0066CC)),
    _PayMethod('Хаан банк', Icons.account_balance_rounded, const Color(0xFF0066CC)),
    _PayMethod('Голомт банк', Icons.account_balance_rounded, const Color(0xFF003580)),
  ];

  @override
  void initState() {
    super.initState();
    _serviceCtrl.text = widget.billData['service'] ?? '';
    if (widget.billData['amount'] != null) {
      _amountCtrl.text = widget.billData['amount'].toString();
    }
  }

  @override
  void dispose() {
    _serviceCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  Future<void> _pay() async {
    final amount = double.tryParse(_amountCtrl.text.replaceAll(',', ''));
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Дүнгээ оруулна уу')),
      );
      return;
    }
    if (_serviceCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Үйлчилгээний нэрийг оруулна уу')),
      );
      return;
    }

    setState(() => _isProcessing = true);

    final billId = const Uuid().v4();
    final now = DateTime.now();

    // Save bill to Firestore
    final firestoreService = FirestoreService();
    await firestoreService.addBill(BillModel(
      id: billId,
      service: _serviceCtrl.text.trim(),
      description: 'Төлбөр: $_paymentMethod',
      amount: amount,
      date: now,
      paymentMethod: _paymentMethod,
      status: 'paid',
      qrData: 'BILL:$billId:${_serviceCtrl.text}:$amount:$now',
    ));

    // Also record as expense transaction
    if (!mounted) return;
    await context.read<TransactionProvider>().addTransaction(
          TransactionModel(
            id: const Uuid().v4(),
            title: _serviceCtrl.text.trim(),
            description: 'Баримт төлбөр',
            amount: amount,
            type: 'expense',
            category: 'Баримт',
            date: now,
          ),
        );

    if (!mounted) return;
    setState(() => _isProcessing = false);

    context.go('/bills/receipt', extra: {
      'id': billId,
      'service': _serviceCtrl.text.trim(),
      'amount': amount,
      'date': now,
      'paymentMethod': _paymentMethod,
      'status': 'paid',
      'qrData': 'BILL:$billId:${_serviceCtrl.text}:$amount:$now',
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Төлбөр төлөх'),
        leading: GestureDetector(
          onTap: () => Navigator.of(context).pop(),
          child: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Bill info
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Төлбөрийн мэдээлэл',
                      style: GoogleFonts.inter(
                          fontWeight: FontWeight.w700, fontSize: 16)),
                  const SizedBox(height: 16),
                  _buildLabel('Үйлчилгээний нэр'),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _serviceCtrl,
                    decoration: InputDecoration(
                      hintText: 'Жишээ: Цахилгааны төлбөр',
                      filled: true,
                      fillColor: AppColors.background,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      prefixIcon: const Icon(Icons.store_outlined,
                          color: AppColors.textSecondary),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildLabel('Дүн (₮)'),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _amountCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      hintText: '0',
                      filled: true,
                      fillColor: AppColors.background,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      prefixText: '₮ ',
                      prefixStyle: GoogleFonts.inter(
                          fontWeight: FontWeight.w600, fontSize: 16),
                    ),
                    style: GoogleFonts.inter(
                        fontWeight: FontWeight.w700, fontSize: 18),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Payment method
            Text('Төлбөрийн хэрэгсэл',
                style: GoogleFonts.inter(
                    fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(height: 12),
            ..._paymentMethods.map((m) => _PayMethodTile(
                  method: m,
                  selected: _paymentMethod == m.name,
                  onTap: () => setState(() => _paymentMethod = m.name),
                )),
            const SizedBox(height: 32),

            // Summary
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.violet10,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Нийт дүн',
                          style: GoogleFonts.inter(
                              color: AppColors.textSecondary)),
                      ValueListenableBuilder(
                        valueListenable: _amountCtrl,
                        builder: (_, val, _) {
                          final amt = double.tryParse(
                                  val.text.replaceAll(',', '')) ??
                              0;
                          return Text(
                            '₮${fmt.format(amt)}',
                            style: GoogleFonts.inter(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                              color: AppColors.primary,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Төлбөрийн хэрэгсэл',
                          style: GoogleFonts.inter(
                              color: AppColors.textSecondary)),
                      Text(_paymentMethod,
                          style: GoogleFonts.inter(
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            ElevatedButton.icon(
              onPressed: _isProcessing ? null : _pay,
              icon: _isProcessing
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2),
                    )
                  : const Icon(Icons.lock_rounded, size: 18),
              label: Text(
                  _isProcessing ? 'Боловсруулж байна...' : 'Төлбөр баталгаажуулах'),
            ),
            const SizedBox(height: 12),
            Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.security_rounded,
                      size: 14, color: AppColors.textSecondary),
                  const SizedBox(width: 4),
                  Text('SSL шифрлэлтээр хамгаалагдсан',
                      style: GoogleFonts.inter(
                          color: AppColors.textSecondary, fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) => Text(
        text,
        style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary),
      );
}

class _PayMethod {
  final String name;
  final IconData icon;
  final Color color;
  const _PayMethod(this.name, this.icon, this.color);
}

class _PayMethodTile extends StatelessWidget {
  final _PayMethod method;
  final bool selected;
  final VoidCallback onTap;

  const _PayMethodTile({
    required this.method,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected ? AppColors.violet10 : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? AppColors.primary : Colors.transparent,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: method.color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(method.icon, color: method.color, size: 20),
            ),
            const SizedBox(width: 14),
            Text(method.name,
                style: GoogleFonts.inter(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary)),
            const Spacer(),
            if (selected)
              Container(
                width: 22,
                height: 22,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_rounded,
                    color: Colors.white, size: 14),
              )
            else
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.border, width: 2),
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
