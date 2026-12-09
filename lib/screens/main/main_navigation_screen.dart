import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/holiday_provider.dart';
import '../../providers/schedule_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/task_provider.dart';
import '../../widgets/app_drawer.dart';
import '../calendar/academic_calendar_screen.dart';
import '../dashboard/dashboard_screen.dart';
import '../profile/profile_screen.dart';
import '../schedule/schedule_list_screen.dart';
import '../task/task_list_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  final int initialIndex;

  const MainNavigationScreen({super.key, this.initialIndex = 0});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadInitialUserData();
    });
  }

  Future<void> _loadInitialUserData() async {
    final UserModel? user = context.read<AuthProvider>().currentUser;
    if (user == null) return;

    final SettingsProvider settings = context.read<SettingsProvider>();
    final ScheduleProvider scheduleProvider = context.read<ScheduleProvider>();
    final TaskProvider taskProvider = context.read<TaskProvider>();
    final HolidayProvider holidayProvider = context.read<HolidayProvider>();

    await Future.wait(<Future<void>>[
      scheduleProvider.loadSchedules(user.uid),
      taskProvider.loadTasks(user.uid),
      holidayProvider
          .fetchHolidaysForYear(DateTime.now().year)
          .then((_) {})
          .catchError((_) {}),
    ]);

    if (!mounted) return;
    await taskProvider.syncReminderPreferences(
      enabled: settings.reminderEnabled,
      remindH1Day: settings.remindH1Day,
      remindH1Hour: settings.remindH1Hour,
    );
  }

  void _selectTab(int index) {
    if (_currentIndex == index) return;
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = <Widget>[
      DashboardScreen(onNavigateToTab: _selectTab),
      const ScheduleListScreen(),
      const TaskListScreen(),
      const AcademicCalendarScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      drawer: AppDrawer(
        currentTabIndex: _currentIndex,
        onSelectTab: _selectTab,
      ),
      body: IndexedStack(index: _currentIndex, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: _selectTab,
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard_rounded),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_view_week_outlined),
            selectedIcon: Icon(Icons.calendar_view_week_rounded),
            label: 'Jadwal',
          ),
          NavigationDestination(
            icon: Icon(Icons.assignment_outlined),
            selectedIcon: Icon(Icons.assignment_rounded),
            label: 'Tugas',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month_rounded),
            label: 'Kalender',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
