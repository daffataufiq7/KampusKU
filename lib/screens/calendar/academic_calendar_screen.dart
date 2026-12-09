import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../config/app_routes.dart';
import '../../config/app_theme.dart';
import '../../models/holiday_model.dart';
import '../../models/schedule_model.dart';
import '../../models/task_model.dart';
import '../../providers/holiday_provider.dart';
import '../../providers/schedule_provider.dart';
import '../../providers/task_provider.dart';
import '../../utils/date_helper.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/error_state.dart';
import '../../widgets/holiday_banner.dart';
import '../../widgets/loading_state.dart';
import '../../widgets/schedule_card.dart';
import '../../widgets/task_card.dart';

class AcademicCalendarScreen extends StatefulWidget {
  const AcademicCalendarScreen({super.key});

  @override
  State<AcademicCalendarScreen> createState() => _AcademicCalendarScreenState();
}

class _AcademicCalendarScreenState extends State<AcademicCalendarScreen> {
  late DateTime _focusedDay;
  late DateTime _selectedDay;
  late int _holidayYear;

  /// Future disimpan pada variabel state sesuai best practice Lab Sheet Job 11
  /// agar `FutureBuilder` tidak memicu request HTTP berulang saat layar rebuild.
  late Future<List<HolidayModel>> _holidaysFuture;

  @override
  void initState() {
    super.initState();
    final DateTime today = DateHelper.dateOnly(DateTime.now());
    _focusedDay = today;
    _selectedDay = today;
    _holidayYear = today.year;
    _holidaysFuture = context.read<HolidayProvider>().fetchHolidaysForYear(
      _holidayYear,
    );
  }

  void _reloadHolidays({int? year, bool forceRefresh = false}) {
    final int targetYear = year ?? _holidayYear;
    setState(() {
      _holidayYear = targetYear;
      _holidaysFuture = context.read<HolidayProvider>().fetchHolidaysForYear(
        targetYear,
        forceRefresh: forceRefresh,
      );
    });
  }

  void _jumpToToday() {
    final DateTime today = DateHelper.dateOnly(DateTime.now());
    setState(() {
      _focusedDay = today;
      _selectedDay = today;
    });
    if (_holidayYear != today.year) {
      _reloadHolidays(year: today.year);
    }
  }

  List<String> _markersForDay(
    DateTime day,
    ScheduleProvider scheduleProvider,
    TaskProvider taskProvider,
    HolidayProvider holidayProvider,
  ) {
    final List<String> markers = <String>[];
    if (holidayProvider.holidayOnDate(day) != null) {
      markers.add('holiday');
    }
    if (taskProvider.tasksForDate(day).isNotEmpty) {
      markers.add('task');
    }
    if (scheduleProvider.schedulesForDay(day.weekday).isNotEmpty) {
      markers.add('schedule');
    }
    return markers;
  }

