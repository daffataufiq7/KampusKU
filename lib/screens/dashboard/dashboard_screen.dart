import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/app_routes.dart';
import '../../config/app_theme.dart';
import '../../models/holiday_model.dart';
import '../../models/schedule_model.dart';
import '../../models/task_model.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/holiday_provider.dart';
import '../../providers/schedule_provider.dart';
import '../../providers/task_provider.dart';
import '../../utils/date_helper.dart';
import '../../widgets/holiday_banner.dart';
import '../../widgets/loading_state.dart';
import '../../widgets/schedule_card.dart';
import '../../widgets/stat_summary_card.dart';
import '../../widgets/task_card.dart';

class DashboardScreen extends StatelessWidget {
  final ValueChanged<int> onNavigateToTab;

  const DashboardScreen({super.key, required this.onNavigateToTab});

  Future<void> _refreshAll(BuildContext context) async {
    final UserModel? user = context.read<AuthProvider>().currentUser;
    if (user == null) return;
    await Future.wait(<Future<void>>[
      context.read<ScheduleProvider>().loadSchedules(
        user.uid,
        forceRefresh: true,
      ),
      context.read<TaskProvider>().loadTasks(user.uid, forceRefresh: true),
      context
          .read<HolidayProvider>()
          .fetchHolidaysForYear(DateTime.now().year, forceRefresh: true)
          .then((_) {})
          .catchError((_) {}),
    ]);
  }

