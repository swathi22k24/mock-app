import 'package:material_ui/material_ui.dart';

import '../../models/homework_model.dart';
import '../../models/user_model.dart';
import '../../providers/homework_provider.dart';
import '../../providers/student_provider.dart';
import '../../services/attachment_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';

class HomeworkFormScreen extends StatefulWidget {
  const HomeworkFormScreen({
    super.key,
    required this.actor,
    required this.homeworkProvider,
    required this.studentProvider,
    this.existing,
  });

  final UserModel actor;
  final HomeworkProvider homeworkProvider;
  final StudentProvider studentProvider;
  final HomeworkModel? existing;

  @override
  State<HomeworkFormScreen> createState() => _HomeworkFormScreenState();
}

class _HomeworkFormScreenState extends State<HomeworkFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _subjectCtrl;
  late final TextEditingController _titleCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _classCtrl;
  final _attachmentCtrl = TextEditingController();

  late DateTime _assignedDate;
  late DateTime _dueDate;
  late Set<String> _selectedStudentIds;
  late List<String> _attachments;
  late bool _isPublished;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _subjectCtrl = TextEditingController(text: e?.subject ?? '');
    _titleCtrl = TextEditingController(text: e?.title ?? '');
    _descCtrl = TextEditingController(text: e?.description ?? '');
    _classCtrl = TextEditingController(text: e?.className ?? 'Grade 8 - A');
    _assignedDate = e?.assignedDate ?? DateTime.now();
    _dueDate = e?.dueDate ?? DateTime.now().add(const Duration(days: 2));
    _selectedStudentIds = Set<String>.from(e?.selectedStudentIds ?? const []);
    _attachments = List<String>.from(e?.attachments ?? const []);
    _isPublished = e?.isPublished ?? true;
  }

  @override
  void dispose() {
    _subjectCtrl.dispose();
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _classCtrl.dispose();
    _attachmentCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isDue}) async {
    final initial = isDue ? _dueDate : _assignedDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2025),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        if (isDue) {
          _dueDate = picked;
        } else {
          _assignedDate = picked;
        }
      });
    }
  }

  void _addAttachment() {
    try {
      final validated = AttachmentService.instance.validateAndPrepareUpload(
        actor: widget.actor,
        fileName: _attachmentCtrl.text,
      );
      setState(() {
        _attachments.add(validated);
        _attachmentCtrl.clear();
      });
    } on Exception catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final model = HomeworkModel(
      id: widget.existing?.id ?? 'hw-${DateTime.now().millisecondsSinceEpoch}',
      subject: _subjectCtrl.text.trim(),
      title: _titleCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      className: _classCtrl.text.trim(),
      selectedStudentIds: _selectedStudentIds.toList(),
      assignedDate: _assignedDate,
      dueDate: _dueDate,
      attachments: _attachments,
      isPublished: _isPublished,
    );

    if (_isEditing) {
      await widget.homeworkProvider.updateHomework(actor: widget.actor, updated: model);
    } else {
      await widget.homeworkProvider.createHomework(actor: widget.actor, homework: model);
    }
    if (mounted) Navigator.of(context).pop();
  }

  String _fmt(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  @override
  Widget build(BuildContext context) {
    final students = widget.studentProvider.studentsForUser(widget.actor);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit Homework' : 'Create Homework')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            AppTextField(
              controller: _subjectCtrl,
              label: 'Subject',
              prefixIcon: Icons.book_outlined,
              validator: (v) => (v ?? '').trim().isEmpty ? 'Subject is required' : null,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: _titleCtrl,
              label: 'Assignment Title',
              prefixIcon: Icons.title_rounded,
              validator: (v) => (v ?? '').trim().isEmpty ? 'Title is required' : null,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: _descCtrl,
              label: 'Description / Instructions',
              maxLines: 3,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              controller: _classCtrl,
              label: 'Class (e.g. Grade 8 - A)',
              prefixIcon: Icons.class_outlined,
              validator: (v) => (v ?? '').trim().isEmpty ? 'Class is required' : null,
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pickDate(isDue: false),
                    icon: const Icon(Icons.calendar_today_outlined),
                    label: Text('Assigned: ${_fmt(_assignedDate)}'),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pickDate(isDue: true),
                    icon: const Icon(Icons.event_outlined),
                    label: Text('Due: ${_fmt(_dueDate)}'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text('Target Students (leave empty for whole class)', style: textTheme.labelLarge),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              children: students.map((s) {
                final selected = _selectedStudentIds.contains(s.id);
                return FilterChip(
                  label: Text(s.name),
                  selected: selected,
                  onSelected: (val) => setState(() {
                    if (val) {
                      _selectedStudentIds.add(s.id);
                    } else {
                      _selectedStudentIds.remove(s.id);
                    }
                  }),
                );
              }).toList(),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: AppTextField(
                    controller: _attachmentCtrl,
                    label: 'Optional Attachment (filename or URL)',
                    prefixIcon: Icons.attach_file_rounded,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                IconButton.filled(onPressed: _addAttachment, icon: const Icon(Icons.add)),
              ],
            ),
            if (_attachments.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                children: _attachments
                    .map(
                      (a) => Chip(
                        label: Text(a),
                        onDeleted: () => setState(() => _attachments.remove(a)),
                      ),
                    )
                    .toList(),
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Publish immediately'),
              value: _isPublished,
              onChanged: (v) => setState(() => _isPublished = v),
            ),
            const SizedBox(height: AppSpacing.md),
            AppButton(
              label: _isEditing ? 'Save Changes' : 'Save Homework',
              expand: true,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
