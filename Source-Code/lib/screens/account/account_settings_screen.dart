import 'package:material_ui/material_ui.dart';

import '../../core/enums.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_dialog.dart';
import '../../widgets/app_text_field.dart';

class AccountSettingsScreen extends StatefulWidget {
  const AccountSettingsScreen({super.key, required this.authProvider});

  final AuthProvider authProvider;

  @override
  State<AccountSettingsScreen> createState() => _AccountSettingsScreenState();
}

class _AccountSettingsScreenState extends State<AccountSettingsScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _profileController;
  late String _language;

  @override
  void initState() {
    super.initState();
    final user = widget.authProvider.currentUser!;
    _nameController = TextEditingController(text: user.name);
    _phoneController = TextEditingController(text: user.phoneNumber);
    _profileController = TextEditingController(text: user.profileDetail);
    _language = user.preferredLanguage;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _profileController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final ok = await widget.authProvider.updateProfile(
      name: _nameController.text,
      phoneNumber: _phoneController.text,
      profileDetail: _profileController.text,
      preferredLanguage: _language,
    );
    if (ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Account settings saved.')),
      );
    }
  }

  Future<void> _confirmLogout() async {
    final confirmed = await showAppConfirmDialog(
      context,
      title: 'Sign out',
      message: 'Are you sure you want to sign out of ClassConnect?',
      confirmLabel: 'Sign out',
      isDestructive: true,
    );
    if (confirmed && mounted) {
      await widget.authProvider.logout();
      if (mounted) Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.authProvider.currentUser!;
    final isTeacher = user.role == UserRole.teacher;

    return Scaffold(
      appBar: AppBar(title: const Text('Account Settings')),
      body: ListenableBuilder(
        listenable: widget.authProvider,
        builder: (context, _) {
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    AppTextField(
                      controller: _nameController,
                      label: 'Full Name',
                      prefixIcon: Icons.person_outline,
                      validator: (v) => (v ?? '').trim().isEmpty ? 'Name is required' : null,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      controller: _phoneController,
                      label: 'Phone Number',
                      prefixIcon: Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppTextField(
                      controller: _profileController,
                      label: isTeacher ? 'Subject & Grade' : 'Child Name & Grade',
                      prefixIcon: isTeacher ? Icons.menu_book_outlined : Icons.child_care_outlined,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    DropdownButtonFormField<String>(
                      initialValue: _language,
                      decoration: const InputDecoration(
                        labelText: 'Preferred Language',
                        prefixIcon: Icon(Icons.translate_rounded),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'en', child: Text('English')),
                        DropdownMenuItem(value: 'hi', child: Text('Hindi')),
                        DropdownMenuItem(value: 'ta', child: Text('Tamil')),
                        DropdownMenuItem(value: 'es', child: Text('Spanish')),
                      ],
                      onChanged: (val) {
                        if (val != null) setState(() => _language = val);
                      },
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    AppButton(
                      label: 'Save Changes',
                      expand: true,
                      isLoading: widget.authProvider.isLoading,
                      onPressed: _save,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    AppButton(
                      label: 'Sign Out',
                      variant: AppButtonVariant.secondary,
                      icon: Icons.logout_rounded,
                      expand: true,
                      onPressed: _confirmLogout,
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
