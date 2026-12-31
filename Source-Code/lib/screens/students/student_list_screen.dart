import 'package:material_ui/material_ui.dart';

import '../../core/enums.dart';
import '../../models/user_model.dart';
import '../../providers/student_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_card.dart';
import '../../widgets/status_badge.dart';
import 'student_detail_screen.dart';
import 'student_form_screen.dart';

class StudentListScreen extends StatelessWidget {
  const StudentListScreen({
    super.key,
    required this.currentUser,
    required this.studentProvider,
  });

  final UserModel currentUser;
  final StudentProvider studentProvider;

  @override
  Widget build(BuildContext context) {
    final isTeacher = currentUser.role == UserRole.teacher;
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(isTeacher ? 'Student Profiles' : 'My Children'),
      ),
      floatingActionButton: isTeacher
          ? FloatingActionButton.extended(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => StudentFormScreen(
                    actor: currentUser,
                    studentProvider: studentProvider,
                  ),
                ),
              ),
              icon: const Icon(Icons.person_add_outlined),
              label: const Text('Add Student'),
            )
          : null,
      body: ListenableBuilder(
        listenable: studentProvider,
        builder: (context, _) {
          final students = studentProvider.studentsForUser(currentUser);
          if (students.isEmpty) {
            return Center(
              child: Text(
                isTeacher
                    ? 'No student profiles yet. Tap Add Student to create one.'
                    : 'No children linked to your parent account.',
                textAlign: TextAlign.center,
                style: textTheme.bodyLarge?.copyWith(color: colors.onSurfaceVariant),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: students.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, index) {
              final student = students[index];
              return AppCard(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => StudentDetailScreen(
                      currentUser: currentUser,
                      studentProvider: studentProvider,
                      studentId: student.id,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: colors.primaryContainer,
                      foregroundColor: colors.onPrimaryContainer,
                      child: Text(student.name.isNotEmpty ? student.name[0] : '?'),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(student.name, style: textTheme.titleMedium),
                          const SizedBox(height: 2),
                          Text(
                            '${student.classAndSection} • ${student.admissionNumber}',
                            style: textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    StatusBadge(label: student.classAndSection, tone: StatusTone.info),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
