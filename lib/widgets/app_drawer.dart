import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/app_routes.dart';
import '../config/app_theme.dart';
import '../models/user_model.dart';
import '../providers/auth_provider.dart';
import '../providers/schedule_provider.dart';
import '../providers/task_provider.dart';
import '../utils/app_constants.dart';
import 'confirm_dialog.dart';

class AppDrawer extends StatelessWidget {
  final ValueChanged<int> onSelectTab;
  final int currentTabIndex;

  const AppDrawer({
    super.key,
    required this.onSelectTab,
    required this.currentTabIndex,
  });

  @override
  Widget build(BuildContext context) {
    final AuthProvider auth = context.watch<AuthProvider>();
    final TaskProvider tasks = context.watch<TaskProvider>();
    final UserModel? user = auth.currentUser;

    return Drawer(
      child: SafeArea(
        top: false,
        child: Column(
          children: <Widget>[
            Container(
              width: double.infinity,
              padding: EdgeInsets.only(
                top: MediaQuery.paddingOf(context).top + 20,
                left: 20,
                right: 20,
                bottom: 20,
              ),
              decoration: const BoxDecoration(color: AppColors.primary),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: Colors.white,
                    child: Text(
                      user?.initials ?? 'M',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    user?.name ?? 'Mahasiswa KampusKu',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${user?.nim ?? '-'} • ${user?.studyProgram ?? AppConstants.departmentName}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: <Widget>[
                  _buildDrawerItem(
                    context: context,
                    icon: Icons.dashboard_outlined,
                    label: 'Beranda',
                    selected: currentTabIndex == 0,
                    onTap: () {
                      Navigator.pop(context);
                      onSelectTab(0);
                    },
                  ),
                  _buildDrawerItem(
                    context: context,
                    icon: Icons.calendar_view_week_outlined,
                    label: 'Jadwal Kuliah',
                    selected: currentTabIndex == 1,
                    onTap: () {
                      Navigator.pop(context);
                      onSelectTab(1);
                    },
                  ),
                  _buildDrawerItem(
                    context: context,
                    icon: Icons.assignment_outlined,
                    label: 'Daftar Tugas',
                    selected: currentTabIndex == 2,
                    onTap: () {
                      Navigator.pop(context);
                      onSelectTab(2);
                    },
                  ),
                  _buildDrawerItem(
                    context: context,
                    icon: Icons.calendar_month_outlined,
                    label: 'Kalender Akademik',
                    selected: currentTabIndex == 3,
                    onTap: () {
                      Navigator.pop(context);
                      onSelectTab(3);
                    },
                  ),
                  _buildDrawerItem(
                    context: context,
                    icon: Icons.notifications_active_outlined,
                    label: 'Pengingat Tenggat',
                    trailingBadge: tasks.urgentCount,
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(context, AppRoutes.reminders);
                    },
                  ),
                  _buildDrawerItem(
                    context: context,
                    icon: Icons.person_outline_rounded,
                    label: 'Profil & Pengaturan',
                    selected: currentTabIndex == 4,
                    onTap: () {
                      Navigator.pop(context);
                      onSelectTab(4);
                    },
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.logout_rounded, color: AppColors.error),
              title: const Text(
                'Keluar Akun',
                style: TextStyle(
                  color: AppColors.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
              onTap: () async {
                final bool confirmed = await ConfirmDialog.show(
                  context: context,
                  title: 'Keluar dari KampusKu?',
                  message: 'Anda perlu masuk kembali untuk mengakses jadwal dan tugas kuliah.',
                  confirmLabel: 'Keluar',
                );
                if (!confirmed || !context.mounted) return;
                context.read<ScheduleProvider>().clearState();
                context.read<TaskProvider>().clearState();
                await context.read<AuthProvider>().logout();
                if (!context.mounted) return;
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  AppRoutes.login,
                  (Route<dynamic> route) => false,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerItem({
    required BuildContext context,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool selected = false,
    int trailingBadge = 0,
  }) {
    final Color primary = Theme.of(context).colorScheme.primary;
    return ListTile(
      selected: selected,
      selectedTileColor: primary.withValues(alpha: 0.08),
      leading: Icon(icon, color: selected ? primary : null),
      title: Text(
        label,
        style: TextStyle(
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
        ),
      ),
      trailing: trailingBadge > 0
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.error,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                trailingBadge.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            )
          : null,
      onTap: onTap,
    );
  }
}
