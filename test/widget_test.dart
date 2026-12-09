import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kampusku/config/app_theme.dart';
import 'package:kampusku/models/schedule_model.dart';
import 'package:kampusku/models/task_model.dart';
import 'package:kampusku/providers/auth_provider.dart';
import 'package:kampusku/providers/holiday_provider.dart';
import 'package:kampusku/providers/schedule_provider.dart';
import 'package:kampusku/providers/settings_provider.dart';
import 'package:kampusku/providers/task_provider.dart';
import 'package:kampusku/screens/auth/login_screen.dart';
import 'package:kampusku/screens/auth/register_screen.dart';
import 'package:kampusku/screens/dashboard/dashboard_screen.dart';
import 'package:kampusku/screens/profile/profile_screen.dart';
import 'package:kampusku/screens/reminder/reminder_screen.dart';
import 'package:kampusku/screens/schedule/schedule_form_screen.dart';
import 'package:kampusku/screens/schedule/schedule_list_screen.dart';
import 'package:kampusku/screens/task/task_detail_screen.dart';
import 'package:kampusku/screens/task/task_form_screen.dart';
import 'package:kampusku/screens/task/task_list_screen.dart';
import 'package:kampusku/widgets/empty_state.dart';
import 'package:kampusku/widgets/task_card.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _wrapWithProviders(Widget child) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<SettingsProvider>(
        create: (_) => SettingsProvider(),
      ),
      ChangeNotifierProvider<AuthProvider>(create: (_) => AuthProvider()),
      ChangeNotifierProvider<ScheduleProvider>(
        create: (_) => ScheduleProvider(),
      ),
      ChangeNotifierProvider<TaskProvider>(create: (_) => TaskProvider()),
      ChangeNotifierProvider<HolidayProvider>(create: (_) => HolidayProvider()),
    ],
    child: MaterialApp(theme: AppTheme.lightTheme, home: child),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('KampusKu Widget & Small Screen Anti-Overflow Tests', () {
    testWidgets(
      'LoginScreen merender form, tombol, dan validasi tanpa overflow di layar kecil 360x640',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(_wrapWithProviders(const LoginScreen()));

        expect(find.text('Masuk ke KampusKu'), findsOneWidget);
        expect(find.text('Kuliah Teratur, Tugas Terukur'), findsOneWidget);

        await tester.tap(find.text('Masuk'));
        await tester.pump();

        expect(find.text('Email wajib diisi'), findsOneWidget);
        expect(find.text('Kata sandi wajib diisi'), findsOneWidget);
      },
    );

    testWidgets(
      'RegisterScreen merender seluruh komponen form Job 7 tanpa overflow di layar kecil 360x640',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(_wrapWithProviders(const RegisterScreen()));
        await tester.pump();

        expect(find.text('Buat Akun KampusKu'), findsOneWidget);
        expect(find.byType(DropdownButtonFormField<String>), findsOneWidget);
        expect(find.byType(CheckboxListTile), findsOneWidget);
      },
    );

    testWidgets(
      'Dashboard, Jadwal, Tugas, Form, Detail, Pengingat, dan Profil bebas overflow di layar 360x640',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final DateTime now = DateTime.now();
        final TaskModel sampleTask = TaskModel(
          id: 't_detail',
          userId: 'u1',
          title: 'Proyek Akhir KampusKu',
          courseName: 'Pengembangan Aplikasi Mobile',
          description: 'Implementasi seluruh modul praktikum TIN6145',
          deadline: now.add(const Duration(hours: 18)),
          priority: TaskPriority.high,
          isCompleted: false,
          createdAt: now,
          updatedAt: now,
        );

        final ScheduleModel sampleSchedule = ScheduleModel(
          id: 's_edit',
          userId: 'u1',
          courseName: 'Pengembangan Aplikasi Mobile',
          lecturer: 'Dzul Fadli Rahman, M.Sc.',
          dayOfWeek: 2,
          startTime: '07:30',
          endTime: '10:50',
          classroom: 'Lab Mobile',
          color: 0xFF254B83,
          createdAt: now,
          updatedAt: now,
        );

        final List<Widget> screens = <Widget>[
          DashboardScreen(onNavigateToTab: (_) {}),
          const ScheduleListScreen(),
          ScheduleFormScreen(existingSchedule: sampleSchedule),
          const TaskListScreen(),
          const TaskFormScreen(),
          TaskDetailScreen(initialTask: sampleTask),
          const ReminderScreen(),
          const ProfileScreen(),
        ];

        for (final Widget screen in screens) {
          await tester.pumpWidget(_wrapWithProviders(screen));
          await tester.pump();
          expect(tester.takeException(), isNull);
        }
      },
    );

    testWidgets(
      'TaskCard menampilkan judul, mata kuliah, badge prioritas, dan status',
      (WidgetTester tester) async {
        final DateTime now = DateTime.now();
        final TaskModel sampleTask = TaskModel(
          id: 't1',
          userId: 'u1',
          title: 'Integrasi REST API Hari Libur',
          courseName: 'Pengembangan Aplikasi Mobile',
          description: 'Menggunakan FutureBuilder dan package http',
          deadline: now.add(const Duration(hours: 12)),
          priority: TaskPriority.high,
          isCompleted: false,
          createdAt: now,
          updatedAt: now,
        );

        bool toggled = false;
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: TaskCard(
                task: sampleTask,
                onToggleComplete: () => toggled = true,
              ),
            ),
          ),
        );

        expect(find.text('Integrasi REST API Hari Libur'), findsOneWidget);
        expect(find.text('Pengembangan Aplikasi Mobile'), findsOneWidget);
        expect(find.text('Tinggi'), findsOneWidget);
        expect(find.text('Mendekati Tenggat'), findsOneWidget);

        await tester.tap(find.byType(Checkbox));
        await tester.pump();
        expect(toggled, isTrue);
      },
    );

    testWidgets(
      'EmptyState menampilkan pesan kosong dan memicu callback tombol aksi',
      (WidgetTester tester) async {
        bool pressed = false;
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.lightTheme,
            home: Scaffold(
              body: EmptyState(
                icon: Icons.calendar_today,
                title: 'Belum Ada Jadwal',
                subtitle: 'Silakan tambahkan jadwal baru',
                actionLabel: 'Tambah Jadwal',
                onAction: () => pressed = true,
              ),
            ),
          ),
        );

        expect(find.text('Belum Ada Jadwal'), findsOneWidget);
        await tester.tap(find.text('Tambah Jadwal'));
        await tester.pump();
        expect(pressed, isTrue);
      },
    );
  });
}
