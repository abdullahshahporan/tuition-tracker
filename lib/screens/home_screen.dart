import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/student_provider.dart';
import '../providers/locale_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/student_list_item.dart';
import '../widgets/add_student_dialog.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _staggerController;
  final _searchController = TextEditingController();
  String _searchQuery = '';
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _staggerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    Future.microtask(() {
      if (!mounted) return;
      context.read<StudentProvider>().loadStudents();
      _staggerController.forward();
    });
  }

  @override
  void dispose() {
    _staggerController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  String _getGreeting(String locale) {
    final hour = DateTime.now().hour;
    final l10n = context.read<LocaleProvider>().l10n;
    if (hour < 12) return l10n.get('good_morning');
    if (hour < 17) return l10n.get('good_afternoon');
    return l10n.get('good_evening');
  }

  void _showAddStudentDialog() {
    HapticFeedback.mediumImpact();
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Add Student',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 400),
      pageBuilder: (_, __, ___) => const AddStudentDialog(),
      transitionBuilder: (_, anim, __, child) {
        final curvedAnim =
            CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
        return SlideTransition(
          position: Tween(
            begin: const Offset(0, 0.3),
            end: Offset.zero,
          ).animate(curvedAnim),
          child: FadeTransition(opacity: curvedAnim, child: child),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = context.watch<LocaleProvider>().l10n;
    final locale = context.watch<LocaleProvider>().locale;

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
            parent: AlwaysScrollableScrollPhysics(),
          ),
          slivers: [
            // ── App Bar ──
            SliverAppBar(
              expandedHeight: _isSearching ? 140 : 160,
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
                          ? ThemeProvider.headerGradientDark
                          : ThemeProvider.headerGradientLight,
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
                                child: const Icon(Icons.school_rounded,
                                    color: Colors.white, size: 32),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _getGreeting(locale),
                                      style: TextStyle(
                                        color: Colors.white.withValues(alpha: 0.8),
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      l10n.get('my_students'),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 28,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: -0.5,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              // Search toggle button
                              IconButton(
                                icon: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 200),
                                  child: Icon(
                                    _isSearching ? Icons.close : Icons.search_rounded,
                                    key: ValueKey(_isSearching),
                                    color: Colors.white,
                                    size: 26,
                                  ),
                                ),
                                onPressed: () {
                                  HapticFeedback.lightImpact();
                                  setState(() {
                                    _isSearching = !_isSearching;
                                    if (!_isSearching) {
                                      _searchController.clear();
                                      _searchQuery = '';
                                    }
                                  });
                                },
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

            // ── Search Bar ──
            if (_isSearching)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.0, end: 1.0),
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOutCubic,
                    builder: (context, value, child) {
                      return Transform.translate(
                        offset: Offset(0, -10 * (1 - value)),
                        child: Opacity(opacity: value, child: child),
                      );
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF141414) : Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.06),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: TextField(
                        controller: _searchController,
                        autofocus: true,
                        onChanged: (v) => setState(() => _searchQuery = v.toLowerCase()),
                        style: TextStyle(
                          color: isDark ? Colors.white : const Color(0xFF1C1917),
                        ),
                        decoration: InputDecoration(
                          hintText: l10n.get('search_students'),
                          hintStyle: TextStyle(
                            color: isDark
                                ? const Color(0xFF78716C)
                                : const Color(0xFFA8A29E),
                          ),
                          prefixIcon: Icon(
                            Icons.search_rounded,
                            color: isDark
                                ? ThemeProvider.primaryDark
                                : ThemeProvider.primaryLight,
                          ),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 14),
                        ),
                      ),
                    ),
                  ),
                ),
              ),

            // ── Content ──
            Consumer<StudentProvider>(
              builder: (context, provider, _) {
                if (provider.isLoading) {
                  return SliverFillRemaining(
                    child: Center(
                      child: CircularProgressIndicator(
                        color: isDark
                            ? ThemeProvider.primaryDark
                            : ThemeProvider.primaryLight,
                      ),
                    ),
                  );
                }

                if (provider.students.isEmpty) {
                  return SliverFillRemaining(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(40),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: isDark
                                    ? ThemeProvider.primaryGradientDark
                                    : ThemeProvider.primaryGradientLight,
                              ),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: ThemeProvider.primaryLight
                                      .withValues(alpha: 0.3),
                                  blurRadius: 30,
                                  offset: const Offset(0, 15),
                                ),
                              ],
                            ),
                            child: const Icon(Icons.person_add_alt_1,
                                size: 60, color: Colors.white),
                          ),
                          const SizedBox(height: 32),
                          Text(
                            l10n.get('no_students_yet'),
                            style: TextStyle(
                              fontSize: 26,
                              color: isDark
                                  ? Colors.white
                                  : const Color(0xFF1C1917),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            l10n.get('add_first_student'),
                            style: TextStyle(
                              fontSize: 16,
                              color: isDark
                                  ? const Color(0xFFA8A29E)
                                  : const Color(0xFF78716C),
                            ),
                          ),
                          const SizedBox(height: 32),
                          ElevatedButton.icon(
                            onPressed: _showAddStudentDialog,
                            icon: const Icon(Icons.add),
                            label: Text(l10n.get('add_student')),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isDark
                                  ? ThemeProvider.primaryDark
                                  : ThemeProvider.primaryLight,
                              foregroundColor:
                                  isDark ? const Color(0xFF042F2E) : Colors.white,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 32, vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                // Filter students by search query
                final filteredStudents = _searchQuery.isEmpty
                    ? provider.students
                    : provider.students
                        .where((s) => s.name.toLowerCase().contains(_searchQuery))
                        .toList();

                if (filteredStudents.isEmpty && _searchQuery.isNotEmpty) {
                  return SliverFillRemaining(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.search_off_rounded,
                            size: 64,
                            color: isDark
                                ? const Color(0xFF2A2A2A)
                                : const Color(0xFFD6D3D1),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            l10n.get('no_results'),
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: isDark
                                  ? const Color(0xFFA8A29E)
                                  : const Color(0xFF78716C),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '"$_searchQuery"',
                            style: TextStyle(
                              fontSize: 14,
                              color: isDark
                                  ? const Color(0xFF78716C)
                                  : const Color(0xFFA8A29E),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return SliverList(
                  delegate: SliverChildListDelegate([
                    // Stats Card
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0.0, end: 1.0),
                        duration: const Duration(milliseconds: 700),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, child) {
                          return Transform.translate(
                            offset: Offset(0, 30 * (1 - value)),
                            child: Opacity(opacity: value, child: child),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: isDark
                                  ? ThemeProvider.headerGradientDark
                                  : ThemeProvider.primaryGradientLight,
                            ),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: ThemeProvider.primaryLight
                                    .withValues(alpha: isDark ? 0.15 : 0.3),
                                blurRadius: 20,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _buildStat(
                                l10n.get('students'),
                                provider.students.length.toString(),
                                Icons.people_rounded,
                              ),
                              Container(
                                width: 1,
                                height: 50,
                                color: Colors.white.withValues(alpha: 0.3),
                              ),
                              _buildStat(
                                l10n.get('notes'),
                                provider.students
                                    .fold<int>(
                                        0,
                                        (s, st) =>
                                            s +
                                            st.notes
                                                .where((n) => !n.isCompleted)
                                                .length)
                                    .toString(),
                                Icons.note_alt_rounded,
                              ),
                              Container(
                                width: 1,
                                height: 50,
                                color: Colors.white.withValues(alpha: 0.3),
                              ),
                              _buildStat(
                                l10n.get('classes'),
                                provider.students
                                    .fold<int>(
                                        0,
                                        (s, st) =>
                                            s + st.attendanceDates.length)
                                    .toString(),
                                Icons.check_circle_rounded,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // Student list with staggered animation
                    ...filteredStudents.asMap().entries.map((entry) {
                      final index = entry.key;
                      final student = entry.value;
                      return TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0.0, end: 1.0),
                        duration: Duration(
                            milliseconds:
                                400 + (index * 80).clamp(0, 600).toInt()),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, child) {
                          return Transform.translate(
                            offset: Offset(0, 30 * (1 - value)),
                            child: Opacity(opacity: value, child: child),
                          );
                        },
                        child: StudentListItem(student: student),
                      );
                    }),

                    const SizedBox(height: 100),
                  ]),
                );
              },
            ),
          ],
        ),
      ),
      floatingActionButton: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0.0, end: 1.0),
        duration: const Duration(milliseconds: 600),
        curve: Curves.elasticOut,
        builder: (context, value, child) {
          return Transform.scale(scale: value, child: child);
        },
        child: FloatingActionButton.extended(
          onPressed: _showAddStudentDialog,
          tooltip: l10n.get('add_student'),
          elevation: 6,
          icon: const Icon(Icons.add_rounded, size: 24),
          label: Text(
            l10n.get('add_student'),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }

  Widget _buildStat(String label, String value, IconData icon) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: Colors.white, size: 24),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.white70),
        ),
      ],
    );
  }
}
