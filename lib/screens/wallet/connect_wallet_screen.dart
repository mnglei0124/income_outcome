import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme.dart';

class ConnectWalletScreen extends StatefulWidget {
  const ConnectWalletScreen({super.key});

  @override
  State<ConnectWalletScreen> createState() => _ConnectWalletScreenState();
}

class _ConnectWalletScreenState extends State<ConnectWalletScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Түрүүвч холбох'),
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
            Tab(text: 'Карт нэмэх'),
            Tab(text: 'Банк холбох'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: const [
          _AddCardTab(),
          _BankLinkTab(),
        ],
      ),
    );
  }
}

// ─── Add Card Tab ─────────────────────────────────────────────────────────────

class _AddCardTab extends StatefulWidget {
  const _AddCardTab();

  @override
  State<_AddCardTab> createState() => _AddCardTabState();
}

class _AddCardTabState extends State<_AddCardTab> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _numberCtrl = TextEditingController();
  final _expiryCtrl = TextEditingController();
  final _cvvCtrl = TextEditingController();
  bool _isSaving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _numberCtrl.dispose();
    _expiryCtrl.dispose();
    _cvvCtrl.dispose();
    super.dispose();
  }

  String _formatCardNumber(String val) {
    val = val.replaceAll(' ', '');
    final buffer = StringBuffer();
    for (int i = 0; i < val.length; i++) {
      if (i > 0 && i % 4 == 0) buffer.write(' ');
      buffer.write(val[i]);
    }
    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            // Visual card preview
            Container(
              width: double.infinity,
              height: 200,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF7F3DFF), Color(0xFF4B0FD4)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.4),
                    blurRadius: 24,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('MoneyWise',
                          style: GoogleFonts.inter(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 16)),
                      const Icon(Icons.credit_card, color: Colors.white70),
                    ],
                  ),
                  const Spacer(),
                  ValueListenableBuilder(
                    valueListenable: _numberCtrl,
                    builder: (_, val, _) {
                      final n = val.text.isEmpty
                          ? '**** **** **** ****'
                          : _formatCardNumber(val.text)
                              .padRight(19, '*')
                              .substring(0, 19);
                      return Text(
                        n,
                        style: GoogleFonts.inter(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 2,
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('КАРТ ЭЗЭМШИГЧ',
                              style: GoogleFonts.inter(
                                  color: Colors.white54, fontSize: 10)),
                          ValueListenableBuilder(
                            valueListenable: _nameCtrl,
                            builder: (_, val, _) => Text(
                              val.text.isEmpty ? 'ТАНЫ НЭР' : val.text.toUpperCase(),
                              style: GoogleFonts.inter(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14),
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('ДУУСАХ ОГНОО',
                              style: GoogleFonts.inter(
                                  color: Colors.white54, fontSize: 10)),
                          ValueListenableBuilder(
                            valueListenable: _expiryCtrl,
                            builder: (_, val, _) => Text(
                              val.text.isEmpty ? 'MM/YY' : val.text,
                              style: GoogleFonts.inter(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            _buildLabel('Карт эзэмшигчийн нэр'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _nameCtrl,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                hintText: 'Жишээ: MUNKHBAYAR',
                prefixIcon: Icon(Icons.person_outline, color: AppColors.textSecondary),
              ),
              validator: (v) =>
                  v == null || v.isEmpty ? 'Нэрээ оруулна уу' : null,
            ),
            const SizedBox(height: 20),
            _buildLabel('Картын дугаар'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _numberCtrl,
              keyboardType: TextInputType.number,
              maxLength: 19,
              decoration: const InputDecoration(
                hintText: '0000 0000 0000 0000',
                prefixIcon: Icon(Icons.credit_card, color: AppColors.textSecondary),
                counterText: '',
              ),
              onChanged: (v) {
                final formatted = _formatCardNumber(v.replaceAll(' ', ''));
                _numberCtrl.value = TextEditingValue(
                  text: formatted,
                  selection: TextSelection.collapsed(offset: formatted.length),
                );
              },
              validator: (v) {
                final clean = v?.replaceAll(' ', '') ?? '';
                if (clean.length < 16) return 'Картын дугаар 16 оронтой байна';
                return null;
              },
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel('Дуусах огноо'),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _expiryCtrl,
                        keyboardType: TextInputType.number,
                        maxLength: 5,
                        decoration: const InputDecoration(
                          hintText: 'MM/YY',
                          counterText: '',
                        ),
                        onChanged: (v) {
                          if (v.length == 2 && !v.contains('/')) {
                            _expiryCtrl.text = '$v/';
                            _expiryCtrl.selection = TextSelection.collapsed(
                                offset: _expiryCtrl.text.length);
                          }
                        },
                        validator: (v) =>
                            v == null || v.length < 5 ? 'MM/YY' : null,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLabel('CVV'),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _cvvCtrl,
                        keyboardType: TextInputType.number,
                        maxLength: 3,
                        obscureText: true,
                        decoration: const InputDecoration(
                          hintText: '•••',
                          counterText: '',
                        ),
                        validator: (v) =>
                            v == null || v.length < 3 ? 'CVV буруу' : null,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _isSaving
                  ? null
                  : () async {
                      if (_formKey.currentState!.validate()) {
                        setState(() => _isSaving = true);
                        await Future.delayed(const Duration(seconds: 1));
                        setState(() => _isSaving = false);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Карт амжилттай нэмэгдлээ!'),
                              backgroundColor: AppColors.income,
                            ),
                          );
                          context.go('/wallet');
                        }
                      }
                    },
              child: _isSaving
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2),
                    )
                  : const Text('Карт хадгалах'),
            ),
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

// ─── Bank Link Tab ────────────────────────────────────────────────────────────

class _BankLinkTab extends StatelessWidget {
  const _BankLinkTab();

  @override
  Widget build(BuildContext context) {
    final banks = [
      _BankOption(
          name: 'Хаан банк',
          icon: Icons.account_balance_rounded,
          color: const Color(0xFF0066CC),
          subtitle: 'Шууд холболт'),
      _BankOption(
          name: 'Голомт банк',
          icon: Icons.account_balance_rounded,
          color: const Color(0xFF003580),
          subtitle: 'Шууд холболт'),
      _BankOption(
          name: 'Төрийн банк',
          icon: Icons.account_balance_rounded,
          color: const Color(0xFF00A650),
          subtitle: 'Шууд холболт'),
      _BankOption(
          name: 'Хас банк',
          icon: Icons.account_balance_rounded,
          color: const Color(0xFFD4001A),
          subtitle: 'Шууд холболт'),
      _BankOption(
          name: 'Капитрон банк',
          icon: Icons.account_balance_rounded,
          color: const Color(0xFF8B4513),
          subtitle: 'Шууд холболт'),
      _BankOption(
          name: 'PayPal',
          icon: Icons.payment_rounded,
          color: const Color(0xFF003087),
          subtitle: 'Олон улсын'),
    ];

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.violet10,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              const Icon(Icons.security_rounded, color: AppColors.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Таны банкны мэдээлэл аюулгүй байдлаар хадгалагдана',
                  style: GoogleFonts.inter(
                      color: AppColors.primary, fontSize: 13),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text('Банк сонгох',
            style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary)),
        const SizedBox(height: 16),
        ...banks.map((b) => _BankTile(bank: b)),
      ],
    );
  }
}

class _BankOption {
  final String name;
  final IconData icon;
  final Color color;
  final String subtitle;
  const _BankOption(
      {required this.name,
      required this.icon,
      required this.color,
      required this.subtitle});
}

class _BankTile extends StatelessWidget {
  final _BankOption bank;
  const _BankTile({required this.bank});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${bank.name} холбогдож байна...'),
              backgroundColor: AppColors.primary,
            ),
          );
        },
        leading: Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: bank.color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(bank.icon, color: bank.color, size: 24),
        ),
        title: Text(bank.name,
            style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
        subtitle: Text(bank.subtitle,
            style: GoogleFonts.inter(
                color: AppColors.textSecondary, fontSize: 13)),
        trailing: const Icon(Icons.arrow_forward_ios_rounded,
            size: 16, color: AppColors.textSecondary),
        tileColor: Colors.white,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
    );
  }
}
