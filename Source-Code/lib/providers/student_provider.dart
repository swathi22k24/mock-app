import 'package:material_ui/material_ui.dart';

import '../core/enums.dart';
import '../models/student_model.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class StudentProvider extends ChangeNotifier {
  final List<StudentModel> _students = [
    const StudentModel(
      id: 's-001',
      name: 'Aarav Nair',
      admissionNumber: 'ADM-2026-001',
      className: 'Grade 8',
      section: 'A',
      parentId: 'p-201',
      parentName: 'Mr. Arjun Nair',
      parentEmail: 'parent@classconnect.edu',
    ),
    const StudentModel(
      id: 's-002',
      name: 'Ananya Nair',
      admissionNumber: 'ADM-2026-042',
      className: 'Grade 5',
      section: 'B',
      parentId: 'p-201',
      parentName: 'Mr. Arjun Nair',
      parentEmail: 'parent@classconnect.edu',
    ),
    const StudentModel(
      id: 's-003',
      name: 'Rohan Verma',
      admissionNumber: 'ADM-2026-019',
      className: 'Grade 8',
      section: 'A',
      parentId: 'p-202',
      parentName: 'Mrs. Meera Verma',
      parentEmail: 'meera.verma@example.com',
    ),
  ];

  /// Returns all students for teachers, or only linked children for parents.
  List<StudentModel> studentsForUser(UserModel user) {
    if (user.role == UserRole.teacher) {
      return List.unmodifiable(_students);
    }
    final email = user.email.toLowerCase();
    return List.unmodifiable(
      _students.where(
        (s) => s.parentId == user.id || s.parentEmail.toLowerCase() == email,
      ),
    );
  }

  void addStudent({
    required UserModel actor,
    required String name,
    required String admissionNumber,
    required String className,
    required String section,
    required String parentName,
    required String parentEmail,
    String parentId = '',
  }) {
    if (actor.role != UserRole.teacher) {
      throw const UnauthorizedRoleException('Only teachers can add student profiles.');
    }
    _students.add(
      StudentModel(
        id: 's-${DateTime.now().millisecondsSinceEpoch}',
        name: name.trim(),
        admissionNumber: admissionNumber.trim(),
        className: className.trim(),
        section: section.trim(),
        parentId: parentId.trim(),
        parentName: parentName.trim(),
        parentEmail: parentEmail.trim().toLowerCase(),
      ),
    );
    notifyListeners();
  }

  void updateStudent({
    required UserModel actor,
    required StudentModel updated,
  }) {
    if (actor.role != UserRole.teacher) {
      throw const UnauthorizedRoleException('Only teachers can edit student profiles.');
    }
    final index = _students.indexWhere((s) => s.id == updated.id);
    if (index != -1) {
      _students[index] = updated;
      notifyListeners();
    }
  }
}