  Future<void> _openQuickAddSchedule(BuildContext context) async {
    final Object? message = await Navigator.pushNamed(
      context,
      AppRoutes.scheduleForm,
    );
    if (!context.mounted) return;
    if (message is String && message.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: AppColors.success),
      );
    }
  }

  Future<void> _openQuickAddTask(BuildContext context) async {
    final Object? message = await Navigator.pushNamed(
      context,
      AppRoutes.taskForm,
    );
    if (!context.mounted) return;
    if (message is String && message.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: AppColors.success),
      );
    }
  }

  Future<void> _openTaskDetail(BuildContext context, TaskModel task) async {
    final Object? message = await Navigator.pushNamed(
      context,
      AppRoutes.taskDetail,
      arguments: task,
    );
    if (!context.mounted) return;
    if (message is String && message.isNotEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final AuthProvider auth = context.watch<AuthProvider>();
    final ScheduleProvider scheduleProvider = context.watch<ScheduleProvider>();
    final TaskProvider taskProvider = context.watch<TaskProvider>();
    final HolidayProvider holidayProvider = context.watch<HolidayProvider>();

    final UserModel? user = auth.currentUser;
    final DateTime now = DateTime.now();
    final List<ScheduleModel> todaySchedules = scheduleProvider.todaySchedules;
    final List<TaskModel> overdueTasks = taskProvider.overdueTasks;
    final List<TaskModel> nearestTasks = taskProvider.upcomingActiveTasks
        .take(3)
        .toList();
    final HolidayModel? todayHoliday = holidayProvider.holidayOnDate(now);
    final List<HolidayModel> upcomingHolidays =
        holidayProvider.upcomingHolidays;
    final int urgentCount = taskProvider.urgentCount;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Menu Navigasi',
          icon: const Icon(Icons.menu_rounded),
          onPressed: () => Scaffold.maybeOf(context)?.openDrawer(),
        ),
        title: const Text('KampusKu'),
        actions: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Stack(
              alignment: Alignment.center,
              children: <Widget>[
                IconButton(
                  tooltip: 'Pengingat Tenggat',
                  icon: const Icon(Icons.notifications_outlined),
                  onPressed: () {
                    Navigator.pushNamed(context, AppRoutes.reminders);
                  },
                ),
                if (urgentCount > 0)
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1.5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.error,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        urgentCount > 9 ? '9+' : urgentCount.toString(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      body: (scheduleProvider.isLoading && taskProvider.isLoading)
          ? const LoadingState(message: 'Menyiapkan ringkasan akademik Anda...')
          : RefreshIndicator(
              onRefresh: () => _refreshAll(context),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    if (scheduleProvider.isFromCache ||
                        taskProvider.isFromCache) ...<Widget>[
                      _buildOfflineCacheBanner(
                        scheduleProvider.syncNotice ??
                            taskProvider.syncNotice ??
                            'Menampilkan data tersimpan dari cache lokal (SQLite).',
                      ),
                      const SizedBox(height: 12),
                    ],
                    _buildGreetingHeader(context, user, now, taskProvider),
                    const SizedBox(height: 16),
                    _buildStatsGrid(
                      context,
                      todayScheduleCount: todaySchedules.length,
                      activeTaskCount: taskProvider.activeCount,
                      completedTaskCount: taskProvider.completedCount,
                      completionPercentage: taskProvider.completionPercentage,
                    ),
                    const SizedBox(height: 16),
                    _buildQuickActions(context),
                    if (overdueTasks.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 22),
                      _buildSectionHeader(
                        context,
                        title: 'Tugas Terlambat (${overdueTasks.length})',
                        actionLabel: 'Lihat Pengingat',
                        onAction: () =>
                            Navigator.pushNamed(context, AppRoutes.reminders),
                      ),
                      const SizedBox(height: 10),
                      ...overdueTasks
                          .take(2)
                          .map(
                            (TaskModel task) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: TaskCard(
                                task: task,
                                onTap: () => _openTaskDetail(context, task),
                                onToggleComplete: () =>
                                    _toggleTaskSafely(context, task),
                              ),
                            ),
                          ),
                    ],
                    const SizedBox(height: 22),
                    _buildSectionHeader(
                      context,
                      title:
                          'Jadwal Kuliah Hari Ini (${DateHelper.dayName(now.weekday)})',
                      actionLabel: 'Semua Jadwal',
                      onAction: () => onNavigateToTab(1),
                    ),
                    const SizedBox(height: 10),
                    if (todaySchedules.isEmpty)
                      _buildInlineEmptyCard(
                        context,
                        icon: Icons.event_available_rounded,
                        message: 'Tidak ada jadwal perkuliahan hari ini. Gunakan waktu untuk mencicil tugas kuliah!',
                      )
                    else
                      ...todaySchedules.map(
                        (ScheduleModel item) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: ScheduleCard(
                            schedule: item,
                            coincidingHoliday: todayHoliday,
                            onTap: () => onNavigateToTab(1),
                          ),
                        ),
                      ),
                    const SizedBox(height: 22),
                    _buildSectionHeader(
                      context,
                      title: 'Tenggat Tugas Terdekat',
                      actionLabel: 'Semua Tugas',
                      onAction: () => onNavigateToTab(2),
                    ),
                    const SizedBox(height: 10),
                    if (nearestTasks.isEmpty)
                      _buildInlineEmptyCard(
                        context,
                        icon: Icons.task_alt_rounded,
                        message: 'Belum ada tenggat tugas aktif yang mendekat. Semua terkendali!',
                      )
                    else
                      ...nearestTasks.map(
                        (TaskModel task) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: TaskCard(
                            task: task,
                            onTap: () => _openTaskDetail(context, task),
                            onToggleComplete: () =>
                                _toggleTaskSafely(context, task),
                          ),
                        ),
                      ),
                    const SizedBox(height: 22),
                    _buildSectionHeader(
                      context,
                      title: 'Hari Libur Nasional Mendatang',
                      actionLabel: 'Kalender',
                      onAction: () => onNavigateToTab(3),
                    ),
                    const SizedBox(height: 10),
                    if (holidayProvider.isLoading && upcomingHolidays.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Center(child: CircularProgressIndicator()),
                      )
                    else if (upcomingHolidays.isEmpty)
                      _buildInlineEmptyCard(
                        context,
                        icon: Icons.calendar_today_outlined,
                        message: holidayProvider.errorMessage != null
                            ? 'Data hari libur belum dapat dimuat dari REST API. Tarik layar ke bawah untuk mencoba lagi.'
                            : 'Tidak ada sisa hari libur nasional yang tercatat pada periode ini.',
                      )
                    else
                      ...upcomingHolidays
                          .take(2)
                          .map(
                            (HolidayModel holiday) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: HolidayBanner(
                                holiday: holiday,
                                onTap: () => onNavigateToTab(3),
                              ),
                            ),
                          ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
    );
  }

  Future<void> _toggleTaskSafely(BuildContext context, TaskModel task) async {
    try {
      await context.read<TaskProvider>().toggleTaskCompletion(task);
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: AppColors.error),
      );
    }
  }

  Widget _buildOfflineCacheBanner(String message) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: <Widget>[
          const Icon(
            Icons.wifi_off_rounded,
            size: 18,
            color: AppColors.warning,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppColors.warning,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGreetingHeader(
    BuildContext context,
    UserModel? user,
    DateTime now,
    TaskProvider taskProvider,
  ) {
    final String firstName = (user?.name.trim().isNotEmpty ?? false)
        ? user!.name
        : 'Mahasiswa';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '${DateHelper.greetingByTime(now)},',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      firstName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              CircleAvatar(
                radius: 22,
                backgroundColor: Colors.white.withValues(alpha: 0.18),
                child: Text(
                  user?.initials ?? 'M',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Icon(
                Icons.today_rounded,
                size: 15,
                color: Colors.white.withValues(alpha: 0.85),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  DateHelper.formatFullDate(now),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: taskProvider.completionRate,
              minHeight: 8,
              backgroundColor: Colors.white.withValues(alpha: 0.18),
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.success,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Progres Penyelesaian Tugas: ${taskProvider.completionPercentage}% (${taskProvider.completedCount}/${taskProvider.totalCount} tugas)',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid(
    BuildContext context, {
    required int todayScheduleCount,
    required int activeTaskCount,
    required int completedTaskCount,
    required int completionPercentage,
  }) {
    final double screenWidth = MediaQuery.sizeOf(context).width;
    final bool isWide = screenWidth >= 640;

    if (isWide) {
      return Row(
        children: <Widget>[
          Expanded(
            child: StatSummaryCard(
              label: 'Kuliah Hari Ini',
              value: todayScheduleCount.toString(),
              icon: Icons.class_outlined,
              accentColor: AppColors.primary,
              onTap: () => onNavigateToTab(1),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: StatSummaryCard(
              label: 'Tugas Aktif',
              value: activeTaskCount.toString(),
              icon: Icons.pending_actions_rounded,
              accentColor: AppColors.warning,
              onTap: () => onNavigateToTab(2),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: StatSummaryCard(
              label: 'Tugas Selesai',
              value: completedTaskCount.toString(),
              icon: Icons.task_alt_rounded,
              accentColor: AppColors.success,
              onTap: () => onNavigateToTab(2),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: StatSummaryCard(
              label: 'Penyelesaian',
              value: '$completionPercentage%',
              icon: Icons.pie_chart_outline_rounded,
              accentColor: AppColors.secondary,
              onTap: () => onNavigateToTab(2),
            ),
          ),
        ],
      );
    }

    return Column(
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: StatSummaryCard(
                label: 'Kuliah Hari Ini',
                value: todayScheduleCount.toString(),
                icon: Icons.class_outlined,
                accentColor: AppColors.primary,
                onTap: () => onNavigateToTab(1),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StatSummaryCard(
                label: 'Tugas Aktif',
                value: activeTaskCount.toString(),
                icon: Icons.pending_actions_rounded,
                accentColor: AppColors.warning,
                onTap: () => onNavigateToTab(2),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: <Widget>[
            Expanded(
              child: StatSummaryCard(
                label: 'Tugas Selesai',
                value: completedTaskCount.toString(),
                icon: Icons.task_alt_rounded,
                accentColor: AppColors.success,
                onTap: () => onNavigateToTab(2),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StatSummaryCard(
                label: 'Penyelesaian',
                value: '$completionPercentage%',
                icon: Icons.pie_chart_outline_rounded,
                accentColor: AppColors.secondary,
                onTap: () => onNavigateToTab(2),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(46),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () => _openQuickAddSchedule(context),
            icon: const Icon(Icons.add_box_outlined, size: 19),
            label: const Text('Tambah Jadwal'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(46),
            ),
            onPressed: () => _openQuickAddTask(context),
            icon: const Icon(Icons.add_task_rounded, size: 19),
            label: const Text('Tambah Tugas'),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(
    BuildContext context, {
    required String title,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
        if (actionLabel != null && onAction != null)
          TextButton(
            style: TextButton.styleFrom(
              visualDensity: VisualDensity.compact,
              padding: const EdgeInsets.symmetric(horizontal: 8),
            ),
            onPressed: onAction,
            child: Text(actionLabel),
          ),
      ],
    );
  }

  Widget _buildInlineEmptyCard(
    BuildContext context, {
    required IconData icon,
    required String message,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: <Widget>[
            Icon(icon, color: AppColors.secondaryText, size: 24),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: AppColors.secondaryText),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
