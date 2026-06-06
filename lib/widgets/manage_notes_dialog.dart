import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/student.dart';
import '../providers/student_provider.dart';
import '../providers/locale_provider.dart';
import '../providers/theme_provider.dart';

class ManageNotesDialog extends StatefulWidget {
  final Student student;

  const ManageNotesDialog({super.key, required this.student});

  @override
  State<ManageNotesDialog> createState() => _ManageNotesDialogState();
}

class _ManageNotesDialogState extends State<ManageNotesDialog>
    with SingleTickerProviderStateMixin {
  final _noteController = TextEditingController();
  final _focusNode = FocusNode();
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  bool _isAdding = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOutCubic,
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _noteController.dispose();
    _focusNode.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _addNote() {
    if (_noteController.text.trim().isEmpty) return;
    final provider = context.read<StudentProvider>();
    final student = provider.students.firstWhere(
      (s) => s.id == widget.student.id,
      orElse: () => widget.student,
    );
    final note = Note(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      content: _noteController.text.trim(),
      date: DateTime.now().toIso8601String().split('T')[0],
    );
    provider.addNote(student, note);
    _noteController.clear();
    _focusNode.requestFocus();
    setState(() => _isAdding = false);
  }

  void _toggleNote(String noteId) {
    final provider = context.read<StudentProvider>();
    final student = provider.students.firstWhere(
      (s) => s.id == widget.student.id,
      orElse: () => widget.student,
    );
    final note = student.notes.firstWhere((n) => n.id == noteId);
    provider.updateNote(student, note.copyWith(isCompleted: !note.isCompleted));
  }

  void _deleteNote(String noteId) {
    final provider = context.read<StudentProvider>();
    final student = provider.students.firstWhere(
      (s) => s.id == widget.student.id,
      orElse: () => widget.student,
    );
    provider.deleteNote(student, noteId);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = context.read<LocaleProvider>().l10n;

    return Consumer<StudentProvider>(
      builder: (context, provider, _) {
        final student = provider.students.firstWhere(
          (s) => s.id == widget.student.id,
          orElse: () => widget.student,
        );

        final pendingNotes =
            student.notes.where((n) => !n.isCompleted).toList();
        final completedNotes =
            student.notes.where((n) => n.isCompleted).toList();

        return FadeTransition(
          opacity: _fadeAnimation,
          child: Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 500, maxHeight: 600),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF141414) : Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.2),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isDark
                            ? ThemeProvider.headerGradientDark
                            : ThemeProvider.headerGradientLight,
                      ),
                      borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(24)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.sticky_note_2,
                              color: Colors.white, size: 24),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                student.name,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                '${student.notes.length} ${l10n.get('notes').toLowerCase()}',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.white.withValues(alpha: 0.8),
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.close, color: Colors.white),
                        ),
                      ],
                    ),
                  ),

                  // Add note section
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: _isAdding
                        ? Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _noteController,
                                  focusNode: _focusNode,
                                  autofocus: true,
                                  textInputAction: TextInputAction.done,
                                  onSubmitted: (_) => _addNote(),
                                  decoration: InputDecoration(
                                    hintText: l10n.get('add_note'),
                                    hintStyle: TextStyle(
                                      color: isDark
                                          ? const Color(0xFFA8A29E)
                                          : const Color(0xFF78716C),
                                    ),
                                    filled: true,
                                    fillColor: isDark
                                        ? const Color(0xFF1A1A1A)
                                        : const Color(0xFFF5F5F4),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide.none,
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 16, vertical: 12),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              IconButton.filled(
                                onPressed: _addNote,
                                icon: const Icon(Icons.send, size: 20),
                                style: IconButton.styleFrom(
                                  backgroundColor: ThemeProvider.primaryLight,
                                  foregroundColor: Colors.white,
                                ),
                              ),
                              IconButton(
                                onPressed: () =>
                                    setState(() => _isAdding = false),
                                icon: const Icon(Icons.close, size: 20),
                              ),
                            ],
                          )
                        : SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: () =>
                                  setState(() => _isAdding = true),
                              icon: const Icon(Icons.add),
                              label: Text(l10n.get('add_note')),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: ThemeProvider.primaryLight,
                                side: const BorderSide(
                                  color: ThemeProvider.primaryLight,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                padding: const EdgeInsets.symmetric(
                                    vertical: 12),
                              ),
                            ),
                          ),
                  ),

                  // Notes list
                  Flexible(
                    child: student.notes.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(32),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.note_alt_outlined,
                                    size: 48,
                                    color: isDark
                                        ? const Color(0xFF78716C)
                                        : const Color(0xFFA8A29E),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    l10n.get('no_notes'),
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: isDark
                                          ? const Color(0xFF78716C)
                                          : const Color(0xFFA8A29E),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : ListView(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                            shrinkWrap: true,
                            children: [
                              // Pending notes
                              if (pendingNotes.isNotEmpty) ...[
                                _buildSectionHeader(
                                  l10n.get('pending'),
                                  pendingNotes.length,
                                  ThemeProvider.secondaryLight,
                                  isDark,
                                ),
                                ...pendingNotes.map(
                                    (n) => _buildNoteItem(n, isDark, l10n)),
                              ],

                              // Completed notes
                              if (completedNotes.isNotEmpty) ...[
                                const SizedBox(height: 12),
                                _buildSectionHeader(
                                  l10n.get('completed'),
                                  completedNotes.length,
                                  const Color(0xFF10B981),
                                  isDark,
                                ),
                                ...completedNotes.map(
                                    (n) => _buildNoteItem(n, isDark, l10n)),
                              ],
                            ],
                          ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSectionHeader(
      String label, int count, Color color, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 6),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 16,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '$count',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoteItem(Note note, bool isDark, dynamic l10n) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Dismissible(
        key: ValueKey(note.id),
        direction: DismissDirection.endToStart,
        onDismissed: (_) => _deleteNote(note.id),
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 16),
          decoration: BoxDecoration(
            color: const Color(0xFFEF4444),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.delete_outline, color: Colors.white),
        ),
        child: Container(
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1A1A1A) : const Color(0xFFF5F5F4),
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListTile(
            onTap: () => _toggleNote(note.id),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
            leading: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                gradient: note.isCompleted
                    ? const LinearGradient(
                        colors: [Color(0xFF10B981), Color(0xFF059669)])
                    : null,
                color: note.isCompleted
                    ? null
                    : isDark
                        ? const Color(0xFF2A2A2A)
                        : const Color(0xFFD6D3D1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                note.isCompleted ? Icons.check : Icons.circle_outlined,
                color: note.isCompleted
                    ? Colors.white
                    : isDark
                        ? const Color(0xFFA8A29E)
                        : const Color(0xFF78716C),
                size: 16,
              ),
            ),
            title: Text(
              note.content,
              style: TextStyle(
                fontSize: 14,
                decoration:
                    note.isCompleted ? TextDecoration.lineThrough : null,
                color: note.isCompleted
                    ? (isDark
                        ? const Color(0xFF78716C)
                        : const Color(0xFFA8A29E))
                    : (isDark ? Colors.white : const Color(0xFF1C1917)),
              ),
            ),
            subtitle: Text(
              _formatDateString(note.date),
              style: TextStyle(
                fontSize: 11,
                color: isDark
                    ? const Color(0xFF78716C)
                    : const Color(0xFFA8A29E),
              ),
            ),
            trailing: IconButton(
              icon: Icon(
                Icons.delete_outline,
                size: 18,
                color: isDark
                    ? const Color(0xFF78716C)
                    : const Color(0xFFA8A29E),
              ),
              onPressed: () => _deleteNote(note.id),
            ),
          ),
        ),
      ),
    );
  }

  String _formatDateString(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      final months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
      ];
      return '${months[date.month - 1]} ${date.day}, ${date.year}';
    } catch (_) {
      return dateStr;
    }
  }
}
