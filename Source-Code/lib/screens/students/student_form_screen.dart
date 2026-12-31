import 'package:material_ui/material_ui.dart';

import '../../models/student_model.dart';
import '../../models/user_model.dart';
import '../../providers/student_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';

class StudentFormScreen extends StatefulWidget {
  const StudentFormScreen({
    super.key,
    required this.actor,
    required this.studentProvider,
    this.existingStudent,
  });

  final UserModel actor;
  final StudentProvider studentProvider;
  final StudentModel? existingStudent;

  @override
  State<StudentFormScreen> createState() => _StudentFormScreenState();
}

class _StudentFormScreenState extends State<StudentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _admissionController;
  late final TextEditingController _classController;
  late final TextEditingController _sectionController;
  late final TextEditingController _parentNameController;
  late final TextEditingController _parentEmailController;

  bool get _isEditing => widget.existingStudent != null;

  @override
  void initState() {
    super.initState();
    final s = widget.existingStudent;
    _nameController = TextEditingController(text: s?.name ?? '');
    _admissionController = TextEditingController(text: s?.admissionNumber ?? '');
    _classController = TextEditingController(text: s?.className ?? '');
    _sectionController = TextEditingController(text: s?.section ?? '');
    _parentNameController = TextEditingController(text: s?.parentName ?? '');
    _parentEmailController = TextEditingController(text: s?.parentEmail ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _admissionController.dispose();
    _classController.dispose();
    _sectionController.dispose();
    _parentNameController.dispose();
    _parentEmailController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    if (_isEditing) {
      widget.studentProvider.updateStudent(
        actor: widget.actor,
        updated: widget.existingStudent!.copyWith(
          name: _nameController.text.trim(),
          admissionNumber: _admissionController.text.trim(),
          className: _classController.text.trim(),
          section: _sectionController.text.trim(),
          parentName: _parentNameController.text.trim(),
          parentEmail: _parentEmailController.text.trim().toLowerCase(),
        ),
      );
    } else {
      widget.studentProvider.addStudent(
        actor: widget.actor,
        name: _nameController.text,
        admissionNumber: _admissionController.text,
        className: _classController.text,
        section: _sectionController.text,
        parentName: _parentNameController.text,
        parentEmail: _parentEmailController.text,
      );
    }

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit Student' : 'Add Student')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            AppTextField(
              controller: _nameController,
              label: 'Student Full Name',
              prefixIcon: Icons.person_outline,
              validator: (v) => (v ?? '').trim().isEmpty ? 'Student name is required' : null,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: _admissionController,
              label: 'Admission Number',
              prefixIcon: Icons.badge_outlined,
              validator: (v) => (v ?? '').trim().isEmpty ? 'Admission number is required' : null,
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: AppTextField(
                    controller: _classController,
                    label: 'Class (e.g. Grade 8)',
                    validator: (v) => (v ?? '').trim().isEmpty ? 'Required' : null,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: AppTextField(
                    controller: _sectionController,
                    label: 'Section (e.g. A)',
                    validator: (v) => (v ?? '').trim().isEmpty ? 'Required' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: _parentNameController,
              label: 'Parent Name',
              prefixIcon: Icons.family_restroom_outlined,
              validator: (v) => (v ?? '').trim().isEmpty ? 'Parent name is required' : null,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: _parentEmailController,
              label: 'Parent Email',
              prefixIcon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              validator: (v) => !(v ?? '').contains('@') ? 'Enter a valid parent email' : null,
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: _isEditing ? 'Save Changes' : 'Add Student',
              expand: true,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
