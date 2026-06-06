import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/student.dart';
import '../providers/student_provider.dart';
import '../providers/locale_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/manage_notes_dialog.dart';
import '../widgets/add_student_dialog.dart';

class StudentDetailScreen extends StatefulWidget {
  final Student student;

  const StudentDetailScreen({super.key, required this.student});

  @override
  State<StudentDetailScreen> createState() => _StudentDetailScreenState();
}

class _StudentDetailScreenState extends State<StudentDetailScreen> {

  Student _getStudent(StudentProvider provider) {
    return provider.students.firstWhere(
      (s) => s.id == widget.student.id,
      orElse: () => widget.student,
    );
  }

  Future<void> _makeCall(Student student) async {
    if (student.contactNo.isEmpty) return;
    try {
      await launchUrl(Uri(scheme: 'tel', path: student.contactNo),
          mode: LaunchMode.externalApplication);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not make call: $e'), backgroundColor: const Color(0xFFDC2626)),
        );
      }
    }
  }

  Future<void> _sendMessage(Student student) async {
    if (student.contactNo.isEmpty) return;
    try {
      await launchUrl(Uri(scheme: 'sms', path: student.contactNo),
          mode: LaunchMode.externalApplication);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not open messages: $e'), backgroundColor: const Color(0xFFDC2626)),
        );
      }
    }
  }

  void _showNotes(Student student) {
    showDialog(
      context: context,
      builder: (_) => ManageNotesDialog(student: student),
    );
  }

  void _editStudent(Student student) {
    HapticFeedback.mediumImpact();
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Edit Student',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 400),
      pageBuilder: (_, __, ___) => AddStudentDialog(existingStudent: student),
      transitionBuilder: (_, anim, __, child) {
        final curvedAnim =
            CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
        return SlideTransition(
          position: Tween(begin: const Offset(0, 0.3), end: Offset.zero)
              .animate(curvedAnim),
          child: FadeTransition(opacity: curvedAnim, child: child),
        );
      },
    );
  }

  void _deleteStudent(Student student) async {
    final l10n = context.read<LocaleProvider>().l10n;
    HapticFeedback.mediumImpact();

    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.warning_amber_rounded,
                color: Color(0xFFDC2626), size: 28),
            const SizedBox(width: 12),
            Expanded(child: Text(l10n.get('delete_student'))),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${l10n.get('confirm_delete')} "${student.name}"?'),
            const SizedBox(height: 8),
            Text(
              l10n.get('delete_confirm_msg'),
              style: TextStyle(
                fontSize: 13,
                color: Theme.of(context).brightness == Brightness.dark
                    ? const Color(0xFF78716C)
                    : const Color(0xFFA8A29E),
              ),
            ),
          ],
        ),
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
            child: Text(l10n.get('delete')),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      await context.read<StudentProvider>().deleteStudent(student.id);
      if (mounted) Navigator.pop(context);
    }
  }

  Future<void> _markClass(Student student, int classIndex) async {
    HapticFeedback.lightImpact();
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
      await context.read<StudentProvider>().addAttendance(student, dateStr);
      HapticFeedback.mediumImpact();
    }
  }

  Future<void> _removeClass(Student student, int classIndex) async {
    if (classIndex >= student.attendanceDates.length) return;
    final date = student.attendanceDates[classIndex];
    final l10n = context.read<LocaleProvider>().l10n;

    HapticFeedback.lightImpact();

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
      await context.read<StudentProvider>().removeAttendance(student, date);
      HapticFeedback.mediumImpact();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = context.watch<LocaleProvider>().l10n;

    // FIX: Use Consumer to always get fresh student data
    return Consumer<StudentProvider>(
      builder: (context, provider, _) {
        final student = _getStudent(provider);
        final attended = student.attendanceDates.length;
        final total = student.noOfClasses;
        final progress = total > 0 ? attended / total : 0.0;

        return Scaffold(
          backgroundColor: isDark ? const Color(0xFF000000) : const Color(0xFFFAFAF9),
          body: CustomScrollView(
            physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
            slivers: [
              // ── Header ──
              SliverAppBar(
                expandedHeight: 280,
                pinned: true,
                elevation: 0,
                backgroundColor: isDark ? const Color(0xFF141414) : Colors.white,
                leading: IconButton(
                  icon: Icon(Icons.arrow_back_rounded,
                      color: isDark ? Colors.white : const Color(0xFF1C1917)),
                  onPressed: () => Navigator.pop(context),
                ),
                actions: [
                  // Edit button
                  IconButton(
                    icon: Icon(Icons.edit_rounded,
                        color: isDark ? ThemeProvider.primaryDark : ThemeProvider.primaryLight),
                    onPressed: () => _editStudent(student),
                    tooltip: l10n.get('edit'),
                  ),
                  // Delete button
                  IconButton(
                    icon: const Icon(Icons.delete_outline_rounded,
                        color: Color(0xFFDC2626)),
                    onPressed: () => _deleteStudent(student),
                    tooltip: l10n.get('delete'),
                  ),
                  const SizedBox(width: 8),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: isDark
                            ? const [Color(0xFF141414), Color(0xFF000000)]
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
                            tag: 'student_avatar_${student.id}',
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
                                  student.initial,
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
                            student.name,
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : const Color(0xFF1C1917),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            student.contactNo.isEmpty
                                ? l10n.get('no_contact')
                                : student.contactNo,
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
                      // ── Action Buttons Row ──
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _buildActionButton(
                              icon: Icons.call_rounded,
                              label: l10n.get('call'),
                              color: const Color(0xFF10B981),
                              onTap: student.contactNo.isNotEmpty ? () => _makeCall(student) : null,
                              isDark: isDark,
                            ),
                            _buildActionButton(
                              icon: Icons.message_rounded,
                              label: l10n.get('message'),
                              color: const Color(0xFF3B82F6),
                              onTap: student.contactNo.isNotEmpty ? () => _sendMessage(student) : null,
                              isDark: isDark,
                            ),
                            _buildActionButton(
                              icon: Icons.note_alt_rounded,
                              label: l10n.get('notes'),
                              color: ThemeProvider.secondaryLight,
                              onTap: () => _showNotes(student),
                              isDark: isDark,
                              badge: student.notes.where((n) => !n.isCompleted).length,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 8),

                      // ── Progress Ring + Stats ──
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: isDark
                                ? ThemeProvider.headerGradientDark
                                : ThemeProvider.primaryGradientLight,
                          ),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: ThemeProvider.primaryLight.withValues(alpha: isDark ? 0.1 : 0.25),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            // Progress ring
                            SizedBox(
                              width: 80,
                              height: 80,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  SizedBox(
                                    width: 80,
                                    height: 80,
                                    child: CircularProgressIndicator(
                                      value: progress.clamp(0.0, 1.0),
                                      strokeWidth: 6,
                                      backgroundColor: Colors.white.withValues(alpha: 0.2),
                                      valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                                      strokeCap: StrokeCap.round,
                                    ),
                                  ),
                                  Text(
                                    '${(progress * 100).toInt()}%',
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                            // Stats row
                            Row(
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
                                    '৳${NumberFormat('#,##,###').format(student.salary)}'),
                              ],
                            ),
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
                          const Spacer(),
                          // Class completion badge
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: (progress >= 1.0
                                  ? const Color(0xFF10B981)
                                  : isDark ? ThemeProvider.primaryDark : ThemeProvider.primaryLight)
                                  .withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '$attended/$total',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: progress >= 1.0
                                    ? const Color(0xFF10B981)
                                    : isDark ? ThemeProvider.primaryDark : ThemeProvider.primaryLight,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Class boxes
                      ...List.generate(total, (i) {
                        final isDone = i < attended;
                        final dateStr = isDone ? student.attendanceDates[i] : null;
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
                              color: isDark ? const Color(0xFF141414) : Colors.white,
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
                                      onTap: () => _removeClass(student, i),
                                      borderRadius: BorderRadius.circular(20),
                                      child: Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF10B981)
                                              .withValues(alpha: 0.12),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(Icons.check_rounded,
                                            color: Color(0xFF10B981), size: 24),
                                      ),
                                    )
                                  : InkWell(
                                      onTap: () => _markClass(student, i),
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
                                        child: Icon(Icons.calendar_today_rounded,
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

                      const SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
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
