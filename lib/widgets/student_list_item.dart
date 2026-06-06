import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/student.dart';
import '../providers/student_provider.dart';
import '../providers/locale_provider.dart';
import '../providers/theme_provider.dart';
import '../screens/student_detail_screen.dart';
import '../widgets/manage_notes_dialog.dart';

class StudentListItem extends StatefulWidget {
  final Student student;

  const StudentListItem({super.key, required this.student});

  @override
  State<StudentListItem> createState() => _StudentListItemState();
}

class _StudentListItemState extends State<StudentListItem> {
  bool _isPressed = false;

  Student get student => widget.student;

  Future<void> _makeCall(BuildContext context) async {
    if (student.contactNo.isEmpty) return;
    try {
      await launchUrl(Uri(scheme: 'tel', path: student.contactNo),
          mode: LaunchMode.externalApplication);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not make call: $e')),
        );
      }
    }
  }

  Future<void> _sendMessage(BuildContext context) async {
    if (student.contactNo.isEmpty) return;
    try {
      await launchUrl(Uri(scheme: 'sms', path: student.contactNo),
          mode: LaunchMode.externalApplication);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not open messages: $e')),
        );
      }
    }
  }

  void _addNote(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => ManageNotesDialog(student: student),
    );
  }

  void _deleteStudent(BuildContext context) async {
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
            Text(
              '${l10n.get('confirm_delete')} "${student.name}"?',
              style: const TextStyle(fontSize: 15),
            ),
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

    if (confirm == true && context.mounted) {
      await context.read<StudentProvider>().deleteStudent(student.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                      '${student.name} ${l10n.get('student_deleted')}'),
                ),
              ],
            ),
            backgroundColor: const Color(0xFF10B981),
            behavior: SnackBarBehavior.floating,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    }
  }

  void _openDetail(BuildContext context) {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => StudentDetailScreen(student: student),
        transitionsBuilder: (_, anim, __, child) {
          return SlideTransition(
            position: Tween(begin: const Offset(1, 0), end: Offset.zero)
                .chain(CurveTween(curve: Curves.easeInOutCubic))
                .animate(anim),
            child: FadeTransition(opacity: anim, child: child),
          );
        },
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = context.read<LocaleProvider>().l10n;

    final attended = student.attendanceDates.length;
    final total = student.noOfClasses;
    final progress = total > 0 ? attended / total : 0.0;
    final hasNotes = student.notes.any((n) => !n.isCompleted);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Slidable(
        key: ValueKey(student.id),

        // ── Slide RIGHT → Add Note ──
        startActionPane: ActionPane(
          motion: const StretchMotion(),
          extentRatio: 0.25,
          children: [
            SlidableAction(
              onPressed: (_) => _addNote(context),
              backgroundColor: ThemeProvider.secondaryLight,
              foregroundColor: Colors.white,
              icon: Icons.note_add_rounded,
              label: l10n.get('add_note'),
              borderRadius: BorderRadius.circular(16),
            ),
          ],
        ),

        // ── Slide LEFT → Call, Message, Delete ──
        endActionPane: ActionPane(
          motion: const StretchMotion(),
          extentRatio: 0.65,
          children: [
            SlidableAction(
              onPressed: (_) => _makeCall(context),
              backgroundColor: const Color(0xFF10B981),
              foregroundColor: Colors.white,
              icon: Icons.call_rounded,
              label: l10n.get('call'),
              borderRadius: BorderRadius.circular(16),
            ),
            SlidableAction(
              onPressed: (_) => _sendMessage(context),
              backgroundColor: const Color(0xFF3B82F6),
              foregroundColor: Colors.white,
              icon: Icons.message_rounded,
              label: l10n.get('message'),
              borderRadius: BorderRadius.circular(16),
            ),
            SlidableAction(
              onPressed: (_) => _deleteStudent(context),
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
              icon: Icons.delete_rounded,
              label: l10n.get('delete'),
              borderRadius: BorderRadius.circular(16),
            ),
          ],
        ),

        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          transform: Matrix4.diagonal3Values(
            _isPressed ? 0.97 : 1.0,
            _isPressed ? 0.97 : 1.0,
            1.0,
          ),
          transformAlignment: Alignment.center,
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF141414) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.3 : (_isPressed ? 0.02 : 0.05)),
                blurRadius: _isPressed ? 4 : 10,
                offset: Offset(0, _isPressed ? 2 : 4),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () => _openDetail(context),
              onTapDown: (_) => setState(() => _isPressed = true),
              onTapUp: (_) => setState(() => _isPressed = false),
              onTapCancel: () => setState(() => _isPressed = false),
              borderRadius: BorderRadius.circular(16),
              splashColor: (isDark
                      ? ThemeProvider.primaryDark
                      : ThemeProvider.primaryLight)
                  .withValues(alpha: 0.08),
              highlightColor: (isDark
                      ? ThemeProvider.primaryDark
                      : ThemeProvider.primaryLight)
                  .withValues(alpha: 0.04),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        // Avatar — uses safe initial
                        Hero(
                          tag: 'student_avatar_${student.id}',
                          child: Container(
                            width: 56,
                            height: 56,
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
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Center(
                              child: Text(
                                student.initial,
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),

                        // Name & Contact
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                student.name,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: isDark
                                      ? Colors.white
                                      : const Color(0xFF1C1917),
                                ),
                              ),
                              if (student.contactNo.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Icon(Icons.phone_rounded,
                                        size: 14,
                                        color: isDark
                                            ? const Color(0xFFA8A29E)
                                            : const Color(0xFF78716C)),
                                    const SizedBox(width: 6),
                                    Text(
                                      student.contactNo,
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: isDark
                                            ? const Color(0xFFA8A29E)
                                            : const Color(0xFF78716C),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),

                        // Progress badge
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: progress >= 0.8
                                  ? const [Color(0xFF10B981), Color(0xFF059669)]
                                  : progress >= 0.5
                                      ? const [
                                          Color(0xFFF59E0B),
                                          Color(0xFFD97706)
                                        ]
                                      : const [
                                          Color(0xFFEF4444),
                                          Color(0xFFDC2626)
                                        ],
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            children: [
                              Text(
                                '$attended/$total',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                '${(progress * 100).toInt()}%',
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // Progress bar
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: progress.clamp(0.0, 1.0),
                        minHeight: 8,
                        backgroundColor: isDark
                            ? const Color(0xFF1A1A1A)
                            : const Color(0xFFE7E5E4),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          progress >= 0.8
                              ? const Color(0xFF10B981)
                              : progress >= 0.5
                                  ? const Color(0xFFF59E0B)
                                  : const Color(0xFFEF4444),
                        ),
                      ),
                    ),

                    // Notes badge
                    if (student.notes.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: hasNotes
                              ? ThemeProvider.secondaryLight.withValues(alpha: 0.1)
                              : const Color(0xFF10B981).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: hasNotes
                                ? ThemeProvider.secondaryLight.withValues(alpha: 0.3)
                                : const Color(0xFF10B981).withValues(alpha: 0.3),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              hasNotes
                                  ? Icons.sticky_note_2_rounded
                                  : Icons.check_circle_rounded,
                              size: 14,
                              color: hasNotes
                                  ? ThemeProvider.secondaryLight
                                  : const Color(0xFF10B981),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '${student.notes.length} ${l10n.get('notes').toLowerCase()}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: hasNotes
                                    ? ThemeProvider.secondaryLight
                                    : const Color(0xFF10B981),
                              ),
                            ),
                            if (hasNotes) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: ThemeProvider.secondaryLight,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  l10n.get('pending'),
                                  style: const TextStyle(
                                    fontSize: 10,
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
