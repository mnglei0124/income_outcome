import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../../core/theme.dart';
import '../../providers/transaction_provider.dart';
import '../../models/transaction_model.dart';

class AddExpenseScreen extends StatefulWidget {
  final String type; // 'expense' | 'income'
  const AddExpenseScreen({super.key, required this.type});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  String _amount = '0';
  DateTime _selectedDate = DateTime.now();
  String _selectedCategory = 'Хоол';
  bool _isSaving = false;

  final _expenseCategories = [
    _Category('Хоол', Icons.restaurant_rounded, const Color(0xFFFCAC12)),
    _Category('Тээвэр', Icons.directions_car_rounded, const Color(0xFF7F3DFF)),
    _Category('Дэлгүүр', Icons.shopping_bag_rounded, const Color(0xFFFF8E8E)),
    _Category('Эрүүл мэнд', Icons.favorite_rounded, const Color(0xFFFD3C4A)),
    _Category('Боловсрол', Icons.school_rounded, const Color(0xFF00A86B)),
    _Category('Тоглоом', Icons.sports_esports_rounded, const Color(0xFF0077FF)),
    _Category('Бусад', Icons.more_horiz_rounded, const Color(0xFF91919F)),
  ];

  final _incomeCategories = [
    _Category('Цалин', Icons.work_rounded, const Color(0xFF00A86B)),
    _Category('Бизнес', Icons.store_rounded, const Color(0xFF7F3DFF)),
    _Category('Хөрөнгө оруулалт', Icons.trending_up_rounded, const Color(0xFFFCAC12)),
    _Category('Тэтгэвэр', Icons.savings_rounded, const Color(0xFF0077FF)),
    _Category('Бусад', Icons.more_horiz_rounded, const Color(0xFF91919F)),
  ];

  bool get isExpense => widget.type == 'expense';

  List<_Category> get categories =>
      isExpense ? _expenseCategories : _incomeCategories;

  void _pressKey(String key) {
    setState(() {
      if (key == 'DEL') {
        if (_amount.length > 1) {
          _amount = _amount.substring(0, _amount.length - 1);
        } else {
          _amount = '0';
        }
      } else if (key == '.') {
        if (!_amount.contains('.')) _amount += '.';
      } else {
        if (_amount == '0') {
          _amount = key;
        } else {
          if (_amount.contains('.')) {
            final parts = _amount.split('.');
            if (parts[1].length < 2) _amount += key;
          } else {
            _amount += key;
          }
        }
      }
    });
  }

