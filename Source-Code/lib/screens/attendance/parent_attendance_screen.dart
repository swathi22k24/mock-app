import 'package:material_ui/material_ui.dart';

import '../../models/attendance_model.dart';
import '../../models/user_model.dart';
import '../../providers/attendance_provider.dart';
import '../../providers/student_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_card.dart';
import '../../widgets/status_badge.dart';

class ParentAttendanceScreen extends StatelessWidget {
  const ParentAttendanceScreen({
    super.key,
    required this.parentUser,
    required this.attendanceProvider,
    required this.studentProvider,
  });

  final UserModel parentUser;
  final AttendanceProvider attendanceProvider;
  final StudentProvider studentProvider;

  String _fmt(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Attendance History')),
      body: ListenableBuilder(
        listenable: Listenable.merge([attendanceProvider, studentProvider]),
        builder: (context, _) {
          final children = studentProvider.studentsForUser(parentUser);
          final records = attendanceProvider.recordsForChildren(children);

          if (records.isEmpty) {
            return const Center(child: Text('No attendance records found.'));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: records.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, index) {
              final r = records[index];
              return AppCard(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(r.studentName, style: textTheme.titleMedium),
                        Text('${r.className} - ${r.section} • ${_fmt(r.date)}',
                            style: textTheme.bodySmall),
                      ],
                    ),
                    StatusBadge(
                      label: r.status.label,
                      tone: r.status == AttendanceStatus.present
                          ? StatusTone.success
                          : r.status == AttendanceStatus.late
                              ? StatusTone.warning
                              : StatusTone.error,
                    ),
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
