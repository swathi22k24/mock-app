import 'package:material_ui/material_ui.dart';

import '../../models/attendance_model.dart';
import '../../models/user_model.dart';
import '../../providers/attendance_provider.dart';
import '../../providers/student_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_card.dart';
import '../../widgets/status_badge.dart';

class TeacherAttendanceScreen extends StatefulWidget {
  const TeacherAttendanceScreen({
    super.key,
    required this.actor,
    required this.attendanceProvider,
    required this.studentProvider,
  });

  final UserModel actor;
  final AttendanceProvider attendanceProvider;
  final StudentProvider studentProvider;

  @override
  State<TeacherAttendanceScreen> createState() => _TeacherAttendanceScreenState();
}

class _TeacherAttendanceScreenState extends State<TeacherAttendanceScreen> {
  String _selectedClass = 'Grade 8';
  String _selectedSection = 'A';
  DateTime _selectedDate = DateTime.now();

  String _fmt(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2025),
      lastDate: DateTime(2030),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Attendance Management')),
      body: ListenableBuilder(
        listenable: Listenable.merge([widget.attendanceProvider, widget.studentProvider]),
        builder: (context, _) {
          final students = widget.studentProvider
              .studentsForUser(widget.actor)
              .where((s) => s.className == _selectedClass && s.section == _selectedSection)
              .toList();

          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _selectedClass,
                      decoration: const InputDecoration(labelText: 'Class'),
                      items: const [
                        DropdownMenuItem(value: 'Grade 8', child: Text('Grade 8')),
                        DropdownMenuItem(value: 'Grade 5', child: Text('Grade 5')),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _selectedClass = v);
                      },
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      initialValue: _selectedSection,
                      decoration: const InputDecoration(labelText: 'Section'),
                      items: const [
                        DropdownMenuItem(value: 'A', child: Text('Section A')),
                        DropdownMenuItem(value: 'B', child: Text('Section B')),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => _selectedSection = v);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              OutlinedButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.calendar_today_outlined),
                label: Text('Date: ${_fmt(_selectedDate)}'),
              ),
              const SizedBox(height: AppSpacing.md),
              if (students.isEmpty)
                const Center(child: Text('No students in this class and section.'))
              else
                ...students.map((student) {
                  final status = widget.attendanceProvider
                      .statusForStudentOnDate(student.id, _selectedDate);
                  final monthly = widget.attendanceProvider.monthlySummary(
                    student.id,
                    _selectedDate.year,
                    _selectedDate.month,
                  );

                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(student.name, style: textTheme.titleMedium),
                              if (status != null)
                                StatusBadge(
                                  label: status.label,
                                  tone: status == AttendanceStatus.present
                                      ? StatusTone.success
                                      : status == AttendanceStatus.late
                                          ? StatusTone.warning
                                          : StatusTone.error,
                                ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Monthly: ${monthly.present}P • ${monthly.absent}A • ${monthly.late}L',
                            style: textTheme.bodySmall,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          SegmentedButton<AttendanceStatus>(
                            segments: AttendanceStatus.values
                                .map((s) => ButtonSegment(value: s, label: Text(s.label)))
                                .toList(),
                            selected: status != null ? {status} : {},
                            emptySelectionAllowed: true,
                            onSelectionChanged: (sel) {
                              if (sel.isNotEmpty) {
                                widget.attendanceProvider.markAttendance(
                                  actor: widget.actor,
                                  student: student,
                                  date: _selectedDate,
                                  status: sel.first,
                                );
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                }),
            ],
          );
        },
      ),
    );
  }
}