  Future<void> _save() async {
    final amt = double.tryParse(_amount);
    if (amt == null || amt <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Дүнгээ оруулна уу')),
      );
      return;
    }
    if (_titleCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Гүйлгээний нэрийг оруулна уу')),
      );
      return;
    }

    setState(() => _isSaving = true);

    final txn = TransactionModel(
      id: const Uuid().v4(),
      title: _titleCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      amount: amt,
      type: widget.type,
      category: _selectedCategory,
      date: _selectedDate,
    );

    await context.read<TransactionProvider>().addTransaction(txn);
    if (!mounted) return;
    setState(() => _isSaving = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
            isExpense ? 'Зарлага нэмэгдлээ!' : 'Орлого нэмэгдлээ!'),
        backgroundColor: isExpense ? AppColors.expense : AppColors.income,
      ),
    );
    context.go('/home');
  }

  @override
  void initState() {
    super.initState();
    _selectedCategory = categories.first.name;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = isExpense ? AppColors.expense : AppColors.income;
    final bgColor = isExpense
        ? const Color(0xFFFD3C4A)
        : const Color(0xFF00A86B);
    final fmt = NumberFormat('#,###.##', 'en_US');
    final formattedAmt =
        double.tryParse(_amount) != null ? fmt.format(double.parse(_amount)) : _amount;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // Header
          Container(
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: const BorderRadius.only(
                bottomLeft: Radius.circular(32),
                bottomRight: Radius.circular(32),
              ),
            ),
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 12,
              bottom: 28,
              left: 24,
              right: 24,
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => context.go('/home'),
                      child: const Icon(Icons.arrow_back_rounded,
                          color: Colors.white),
                    ),
                    const Spacer(),
                    Text(
                      isExpense ? 'Зарлага нэмэх' : 'Орлого нэмэх',
                      style: GoogleFonts.inter(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700),
                    ),
                    const Spacer(),
                    const SizedBox(width: 24),
                  ],
                ),
                const SizedBox(height: 28),
                Text('Дүн',
                    style: GoogleFonts.inter(
                        color: Colors.white70, fontSize: 14)),
                const SizedBox(height: 8),
                Text(
                  '₮$formattedAmt',
                  style: GoogleFonts.inter(
                    color: Colors.white,
                    fontSize: 48,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  DateFormat('yyyy.MM.dd (EEE)', 'en_US')
                      .format(_selectedDate),
                  style: GoogleFonts.inter(
                      color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Description
                  TextFormField(
                    controller: _titleCtrl,
                    decoration: InputDecoration(
                      hintText: 'Гүйлгээний нэр',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      prefixIcon: Icon(Icons.edit_outlined, color: color),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _descCtrl,
                    decoration: InputDecoration(
                      hintText: 'Тайлбар (заавал биш)',
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      prefixIcon: Icon(Icons.notes_rounded, color: color),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Category selector
                  Text('Ангилал',
                      style: GoogleFonts.inter(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary)),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 80,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: categories.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 10),
                      itemBuilder: (_, i) {
                        final cat = categories[i];
                        final selected = cat.name == _selectedCategory;
                        return GestureDetector(
                          onTap: () =>
                              setState(() => _selectedCategory = cat.name),
                          child: Column(
                            children: [
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                width: 52,
                                height: 52,
                                decoration: BoxDecoration(
                                  color: selected
                                      ? cat.color
                                      : cat.color.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(14),
                                  border: selected
                                      ? Border.all(
                                          color: cat.color, width: 2)
                                      : null,
                                ),
                                child: Icon(cat.icon,
                                    color: selected
                                        ? Colors.white
                                        : cat.color,
                                    size: 24),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                cat.name,
                                style: GoogleFonts.inter(
                                  fontSize: 11,
                                  color: selected
                                      ? cat.color
                                      : AppColors.textSecondary,
                                  fontWeight: selected
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Date picker
                  GestureDetector(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _selectedDate,
                        firstDate: DateTime(2020),
                        lastDate: DateTime.now(),
                        builder: (ctx, child) => Theme(
                          data: Theme.of(ctx).copyWith(
                            colorScheme: ColorScheme.light(
                                primary: color),
                          ),
                          child: child!,
                        ),
                      );
                      if (picked != null) {
                        setState(() => _selectedDate = picked);
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.calendar_today_rounded, color: color),
                          const SizedBox(width: 12),
                          Text(
                            DateFormat('yyyy.MM.dd (EEEE)', 'en_US')
                                .format(_selectedDate),
                            style: GoogleFonts.inter(
                                fontWeight: FontWeight.w500,
                                color: AppColors.textPrimary),
                          ),
                          const Spacer(),
                          const Icon(Icons.arrow_forward_ios_rounded,
                              size: 14, color: AppColors.textSecondary),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Numeric Keypad
          Container(
            color: Colors.white,
            padding:
                const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: Column(
              children: [
                _buildKeyRow(['1', '2', '3']),
                const SizedBox(height: 8),
                _buildKeyRow(['4', '5', '6']),
                const SizedBox(height: 8),
                _buildKeyRow(['7', '8', '9']),
                const SizedBox(height: 8),
                _buildKeyRow(['.', '0', 'DEL']),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: color,
                    ),
                    child: _isSaving
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2),
                          )
                        : Text(
                            isExpense ? 'Зарлага хадгалах' : 'Орлого хадгалах',
                          ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKeyRow(List<String> keys) {
    return Row(
      children: keys.map((k) {
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: GestureDetector(
              onTap: () => _pressKey(k),
              child: Container(
                height: 52,
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                  child: k == 'DEL'
                      ? const Icon(Icons.backspace_outlined,
                          color: AppColors.textPrimary, size: 22)
                      : Text(k,
                          style: GoogleFonts.inter(
                            fontSize: 22,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          )),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _Category {
  final String name;
  final IconData icon;
  final Color color;
  const _Category(this.name, this.icon, this.color);
}
