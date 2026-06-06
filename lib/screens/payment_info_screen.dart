import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/student_provider.dart';
import '../providers/locale_provider.dart';
import '../providers/theme_provider.dart';

class PaymentInfoScreen extends StatefulWidget {
  const PaymentInfoScreen({super.key});

  @override
  State<PaymentInfoScreen> createState() => _PaymentInfoScreenState();
}

class _PaymentInfoScreenState extends State<PaymentInfoScreen> {
  late int _selectedMonth;
  late int _selectedYear;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedMonth = now.month;
    _selectedYear = now.year;
    Future.microtask(() {
      if (!mounted) return;
      context.read<StudentProvider>().loadStudents();
    });
  }

  String _monthName(int month) {
    return DateFormat('MMMM').format(DateTime(2000, month));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = context.watch<LocaleProvider>().l10n;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? const [Color(0xFF000000), Color(0xFF000000)]
                : const [Color(0xFFFAFAF9), Color(0xFFF5F5F4)],
          ),
        ),
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics()),
          slivers: [
            // ── Header ──
            SliverAppBar(
              expandedHeight: 140,
              floating: false,
              pinned: true,
              elevation: 0,
              backgroundColor: Colors.transparent,
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: isDark
                          ? const [
                              Color(0xFF78350F),
                              Color(0xFF92400E),
                              Color(0xFF78350F)
                            ]
                          : const [
                              Color(0xFFD97706),
                              Color(0xFFF59E0B),
                              Color(0xFFD97706)
                            ],
                    ),
                  ),
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Icon(
                                    Icons.account_balance_wallet_rounded,
                                    color: Colors.white,
                                    size: 32),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      l10n.get('payment_info'),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 28,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: -0.5,
                                      ),
                                    ),
                                    Text(
                                      l10n.get('payment_status'),
                                      style: const TextStyle(
                                          color: Colors.white70, fontSize: 14),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // ── Content ──
            SliverToBoxAdapter(
              child: Consumer<StudentProvider>(
                builder: (context, provider, _) {
                  final students = provider.students;
                  final paidCount =
                      provider.paidStudentsCount(_selectedYear, _selectedMonth);
                  final totalSalary = provider.totalSalary;

                  // Calculate collected and remaining salary
                  double collectedSalary = 0;
                  for (final s in students) {
                    if (provider.isStudentPaid(s.id, _selectedYear, _selectedMonth)) {
                      collectedSalary += s.salary;
                    }
                  }
                  final remainingSalary = totalSalary - collectedSalary;
                  final paymentProgress = students.isNotEmpty
                      ? paidCount / students.length
                      : 0.0;

                  return Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        // Month/Year Selector
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF141414)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black
                                    .withValues(alpha: isDark ? 0.3 : 0.06),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              IconButton(
                                icon: Icon(Icons.chevron_left_rounded,
                                    color: isDark ? Colors.white : const Color(0xFF1C1917)),
                                onPressed: () {
                                  HapticFeedback.selectionClick();
                                  setState(() {
                                    if (_selectedMonth == 1) {
                                      _selectedMonth = 12;
                                      _selectedYear--;
                                    } else {
                                      _selectedMonth--;
                                    }
                                  });
                                },
                              ),
                              Expanded(
                                child: Center(
                                  child: Text(
                                    '${_monthName(_selectedMonth)} $_selectedYear',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: isDark
                                          ? Colors.white
                                          : const Color(0xFF1C1917),
                                    ),
                                  ),
                                ),
                              ),
                              IconButton(
                                icon: Icon(Icons.chevron_right_rounded,
                                    color: isDark ? Colors.white : const Color(0xFF1C1917)),
                                onPressed: () {
                                  HapticFeedback.selectionClick();
                                  setState(() {
                                    if (_selectedMonth == 12) {
                                      _selectedMonth = 1;
                                      _selectedYear++;
                                    } else {
                                      _selectedMonth++;
                                    }
                                  });
                                },
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Summary Card with progress ring
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: isDark
                                  ? const [Color(0xFF78350F), Color(0xFF92400E)]
                                  : const [Color(0xFFD97706), Color(0xFFF59E0B)],
                            ),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFFD97706).withValues(alpha: isDark ? 0.15 : 0.3),
                                blurRadius: 20,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              // Progress ring
                              SizedBox(
                                width: 70,
                                height: 70,
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    SizedBox(
                                      width: 70,
                                      height: 70,
                                      child: CircularProgressIndicator(
                                        value: paymentProgress.clamp(0.0, 1.0),
                                        strokeWidth: 5,
                                        backgroundColor: Colors.white.withValues(alpha: 0.2),
                                        valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                                        strokeCap: StrokeCap.round,
                                      ),
                                    ),
                                    Text(
                                      '$paidCount/${students.length}',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),
                              // Salary breakdown
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceAround,
                                children: [
                                  _buildSummaryItem(
                                    l10n.get('total_salary'),
                                    '৳${NumberFormat('#,##,###').format(totalSalary)}',
                                    Icons.currency_exchange_rounded,
                                  ),
                                  Container(
                                    width: 1,
                                    height: 50,
                                    color: Colors.white.withValues(alpha: 0.3),
                                  ),
                                  _buildSummaryItem(
                                    l10n.get('collected'),
                                    '৳${NumberFormat('#,##,###').format(collectedSalary)}',
                                    Icons.check_circle_rounded,
                                  ),
                                  Container(
                                    width: 1,
                                    height: 50,
                                    color: Colors.white.withValues(alpha: 0.3),
                                  ),
                                  _buildSummaryItem(
                                    l10n.get('unpaid_amount'),
                                    '৳${NumberFormat('#,##,###').format(remainingSalary)}',
                                    Icons.pending_rounded,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Student Payment List
                        if (students.isEmpty)
                          Padding(
                            padding: const EdgeInsets.all(40),
                            child: Column(
                              children: [
                                Icon(Icons.person_off_rounded,
                                    size: 64,
                                    color: isDark
                                        ? const Color(0xFF2A2A2A)
                                        : const Color(0xFFD6D3D1)),
                                const SizedBox(height: 16),
                                Text(
                                  l10n.get('no_students_yet'),
                                  style: TextStyle(
                                    fontSize: 18,
                                    color: isDark
                                        ? const Color(0xFFA8A29E)
                                        : const Color(0xFF78716C),
                                  ),
                                ),
                              ],
                            ),
                          )
                        else
                          ...students.asMap().entries.map((entry) {
                            final index = entry.key;
                            final student = entry.value;
                            final isPaid = provider.isStudentPaid(
                                student.id, _selectedYear, _selectedMonth);
                            return TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0.0, end: 1.0),
                              duration: Duration(
                                  milliseconds:
                                      300 + (index * 60).clamp(0, 400).toInt()),
                              curve: Curves.easeOutCubic,
                              builder: (context, value, child) {
                                return Transform.translate(
                                  offset: Offset(0, 20 * (1 - value)),
                                  child:
                                      Opacity(opacity: value, child: child),
                                );
                              },
                              child: Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? const Color(0xFF141414)
                                      : Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: isPaid
                                      ? Border.all(
                                          color: const Color(0xFF10B981),
                                          width: 2)
                                      : null,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black
                                          .withValues(alpha: isDark ? 0.3 : 0.05),
                                      blurRadius: 8,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: ListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 8),
                                  leading: Container(
                                    width: 50,
                                    height: 50,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: isPaid
                                            ? const [
                                                Color(0xFF10B981),
                                                Color(0xFF059669)
                                              ]
                                            : isDark
                                                ? ThemeProvider
                                                    .primaryGradientDark
                                                : ThemeProvider
                                                    .primaryGradientLight,
                                      ),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Center(
                                      child: Text(
                                        student.initial,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                  title: Text(
                                    student.name,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: isDark
                                          ? Colors.white
                                          : const Color(0xFF1C1917),
                                    ),
                                  ),
                                  subtitle: Row(
                                    children: [
                                      Text(
                                        '৳${NumberFormat('#,##,###').format(student.salary)}',
                                        style: TextStyle(
                                          color: isDark
                                              ? ThemeProvider.secondaryDark
                                              : ThemeProvider.secondaryLight,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      if (isPaid)
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFF10B981).withValues(alpha: 0.15),
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                          child: Text(
                                            l10n.get('paid'),
                                            style: const TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              color: Color(0xFF10B981),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  trailing: Transform.scale(
                                    scale: 1.3,
                                    child: Checkbox(
                                      value: isPaid,
                                      onChanged: (_) {
                                        HapticFeedback.lightImpact();
                                        provider.togglePayment(student.id,
                                            _selectedYear, _selectedMonth);
                                      },
                                      activeColor: const Color(0xFF10B981),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            );
                          }),

                        const SizedBox(height: 100),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 22),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: Colors.white70),
        ),
      ],
    );
  }
}
