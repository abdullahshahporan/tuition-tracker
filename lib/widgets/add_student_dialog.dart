import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/student.dart';
import '../providers/student_provider.dart';
import '../providers/locale_provider.dart';
import '../providers/theme_provider.dart';

class AddStudentDialog extends StatefulWidget {
  /// Pass a student to enable edit mode.
  final Student? existingStudent;

  const AddStudentDialog({super.key, this.existingStudent});

  @override
  State<AddStudentDialog> createState() => _AddStudentDialogState();
}

class _AddStudentDialogState extends State<AddStudentDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _contactCtrl = TextEditingController();
  final _classesCtrl = TextEditingController();
  final _salaryCtrl = TextEditingController();

  bool get _isEditing => widget.existingStudent != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      final s = widget.existingStudent!;
      _nameCtrl.text = s.name;
      _contactCtrl.text = s.contactNo;
      _classesCtrl.text = s.noOfClasses.toString();
      _salaryCtrl.text = s.salary.toStringAsFixed(0);
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _contactCtrl.dispose();
    _classesCtrl.dispose();
    _salaryCtrl.dispose();
    super.dispose();
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;

    HapticFeedback.mediumImpact();

    if (_isEditing) {
      final updated = widget.existingStudent!.copyWith(
        name: _nameCtrl.text.trim(),
        contactNo: _contactCtrl.text.trim(),
        noOfClasses: int.parse(_classesCtrl.text.trim()),
        salary: double.parse(_salaryCtrl.text.trim()),
      );
      await context.read<StudentProvider>().updateStudent(updated);
    } else {
      final student = Student(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: _nameCtrl.text.trim(),
        contactNo: _contactCtrl.text.trim(),
        noOfClasses: int.parse(_classesCtrl.text.trim()),
        salary: double.parse(_salaryCtrl.text.trim()),
      );
      await context.read<StudentProvider>().addStudent(student);
    }

    if (mounted) {
      Navigator.pop(context);
      final l10n = context.read<LocaleProvider>().l10n;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white),
              const SizedBox(width: 12),
              Text(l10n.get(_isEditing ? 'student_updated' : 'student_added')),
            ],
          ),
          backgroundColor: const Color(0xFF10B981),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final l10n = context.watch<LocaleProvider>().l10n;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: isDark ? const Color(0xFF141414) : Colors.white,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDark
                      ? ThemeProvider.primaryGradientDark
                      : ThemeProvider.primaryGradientLight,
                ),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    _isEditing ? Icons.edit_rounded : Icons.person_add_rounded,
                    color: Colors.white,
                    size: 28,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l10n.get(_isEditing ? 'edit_student' : 'add_student'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),

            // Form
            Padding(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _nameCtrl,
                      textCapitalization: TextCapitalization.words,
                      decoration: InputDecoration(
                        labelText: l10n.get('name'),
                        prefixIcon: const Icon(Icons.person_outline_rounded),
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return l10n.get('enter_name');
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _contactCtrl,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: InputDecoration(
                        labelText: l10n.get('contact_no'),
                        prefixIcon: const Icon(Icons.phone_outlined),
                      ),
                      // Contact is optional
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _classesCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: InputDecoration(
                        labelText: l10n.get('no_of_classes'),
                        prefixIcon: const Icon(Icons.class_outlined),
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return l10n.get('enter_classes');
                        }
                        final n = int.tryParse(v.trim());
                        if (n == null || n <= 0) return l10n.get('enter_classes');
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _salaryCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                            RegExp(r'^\d+\.?\d{0,2}')),
                      ],
                      decoration: InputDecoration(
                        labelText: l10n.get('salary'),
                        prefixIcon: const Icon(Icons.currency_exchange_rounded),
                        prefixText: '৳ ',
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return l10n.get('enter_salary');
                        }
                        final n = double.tryParse(v.trim());
                        if (n == null || n <= 0) return l10n.get('enter_salary');
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(context),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              side: BorderSide(
                                color: isDark
                                    ? ThemeProvider.primaryDark
                                    : ThemeProvider.primaryLight,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(l10n.get('cancel')),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _submit,
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              backgroundColor: isDark
                                  ? ThemeProvider.primaryDark
                                  : ThemeProvider.primaryLight,
                              foregroundColor:
                                  isDark ? const Color(0xFF042F2E) : Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              l10n.get(_isEditing ? 'update' : 'save'),
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
