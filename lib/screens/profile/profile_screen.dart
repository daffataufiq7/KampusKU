import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../config/app_routes.dart';
import '../../config/app_theme.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/schedule_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/task_provider.dart';
import '../../utils/app_constants.dart';
import '../../utils/validators.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _showEditProfileDialog(
    BuildContext context,
    UserModel user,
  ) async {
    final TextEditingController nameCtrl = TextEditingController(
      text: user.name,
    );
    final TextEditingController nimCtrl = TextEditingController(
      text: user.nim == '-' ? '' : user.nim,
    );
    String selectedProdi =
        AppConstants.studyPrograms.contains(user.studyProgram)
        ? user.studyProgram
        : AppConstants.studyPrograms.first;
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();

    final bool? updated = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (BuildContext ctx, StateSetter setModalState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: const Text(
                'Edit Profil Akademik',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      CustomTextField(
                        controller: nameCtrl,
                        label: 'Nama Lengkap',
                        prefixIcon: Icons.badge_outlined,
                        validator: Validators.validateName,
                      ),
                      const SizedBox(height: 12),
                      CustomTextField(
                        controller: nimCtrl,
                        label: 'NIM',
                        prefixIcon: Icons.numbers_rounded,
                        keyboardType: TextInputType.number,
                        inputFormatters: <TextInputFormatter>[
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: Validators.validateNim,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: selectedProdi,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Program Studi',
                          prefixIcon: Icon(Icons.school_outlined, size: 20),
                        ),
                        items: AppConstants.studyPrograms
                            .map(
                              (String p) => DropdownMenuItem<String>(
                                value: p,
                                child: Text(p, overflow: TextOverflow.ellipsis),
                              ),
                            )
                            .toList(),
                        onChanged: (String? val) {
                          if (val != null) {
                            setModalState(() => selectedProdi = val);
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actions: <Widget>[
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(96, 42),
                  ),
                  onPressed: () async {
                    if (!formKey.currentState!.validate()) return;
                    final bool ok = await context
                        .read<AuthProvider>()
                        .updateProfile(
                          name: nameCtrl.text.trim(),
                          nim: nimCtrl.text.trim(),
                          studyProgram: selectedProdi,
                        );
                    if (!dialogContext.mounted) return;
                    Navigator.pop(dialogContext, ok);
                  },
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );

    nameCtrl.dispose();
    nimCtrl.dispose();

    if (!context.mounted || updated == null) return;
    if (updated) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Profil akademik berhasil diperbarui di Firestore.'),
          backgroundColor: AppColors.success,
        ),
      );
    } else {
      final String err =
          context.read<AuthProvider>().errorMessage ??
          'Gagal memperbarui profil.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(err), backgroundColor: AppColors.error),
      );
    }
  }

  void _showAboutAppDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            AppConstants.appFullTitle,
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Text(
                  '${AppConstants.appTagline}\nVersi ${AppConstants.appVersion}',
                  style: TextStyle(color: AppColors.secondaryText),
                ),
                const SizedBox(height: 12),
                const Text(
                  '${AppConstants.courseInfo}\n${AppConstants.departmentName}\n${AppConstants.universityName}',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                ),
                const Divider(height: 22),
                const Text(
                  'Pengembang (${AppConstants.groupName}):',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                ...AppConstants.groupMembers.map(
                  (Map<String, String> m) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(
                      '• ${m['name']} (${m['nim']})\n  ${m['role']}',
                      style: const TextStyle(fontSize: 12.5, height: 1.35),
                    ),
                  ),
                ),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Tutup'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final bool confirmed = await ConfirmDialog.show(
      context: context,
      title: 'Konfirmasi Keluar',
      message: 'Apakah Anda yakin ingin keluar dari akun KampusKu saat ini?',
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
  }

  @override
  Widget build(BuildContext context) {
    final AuthProvider auth = context.watch<AuthProvider>();
    final ScheduleProvider scheduleProvider = context.watch<ScheduleProvider>();
    final TaskProvider taskProvider = context.watch<TaskProvider>();
    final SettingsProvider settings = context.watch<SettingsProvider>();
    final UserModel? user = auth.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text('Profil & Pengaturan')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: <Widget>[
                      CircleAvatar(
                        radius: 38,
                        backgroundColor: AppColors.primary,
                        child: Text(
                          user?.initials ?? 'M',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        user?.name ?? 'Mahasiswa',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'NIM: ${user?.nim ?? '-'}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.secondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        user?.studyProgram ?? AppConstants.departmentName,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.secondaryText,
                          fontSize: 13.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        user?.email ?? '-',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.secondaryText,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton.icon(
                        onPressed: user == null
                            ? null
                            : () => _showEditProfileDialog(context, user),
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        label: const Text('Edit Informasi Profil'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Statistik Aktivitas Akademik',
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 16,
                    horizontal: 12,
                  ),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: _statColumn(
                          'Mata Kuliah',
                          scheduleProvider.allSchedules.length.toString(),
                        ),
                      ),
                      Container(width: 1, height: 36, color: AppColors.border),
                      Expanded(
                        child: _statColumn(
                          'Tugas Aktif',
                          taskProvider.activeCount.toString(),
                        ),
                      ),
                      Container(width: 1, height: 36, color: AppColors.border),
                      Expanded(
                        child: _statColumn(
                          'Tugas Selesai',
                          taskProvider.completedCount.toString(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Pengaturan Aplikasi (SharedPreferences)',
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              Card(
                child: Column(
                  children: <Widget>[
                    SwitchListTile(
                      secondary: const Icon(Icons.dark_mode_outlined),
                      title: const Text(
                        'Tema Gelap (Dark Mode)',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: const Text(
                        'Menyimpan preferensi tema antarmuka secara lokal',
                      ),
                      value: settings.isDarkMode,
                      onChanged: settings.toggleDarkMode,
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      secondary: const Icon(
                        Icons.notifications_active_outlined,
                      ),
                      title: const Text(
                        'Aktifkan Pengingat Tenggat',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: const Text(
                        'Notifikasi pengingat H-1 dan 1 jam sebelum tenggat',
                      ),
                      value: settings.reminderEnabled,
                      onChanged: (bool val) async {
                        await settings.setReminderEnabled(val);
                        if (!context.mounted) return;
                        await context
                            .read<TaskProvider>()
                            .syncReminderPreferences(
                              enabled: settings.reminderEnabled,
                              remindH1Day: settings.remindH1Day,
                              remindH1Hour: settings.remindH1Hour,
                            );
                      },
                    ),
                    if (settings.reminderEnabled) ...<Widget>[
                      const Divider(height: 1),
                      SwitchListTile(
                        contentPadding: const EdgeInsets.only(
                          left: 56,
                          right: 16,
                        ),
                        title: const Text('Pengingat H-1 (24 Jam Sebelum)'),
                        value: settings.remindH1Day,
                        onChanged: (bool val) async {
                          await settings.setRemindH1Day(val);
                          if (!context.mounted) return;
                          await context
                              .read<TaskProvider>()
                              .syncReminderPreferences(
                                enabled: settings.reminderEnabled,
                                remindH1Day: settings.remindH1Day,
                                remindH1Hour: settings.remindH1Hour,
                              );
                        },
                      ),
                      SwitchListTile(
                        contentPadding: const EdgeInsets.only(
                          left: 56,
                          right: 16,
                        ),
                        title: const Text('Pengingat 1 Jam Sebelum Tenggat'),
                        value: settings.remindH1Hour,
                        onChanged: (bool val) async {
                          await settings.setRemindH1Hour(val);
                          if (!context.mounted) return;
                          await context
                              .read<TaskProvider>()
                              .syncReminderPreferences(
                                enabled: settings.reminderEnabled,
                                remindH1Day: settings.remindH1Day,
                                remindH1Hour: settings.remindH1Hour,
                              );
                        },
                      ),
                    ],
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.info_outline_rounded),
                      title: const Text(
                        'Informasi Aplikasi & Kelompok 6',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      subtitle: const Text(
                        '${AppConstants.appName} v${AppConstants.appVersion} • TIN6145 UNY',
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => _showAboutAppDialog(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              CustomButton(
                label: 'Keluar dari Akun',
                icon: Icons.logout_rounded,
                isOutlined: true,
                foregroundColor: AppColors.error,
                onPressed: () => _confirmLogout(context),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statColumn(String label, String value) {
    return Column(
      children: <Widget>[
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 12, color: AppColors.secondaryText),
        ),
      ],
    );
  }
}
