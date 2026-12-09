import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/app_routes.dart';
import '../../config/app_theme.dart';
import '../../models/task_model.dart';
import '../../providers/settings_provider.dart';
import '../../providers/task_provider.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/task_card.dart';

class ReminderScreen extends StatelessWidget {
  const ReminderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final TaskProvider taskProvider = context.watch<TaskProvider>();
    final SettingsProvider settings = context.watch<SettingsProvider>();

    final List<TaskModel> overdue = taskProvider.overdueTasks;
    final List<TaskModel> dueToday = taskProvider.dueTodayTasks;
    final List<TaskModel> dueTomorrow = taskProvider.dueTomorrowTasks;
    final List<TaskModel> dueWeek = taskProvider.dueWithinWeekTasks;

    final int urgentTotal = taskProvider.urgentCount;
    final bool hasAnyReminderItem =
        overdue.isNotEmpty ||
        dueToday.isNotEmpty ||
        dueTomorrow.isNotEmpty ||
        dueWeek.isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: const Text('Pengingat Tenggat')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _buildSummaryBanner(context, urgentTotal, settings),
              const SizedBox(height: 18),
              if (!hasAnyReminderItem)
                const EmptyState(
                  icon: Icons.notifications_none_rounded,
                  title: 'Tidak Ada Tenggat Mendesak',
                  subtitle: 'Seluruh tugas dalam 7 hari ke depan telah terkendali dan tidak ada tugas yang terlambat.',
                )
              else ...<Widget>[
                if (overdue.isNotEmpty)
                  _buildUrgencySection(
                    context,
                    title: 'Terlambat Dikumpulkan (${overdue.length})',
                    subtitle: 'Segera selesaikan tugas yang melewati tenggat!',
                    accentColor: AppColors.error,
                    icon: Icons.error_outline_rounded,
                    tasks: overdue,
                    taskProvider: taskProvider,
                  ),
                if (dueToday.isNotEmpty)
                  _buildUrgencySection(
                    context,
                    title: 'Jatuh Tempo Hari Ini (${dueToday.length})',
                    subtitle: 'Batas pengumpulan berakhir hari ini',
                    accentColor: AppColors.warning,
                    icon: Icons.alarm_rounded,
                    tasks: dueToday,
                    taskProvider: taskProvider,
                  ),
                if (dueTomorrow.isNotEmpty)
                  _buildUrgencySection(
                    context,
                    title: 'Jatuh Tempo Besok (${dueTomorrow.length})',
                    subtitle: 'Persiapkan pengumpulan H-1 sebelum tenggat',
                    accentColor: AppColors.secondary,
                    icon: Icons.upcoming_outlined,
                    tasks: dueTomorrow,
                    taskProvider: taskProvider,
                  ),
                if (dueWeek.isNotEmpty)
                  _buildUrgencySection(
                    context,
                    title: '7 Hari Mendatang (${dueWeek.length})',
                    subtitle: 'Agenda tugas minggu ini yang dapat dicicil',
                    accentColor: AppColors.primary,
                    icon: Icons.date_range_outlined,
                    tasks: dueWeek,
                    taskProvider: taskProvider,
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryBanner(
    BuildContext context,
    int urgentTotal,
    SettingsProvider settings,
  ) {
    final Color accent = urgentTotal > 0
        ? AppColors.warning
        : AppColors.success;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    urgentTotal > 0
                        ? Icons.notifications_active_rounded
                        : Icons.verified_rounded,
                    color: accent,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        urgentTotal > 0
                            ? '$urgentTotal Tugas Mendesak Perlu Perhatian'
                            : 'Tidak Ada Tugas Kritis Saat Ini',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        settings.reminderEnabled
                            ? 'Notifikasi lokal aktif (${settings.remindH1Day ? "H-1" : ""}${settings.remindH1Day && settings.remindH1Hour ? " & " : ""}${settings.remindH1Hour ? "1 jam sebelum tenggat" : ""})'
                            : 'Notifikasi lokal saat ini dinonaktifkan di Pengaturan',
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: AppColors.secondaryText),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUrgencySection(
    BuildContext context, {
    required String title,
    required String subtitle,
    required Color accentColor,
    required IconData icon,
    required List<TaskModel> tasks,
    required TaskProvider taskProvider,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(icon, size: 19, color: accentColor),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: accentColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.secondaryText,
            ),
          ),
          const SizedBox(height: 10),
          ...tasks.map(
            (TaskModel task) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: TaskCard(
                task: task,
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    AppRoutes.taskDetail,
                    arguments: task,
                  );
                },
                onToggleComplete: () => taskProvider.toggleTaskCompletion(task),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
