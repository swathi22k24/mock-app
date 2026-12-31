import 'package:material_ui/material_ui.dart';

import '../../core/enums.dart';
import '../../models/user_model.dart';
import '../../providers/student_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_card.dart';
import 'student_form_screen.dart';

class StudentDetailScreen extends StatelessWidget {
  const StudentDetailScreen({
    super.key,
    required this.currentUser,
    required this.studentProvider,
    required this.studentId,
  });

  final UserModel currentUser;
  final StudentProvider studentProvider;
  final String studentId;

  @override
  Widget build(BuildContext context) {
    final isTeacher = currentUser.role == UserRole.teacher;

    return ListenableBuilder(
      listenable: studentProvider,
      builder: (context, _) {
        final students = studentProvider.studentsForUser(currentUser);
        final student = students.where((s) => s.id == studentId).firstOrNull;
        if (student == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Student Profile')),
            body: const Center(child: Text('Student not found or access denied.')),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(student.name),
            actions: [
              if (isTeacher)
                IconButton(
                  tooltip: 'Edit student',
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => StudentFormScreen(
                        actor: currentUser,
                        studentProvider: studentProvider,
                        existingStudent: student,
                      ),
                    ),
                  ),
                  icon: const Icon(Icons.edit_outlined),
                ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _DetailRow(label: 'Full Name', value: student.name),
                    const Divider(height: 24),
                    _DetailRow(label: 'Admission Number', value: student.admissionNumber),
                    const Divider(height: 24),
                    _DetailRow(label: 'Class', value: student.className),
                    const Divider(height: 24),
                    _DetailRow(label: 'Section', value: student.section),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Parent Association', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: AppSpacing.sm),
                    _DetailRow(label: 'Parent Name', value: student.parentName),
                    const Divider(height: 24),
                    _DetailRow(label: 'Parent Email', value: student.parentEmail),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant)),
        const SizedBox(width: AppSpacing.md),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
