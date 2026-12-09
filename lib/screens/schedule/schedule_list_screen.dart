import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/app_routes.dart';
import '../../config/app_theme.dart';
import '../../models/holiday_model.dart';
import '../../models/schedule_model.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/holiday_provider.dart';
import '../../providers/schedule_provider.dart';
import '../../utils/date_helper.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/loading_state.dart';
import '../../widgets/schedule_card.dart';

class ScheduleListScreen extends StatelessWidget {
  const ScheduleListScreen({super.key});

  Future<void> _openForm(
    BuildContext context, {
    ScheduleModel? existing,
  }) async {
    final Object? result = await Navigator.pushNamed(
      context,
      AppRoutes.scheduleForm,
      arguments: existing,
    );

    if (!context.mounted) return;
    if (result is String && result.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result), backgroundColor: AppColors.success),
      );
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    ScheduleModel schedule,
  ) async {
    final bool confirmed = await ConfirmDialog.show(
      context: context,
      title: 'Hapus Jadwal Kuliah?',
      message:
          'Jadwal "${schedule.courseName}" (${schedule.dayName}, ${schedule.timeRange}) akan dihapus secara permanen.',
      confirmLabel: 'Hapus',
    );
    if (!confirmed || !context.mounted) return;

    final UserModel? user = context.read<AuthProvider>().currentUser;
    if (user == null) return;

    try {
      await context.read<ScheduleProvider>().deleteSchedule(
        user.uid,
        schedule.id,
      );
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Jadwal perkuliahan berhasil dihapus.'),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: AppColors.error),
      );
    }
  }

  void _showScheduleDetailSheet(
    BuildContext context,
    ScheduleModel schedule,
    HolidayModel? coincidingHoliday,
  ) {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: Color(schedule.color),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        schedule.courseName,
                        style: Theme.of(sheetContext).textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _detailRow(
                  Icons.calendar_today_outlined,
                  'Hari & Jam',
                  '${schedule.dayName} • ${schedule.timeRange}',
                ),
                const SizedBox(height: 8),
                _detailRow(
                  Icons.person_outline_rounded,
                  'Dosen Pengampu',
                  schedule.lecturer,
                ),
                const SizedBox(height: 8),
                _detailRow(
                  Icons.meeting_room_outlined,
                  'Ruang Kelas',
                  schedule.classroom,
                ),
                if (schedule.notes != null &&
                    schedule.notes!.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 8),
                  _detailRow(Icons.notes_rounded, 'Catatan', schedule.notes!),
                ],
                if (coincidingHoliday != null) ...<Widget>[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Minggu ini (${DateHelper.formatShortDate(coincidingHoliday.date)}) bertepatan dengan ${coincidingHoliday.categoryLabel}: ${coincidingHoliday.name}. Kelas tidak otomatis dihapus; pastikan konfirmasi jadwal pengganti dengan dosen.',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.warning,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.pop(sheetContext);
                          _confirmDelete(context, schedule);
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.error,
                          side: const BorderSide(color: AppColors.error),
                        ),
                        icon: const Icon(Icons.delete_outline, size: 18),
                        label: const Text('Hapus'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(sheetContext);
                          _openForm(context, existing: schedule);
                        },
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        label: const Text('Edit Jadwal'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, size: 18, color: AppColors.secondaryText),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: AppColors.secondaryText,
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final ScheduleProvider provider = context.watch<ScheduleProvider>();
    final HolidayProvider holidayProvider = context.watch<HolidayProvider>();
    final UserModel? user = context.watch<AuthProvider>().currentUser;
    final int selectedDay = provider.selectedDayFilter;

    return Scaffold(
      appBar: AppBar(
        title: Text('Jadwal Kuliah (${provider.allSchedules.length})'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Segarkan Jadwal',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: user == null
                ? null
                : () => provider.loadSchedules(user.uid, forceRefresh: true),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_schedule',
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Jadwal Baru'),
      ),
      body: Column(
        children: <Widget>[
          _buildDayFilterBar(context, provider),
          const Divider(height: 1),
          Expanded(
            child: provider.isLoading
                ? const LoadingState(message: 'Memuat jadwal perkuliahan...')
                : _buildScheduleBody(
                    context,
                    provider,
                    holidayProvider,
                    selectedDay,
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildDayFilterBar(BuildContext context, ScheduleProvider provider) {
    final List<(int, String)> filters = <(int, String)>[
      (0, 'Mingguan'),
      (1, 'Senin'),
      (2, 'Selasa'),
      (3, 'Rabu'),
      (4, 'Kamis'),
      (5, 'Jumat'),
      (6, 'Sabtu'),
      (7, 'Minggu'),
    ];

    return Container(
      color: Theme.of(context).cardTheme.color,
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: filters.map(((int, String) entry) {
            final bool isSelected = provider.selectedDayFilter == entry.$1;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(entry.$2),
                selected: isSelected,
                onSelected: (_) => provider.setDayFilter(entry.$1),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildScheduleBody(
    BuildContext context,
    ScheduleProvider provider,
    HolidayProvider holidayProvider,
    int selectedDay,
  ) {
    if (provider.allSchedules.isEmpty) {
      return EmptyState(
        icon: Icons.calendar_view_week_rounded,
        title: 'Belum Ada Jadwal Kuliah',
        subtitle: 'Tambahkan jadwal perkuliahan mingguan Anda agar terpantau di Beranda dan Kalender Akademik.',
        actionLabel: 'Tambah Jadwal Pertama',
        onAction: () => _openForm(context),
      );
    }

    if (selectedDay == 0) {
      final Map<int, List<ScheduleModel>> grouped =
          provider.weeklyGroupedSchedules;
      final List<int> activeDays = grouped.keys.toList()..sort();

      return ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
        itemCount: activeDays.length,
        itemBuilder: (BuildContext context, int idx) {
          final int day = activeDays[idx];
          final List<ScheduleModel> dayItems = grouped[day]!;
          final DateTime dateInWeek = DateHelper.dateForWeekdayInCurrentWeek(
            day,
          );
          final HolidayModel? holiday = holidayProvider.holidayOnDate(
            dateInWeek,
          );

          return Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Text(
                      DateHelper.dayName(day),
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${dayItems.length} Kelas',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ...dayItems.map(
                  (ScheduleModel item) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: ScheduleCard(
                      schedule: item,
                      coincidingHoliday: holiday,
                      onTap: () =>
                          _showScheduleDetailSheet(context, item, holiday),
                      onEdit: () => _openForm(context, existing: item),
                      onDelete: () => _confirmDelete(context, item),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      );
    }

    final List<ScheduleModel> daySchedules = provider.filteredSchedules;
    if (daySchedules.isEmpty) {
      return EmptyState(
        icon: Icons.event_busy_outlined,
        title: 'Tidak Ada Jadwal Hari ${DateHelper.dayName(selectedDay)}',
        subtitle: 'Anda belum memiliki jadwal perkuliahan pada hari ini.',
        actionLabel: 'Tambah Jadwal',
        onAction: () => _openForm(context),
      );
    }

    final DateTime dateInWeek = DateHelper.dateForWeekdayInCurrentWeek(
      selectedDay,
    );
    final HolidayModel? holiday = holidayProvider.holidayOnDate(dateInWeek);

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
      itemCount: daySchedules.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (BuildContext context, int index) {
        final ScheduleModel item = daySchedules[index];
        return ScheduleCard(
          schedule: item,
          coincidingHoliday: holiday,
          onTap: () => _showScheduleDetailSheet(context, item, holiday),
          onEdit: () => _openForm(context, existing: item),
          onDelete: () => _confirmDelete(context, item),
        );
      },
    );
  }
}
