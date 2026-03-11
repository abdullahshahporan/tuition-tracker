import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/student.dart';
import '../providers/student_provider.dart';
import '../providers/locale_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/manage_notes_dialog.dart';

class StudentDetailScreen extends StatefulWidget {
  final Student student;

  const StudentDetailScreen({super.key, required this.student});

  @override
  State<StudentDetailScreen> createState() => _StudentDetailScreenState();
}

class _StudentDetailScreenState extends State<StudentDetailScreen> {
  late Student _student;

  @override
  void initState() {
    super.initState();
    _student = widget.student;
  }

  void _reload() {
    final updated = context.read<StudentProvider>().students.firstWhere(
          (s) => s.id == _student.id,
          orElse: () => _student,
        );
    setState(() => _student = updated);
  }

  Future<void> _makeCall() async {
    if (_student.contactNo.isEmpty) return;
    try {
      await launchUrl(Uri(scheme: 'tel', path: _student.contactNo),
          mode: LaunchMode.externalApplication);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not make call: $e'), backgroundColor: const Color(0xFFDC2626)),
        );
      }
    }
  }

  Future<void> _sendMessage() async {
    if (_student.contactNo.isEmpty) return;
    try {
      await launchUrl(Uri(scheme: 'sms', path: _student.contactNo),
          mode: LaunchMode.externalApplication);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not open messages: $e'), backgroundColor: const Color(0xFFDC2626)),
        );
      }
    }
  }

  void _showNotes() {
    showDialog(
      context: context,
      builder: (_) => ManageNotesDialog(student: _student),
    ).then((_) => _reload());
  }

  Future<void> _markClass(int classIndex) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      builder: (context, child) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: isDark
                      ? ThemeProvider.primaryDark
                      : ThemeProvider.primaryLight,
                ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      final dateStr = DateFormat('yyyy-MM-dd').format(picked);
      if (!mounted) return;
      await context.read<StudentProvider>().addAttendance(_student, dateStr);
      _reload();
    }
  }

  Future<void> _removeClass(int classIndex) async {
    if (classIndex >= _student.attendanceDates.length) return;
    final date = _student.attendanceDates[classIndex];
    final l10n = context.read<LocaleProvider>().l10n;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(l10n.get('remove_attendance')),
        content: Text(l10n.get('confirm_remove_attendance')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.get('cancel')),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
            ),
            child: Text(l10n.get('remove')),
          ),
        ],
      ),
    );

    if (confirm == true) {
      if (!mounted) return;
      await context.read<StudentProvider>().removeAttendance(_student, date);
      _reload();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = context.watch<LocaleProvider>().l10n;
    final attended = _student.attendanceDates.length;
    final total = _student.noOfClasses;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF000000) : const Color(0xFFFAFAF9),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
        slivers: [
          // ── Google Contacts style header ──
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            elevation: 0,
            backgroundColor: isDark ? const Color(0xFF121212) : Colors.white,
            leading: IconButton(
              icon: Icon(Icons.arrow_back,
                  color: isDark ? Colors.white : const Color(0xFF1C1917)),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: isDark
                        ? const [Color(0xFF121212), Color(0xFF000000)]
                        : const [Color(0xFFF5F5F4), Color(0xFFFAFAF9)],
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 40),
                      // Round avatar
                      Hero(
                        tag: 'student_avatar_${_student.id}',
                        child: Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: isDark
                                  ? ThemeProvider.primaryGradientDark
                                  : ThemeProvider.primaryGradientLight,
                            ),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: ThemeProvider.primaryLight.withValues(alpha: 0.3),
                                blurRadius: 20,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Center(
                            child: Text(
                              _student.name[0].toUpperCase(),
                              style: const TextStyle(
                                fontSize: 44,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _student.name,
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : const Color(0xFF1C1917),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _student.contactNo.isEmpty
                            ? l10n.get('no_contact')
                            : _student.contactNo,
                        style: TextStyle(
                          fontSize: 15,
                          color: isDark
                              ? const Color(0xFFA8A29E)
                              : const Color(0xFF78716C),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Action Buttons Row (Call, Message, Notes) ──
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildActionButton(
                          icon: Icons.call,
                          label: l10n.get('call'),
                          color: const Color(0xFF10B981),
                          onTap: _student.contactNo.isNotEmpty ? _makeCall : null,
                          isDark: isDark,
                        ),
                        _buildActionButton(
                          icon: Icons.message,
                          label: l10n.get('message'),
                          color: const Color(0xFF3B82F6),
                          onTap: _student.contactNo.isNotEmpty ? _sendMessage : null,
                          isDark: isDark,
                        ),
                        _buildActionButton(
                          icon: Icons.note_alt,
                          label: l10n.get('notes'),
                          color: ThemeProvider.secondaryLight,
                          onTap: _showNotes,
                          isDark: isDark,
                          badge: _student.notes.where((n) => !n.isCompleted).length,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 8),

                  // ── Stats Row ──
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isDark
                            ? ThemeProvider.headerGradientDark
                            : ThemeProvider.primaryGradientLight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: ThemeProvider.primaryLight.withValues(alpha: 0.25),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatItem(l10n.get('total'), total.toString()),
                        Container(width: 1, height: 40, color: Colors.white24),
                        _buildStatItem(l10n.get('attended'), attended.toString()),
                        Container(width: 1, height: 40, color: Colors.white24),
                        _buildStatItem(
                            l10n.get('remaining'), '${total - attended}'),
                        Container(width: 1, height: 40, color: Colors.white24),
                        _buildStatItem(l10n.get('salary'),
                            '৳${NumberFormat('#,##,###').format(_student.salary)}'),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // ── Class List Section ──
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: ThemeProvider.primaryLight.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(Icons.class_rounded,
                            color: isDark
                                ? ThemeProvider.primaryDark
                                : ThemeProvider.primaryLight,
                            size: 22),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        l10n.get('class_list'),
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : const Color(0xFF1C1917),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Class boxes
                  ...List.generate(total, (i) {
                    final isDone = i < attended;
                    final dateStr = isDone ? _student.attendanceDates[i] : null;
                    String? formattedDate;
                    if (dateStr != null) {
                      try {
                        formattedDate = DateFormat('MMM d, yyyy')
                            .format(DateTime.parse(dateStr));
                      } catch (_) {
                        formattedDate = dateStr;
                      }
                    }

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Container(
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF121212) : Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: isDone
                              ? Border.all(
                                  color: const Color(0xFF10B981), width: 1.5)
                              : null,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 4),
                          leading: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: isDone
                                    ? const [Color(0xFF10B981), Color(0xFF059669)]
                                    : isDark
                                        ? const [Color(0xFF1A1A1A), Color(0xFF2A2A2A)]
                                        : const [Color(0xFFE7E5E4), Color(0xFFD6D3D1)],
                              ),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Center(
                              child: Text(
                                '${i + 1}',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: isDone
                                      ? Colors.white
                                      : isDark
                                          ? const Color(0xFFA8A29E)
                                          : const Color(0xFF78716C),
                                ),
                              ),
                            ),
                          ),
                          title: Text(
                            '${l10n.get('classes')} ${i + 1}',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: isDark ? Colors.white : const Color(0xFF1C1917),
                            ),
                          ),
                          subtitle: formattedDate != null
                              ? Text(
                                  formattedDate,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: isDark
                                        ? const Color(0xFFA8A29E)
                                        : const Color(0xFF78716C),
                                  ),
                                )
                              : null,
                          trailing: isDone
                              ? InkWell(
                                  onTap: () => _removeClass(i),
                                  borderRadius: BorderRadius.circular(20),
                                  child: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF10B981)
                                          .withValues(alpha: 0.12),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.check,
                                        color: Color(0xFF10B981), size: 24),
                                  ),
                                )
                              : InkWell(
                                  onTap: () => _markClass(i),
                                  borderRadius: BorderRadius.circular(20),
                                  child: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: (isDark
                                              ? const Color(0xFF2A2A2A)
                                              : const Color(0xFFD6D3D1))
                                          .withValues(alpha: 0.3),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(Icons.calendar_today,
                                        color: isDark
                                            ? const Color(0xFFA8A29E)
                                            : const Color(0xFF78716C),
                                        size: 20),
                                  ),
                                ),
                        ),
                      ),
                    );
                  }),

                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback? onTap,
    required bool isDark,
    int badge = 0,
  }) {
    final disabled = onTap == null;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Opacity(
        opacity: disabled ? 0.4 : 1.0,
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: isDark ? 0.2 : 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 26),
                ),
                if (badge > 0)
                  Positioned(
                    right: -4,
                    top: -4,
                    child: Container(
                      padding: const EdgeInsets.all(5),
                      decoration: const BoxDecoration(
                        color: Color(0xFFDC2626),
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '$badge',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isDark ? const Color(0xFFA8A29E) : const Color(0xFF78716C),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: Colors.white70),
        ),
      ],
    );
  }
}