  @override
  Widget build(BuildContext context) {
    final ScheduleProvider scheduleProvider = context.watch<ScheduleProvider>();
    final TaskProvider taskProvider = context.watch<TaskProvider>();
    final HolidayProvider holidayProvider = context.watch<HolidayProvider>();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Kalender Akademik'),
          actions: <Widget>[
            IconButton(
              tooltip: 'Kembali ke Hari Ini',
              icon: const Icon(Icons.today_rounded),
              onPressed: _jumpToToday,
            ),
            IconButton(
              tooltip: 'Muat Ulang API Hari Libur',
              icon: const Icon(Icons.refresh_rounded),
              onPressed: () => _reloadHolidays(forceRefresh: true),
            ),
          ],
          bottom: const TabBar(
            tabs: <Widget>[
              Tab(
                icon: Icon(Icons.calendar_month_outlined, size: 19),
                text: 'Kalender Bulanan',
              ),
              Tab(
                icon: Icon(Icons.celebration_outlined, size: 19),
                text: 'Hari Libur Nasional',
              ),
            ],
          ),
        ),
        body: TabBarView(
          children: <Widget>[
            _buildMonthlyCalendarTab(
              context,
              scheduleProvider,
              taskProvider,
              holidayProvider,
            ),
            _buildNationalHolidayListTab(context),
          ],
        ),
      ),
    );
  }

  Widget _buildMonthlyCalendarTab(
    BuildContext context,
    ScheduleProvider scheduleProvider,
    TaskProvider taskProvider,
    HolidayProvider holidayProvider,
  ) {
    final HolidayModel? selectedHoliday = holidayProvider.holidayOnDate(
      _selectedDay,
    );
    final List<TaskModel> selectedTasks = taskProvider.tasksForDate(
      _selectedDay,
    );
    final List<ScheduleModel> selectedSchedules = scheduleProvider
        .schedulesForDay(_selectedDay.weekday);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
              child: Column(
                children: <Widget>[
                  TableCalendar<String>(
                    locale: 'id_ID',
                    firstDay: DateTime(2024, 1, 1),
                    lastDay: DateTime(2030, 12, 31),
                    focusedDay: _focusedDay,
                    startingDayOfWeek: StartingDayOfWeek.monday,
                    availableCalendarFormats: const <CalendarFormat, String>{
                      CalendarFormat.month: 'Bulan',
                    },
                    selectedDayPredicate: (DateTime day) =>
                        DateHelper.isSameDay(day, _selectedDay),
                    eventLoader: (DateTime day) => _markersForDay(
                      day,
                      scheduleProvider,
                      taskProvider,
                      holidayProvider,
                    ),
                    onDaySelected: (DateTime selected, DateTime focused) {
                      setState(() {
                        _selectedDay = DateHelper.dateOnly(selected);
                        _focusedDay = DateHelper.dateOnly(focused);
                      });
                    },
                    onPageChanged: (DateTime focused) {
                      _focusedDay = DateHelper.dateOnly(focused);
                      if (focused.year != _holidayYear) {
                        _reloadHolidays(year: focused.year);
                      }
                    },
                    headerStyle: const HeaderStyle(
                      formatButtonVisible: false,
                      titleCentered: true,
                      titleTextStyle: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    calendarStyle: CalendarStyle(
                      todayDecoration: BoxDecoration(
                        color: AppColors.secondary.withValues(alpha: 0.22),
                        shape: BoxShape.circle,
                      ),
                      todayTextStyle: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w800,
                      ),
                      selectedDecoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    calendarBuilders: CalendarBuilders<String>(
                      markerBuilder:
                          (
                            BuildContext context,
                            DateTime date,
                            List<String> events,
                          ) {
                            if (events.isEmpty) return null;
                            return Positioned(
                              bottom: 3,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: events.map((String type) {
                                  final Color dotColor = switch (type) {
                                    'holiday' => AppColors.error,
                                    'task' => AppColors.warning,
                                    _ => AppColors.secondary,
                                  };
                                  return Container(
                                    width: 6,
                                    height: 6,
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 1.5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: dotColor,
                                      shape: BoxShape.circle,
                                    ),
                                  );
                                }).toList(),
                              ),
                            );
                          },
                    ),
                  ),
                  const Divider(height: 16),
                  Wrap(
                    spacing: 16,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: <Widget>[
                      _legendItem(AppColors.secondary, 'Jadwal Kuliah'),
                      _legendItem(AppColors.warning, 'Tenggat Tugas'),
                      _legendItem(AppColors.error, 'Hari Libur Nasional'),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Agenda ${DateHelper.formatFullDate(_selectedDay)}',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          if (selectedHoliday == null &&
              selectedTasks.isEmpty &&
              selectedSchedules.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(18),
                child: Row(
                  children: <Widget>[
                    Icon(
                      Icons.event_available_rounded,
                      color: AppColors.secondaryText,
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Tidak ada jadwal kuliah, tenggat tugas, maupun hari libur nasional pada tanggal ini.',
                        style: TextStyle(color: AppColors.secondaryText),
                      ),
                    ),
                  ],
                ),
              ),
            )
          else ...<Widget>[
            if (selectedHoliday != null) ...<Widget>[
              HolidayBanner(holiday: selectedHoliday),
              const SizedBox(height: 10),
            ],
            if (selectedTasks.isNotEmpty) ...<Widget>[
              Text(
                'Tenggat Pengumpulan Tugas (${selectedTasks.length})',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.secondaryText,
                ),
              ),
              const SizedBox(height: 8),
              ...selectedTasks.map(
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
                    onToggleComplete: () =>
                        taskProvider.toggleTaskCompletion(task),
                  ),
                ),
              ),
            ],
            if (selectedSchedules.isNotEmpty) ...<Widget>[
              Text(
                'Jadwal Kuliah Hari ${DateHelper.dayName(_selectedDay.weekday)} (${selectedSchedules.length})',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.secondaryText,
                ),
              ),
              const SizedBox(height: 8),
              ...selectedSchedules.map(
                (ScheduleModel s) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: ScheduleCard(
                    schedule: s,
                    coincidingHoliday: selectedHoliday,
                  ),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildNationalHolidayListTab(BuildContext context) {
    final int currentYear = DateTime.now().year;
    final List<int> selectableYears = <int>[
      currentYear - 1,
      currentYear,
      currentYear + 1,
    ];

    return Column(
      children: <Widget>[
        Container(
          color: Theme.of(context).cardTheme.color,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: <Widget>[
              const Text(
                'Tahun Kalender:',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: selectableYears.map((int year) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(year.toString()),
                          selected: _holidayYear == year,
                          onSelected: (_) => _reloadHolidays(year: year),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: FutureBuilder<List<HolidayModel>>(
            future: _holidaysFuture,
            builder: (BuildContext context, AsyncSnapshot<List<HolidayModel>> snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return LoadingState(
                  message:
                      'Mengambil data Hari Libur Nasional $_holidayYear dari REST API...',
                );
              }

              if (snapshot.hasError) {
                return ErrorState(
                  title: 'Gagal Memuat Data Hari Libur',
                  message: snapshot.error.toString(),
                  onRetry: () => _reloadHolidays(forceRefresh: true),
                );
              }

              final List<HolidayModel> holidays =
                  snapshot.data ?? const <HolidayModel>[];
              if (holidays.isEmpty) {
                return EmptyState(
                  icon: Icons.event_busy_outlined,
                  title: 'Data Hari Libur Belum Tersedia',
                  subtitle:
                      'Server API belum mengembalikan daftar hari libur nasional untuk tahun $_holidayYear.',
                  actionLabel: 'Muat Ulang',
                  onAction: () => _reloadHolidays(forceRefresh: true),
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: holidays.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (BuildContext context, int index) {
                  final HolidayModel item = holidays[index];
                  return HolidayBanner(
                    holiday: item,
                    onTap: () {
                      setState(() {
                        _selectedDay = item.date;
                        _focusedDay = item.date;
                      });
                      DefaultTabController.maybeOf(context)?.animateTo(0);
                    },
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _legendItem(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.secondaryText,
          ),
        ),
      ],
    );
  }
}
