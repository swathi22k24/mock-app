import 'package:material_ui/material_ui.dart';

import '../../core/enums.dart';
import '../../providers/auth_provider.dart';
import '../../providers/student_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_card.dart';
import '../../widgets/status_badge.dart';
import '../account/account_settings_screen.dart';
import '../students/student_list_screen.dart';

class TeacherDashboardScreen extends StatelessWidget {
  const TeacherDashboardScreen({
    super.key,
    required this.authProvider,
    required this.studentProvider,
  });

  final AuthProvider authProvider;
  final StudentProvider studentProvider;

  @override
  Widget build(BuildContext context) {
    // Backend-level role guard: throws if non-teacher attempts access.
    authProvider.assertRole(UserRole.teacher);
    final user = authProvider.currentUser!;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Teacher Dashboard'),
        actions: [
          IconButton(
            tooltip: 'Account settings',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => AccountSettingsScreen(authProvider: authProvider),
              ),
            ),
            icon: const Icon(Icons.manage_accounts_outlined),
          ),
          IconButton(
            tooltip: 'Sign out',
            onPressed: authProvider.logout,
            icon: const Icon(Icons.logout_rounded),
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
                const StatusBadge(label: 'Teacher Portal', tone: StatusTone.info),
                const SizedBox(height: AppSpacing.sm),
                Text('Welcome, ${user.name}', style: textTheme.titleLarge),
                const SizedBox(height: 4),
                Text(user.email, style: textTheme.bodyMedium),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppCard(
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => StudentListScreen(
                  currentUser: user,
                  studentProvider: studentProvider,
                ),
              ),
            ),
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.groups_rounded),
              title: const Text('Student Profiles'),
              subtitle: const Text('Add, edit, and view student records'),
              trailing: const Icon(Icons.chevron_right_rounded),
            ),
          ),
        ],
      ),
    );
  }
}
