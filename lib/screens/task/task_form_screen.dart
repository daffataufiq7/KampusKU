import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/app_theme.dart';
import '../../models/task_model.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/schedule_provider.dart';
import '../../providers/task_provider.dart';
import '../../utils/date_helper.dart';
import '../../utils/validators.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class TaskFormScreen extends StatefulWidget {
  final TaskModel? existingTask;

  const TaskFormScreen({super.key, this.existingTask});

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _courseController;
  late final TextEditingController _descriptionController;

  late DateTime _selectedDate;
  late TimeOfDay _selectedTime;
  late TaskPriority _selectedPriority;
  bool _isSaving = false;

  bool get _isEditMode => widget.existingTask != null;

  @override
  void initState() {
    super.initState();
    final TaskModel? t = widget.existingTask;
    _titleController = TextEditingController(text: t?.title ?? '');
    _courseController = TextEditingController(text: t?.courseName ?? '');
    _descriptionController = TextEditingController(text: t?.description ?? '');

    final DateTime defaultDeadline = DateTime.now().add(
      const Duration(days: 2),
    );
    final DateTime baseDeadline =
        t?.deadline ??
        DateTime(
          defaultDeadline.year,
          defaultDeadline.month,
          defaultDeadline.day,
          23,
          59,
        );

    _selectedDate = DateHelper.dateOnly(baseDeadline);
    _selectedTime = TimeOfDay(
      hour: baseDeadline.hour,
      minute: baseDeadline.minute,
    );
    _selectedPriority = t?.priority ?? TaskPriority.medium;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _courseController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  DateTime get _combinedDeadline => DateTime(
    _selectedDate.year,
    _selectedDate.month,
    _selectedDate.day,
    _selectedTime.hour,
    _selectedTime.minute,
  );

  Future<void> _pickDate() async {
    final DateTime now = DateTime.now();
    final DateTime firstDate = DateTime(now.year - 1, 1, 1);
    final DateTime lastDate = DateTime(now.year + 5, 12, 31);

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate.isBefore(firstDate) ? now : _selectedDate,
      firstDate: firstDate,
      lastDate: lastDate,
    );

    if (picked != null) {
      setState(() {
        _selectedDate = DateHelper.dateOnly(picked);
      });
    }
  }

  Future<void> _pickTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (BuildContext context, Widget? child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  Future<void> _saveTask() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final UserModel? user = context.read<AuthProvider>().currentUser;
    if (user == null) return;

    setState(() => _isSaving = true);
    final TaskProvider taskProvider = context.read<TaskProvider>();

    try {
      if (_isEditMode) {
        final TaskModel updated = widget.existingTask!.copyWith(
          title: _titleController.text.trim(),
          courseName: _courseController.text.trim(),
          description: _descriptionController.text.trim(),
          deadline: _combinedDeadline,
          priority: _selectedPriority,
        );
        await taskProvider.updateTask(updated);
        if (!mounted) return;
        Navigator.pop(context, 'Perubahan tugas kuliah berhasil disimpan.');
      } else {
        await taskProvider.addTask(
          uid: user.uid,
          title: _titleController.text.trim(),
          courseName: _courseController.text.trim(),
          description: _descriptionController.text.trim(),
          deadline: _combinedDeadline,
          priority: _selectedPriority,
        );
        if (!mounted) return;
        Navigator.pop(context, 'Tugas kuliah baru berhasil ditambahkan.');
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: AppColors.error),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<String> scheduleCourses = context
        .watch<ScheduleProvider>()
        .uniqueCourseNames;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? 'Edit Tugas Kuliah' : 'Tambah Tugas Kuliah'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        CustomTextField(
                          controller: _titleController,
                          label: 'Judul Tugas',
                          hint: 'Contoh: Laporan Praktikum REST API',
                          prefixIcon: Icons.assignment_outlined,
                          validator: (String? v) =>
                              Validators.requiredField(v, 'Judul tugas'),
                        ),
                        const SizedBox(height: 14),
                        CustomTextField(
                          controller: _courseController,
                          label: 'Mata Kuliah',
                          hint: 'Contoh: Pengembangan Aplikasi Mobile',
                          prefixIcon: Icons.menu_book_rounded,
                          validator: (String? v) =>
                              Validators.requiredField(v, 'Mata kuliah'),
                        ),
                        if (scheduleCourses.isNotEmpty) ...<Widget>[
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: scheduleCourses.map((String course) {
                              return ActionChip(
                                visualDensity: VisualDensity.compact,
                                label: Text(
                                  course,
                                  style: const TextStyle(fontSize: 12),
                                ),
                                onPressed: () {
                                  setState(() {
                                    _courseController.text = course;
                                  });
                                },
                              );
                            }).toList(),
                          ),
                        ],
                        const SizedBox(height: 14),
                        CustomTextField(
                          controller: _descriptionController,
                          label: 'Deskripsi & Catatan Pengerjaan',
                          hint: 'Tuliskan rincian instruksi tugas, format berkas, atau tautan pengumpulan...',
                          prefixIcon: Icons.description_outlined,
                          maxLines: 4,
                          validator: (String? v) =>
                              Validators.requiredField(v, 'Deskripsi tugas'),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Tenggat Pengumpulan (Tanggal & Jam)',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: <Widget>[
                            Expanded(
                              flex: 3,
                              child: InkWell(
                                onTap: _pickDate,
                                borderRadius: BorderRadius.circular(12),
                                child: InputDecorator(
                                  decoration: const InputDecoration(
                                    labelText: 'Tanggal Tenggat',
                                    prefixIcon: Icon(
                                      Icons.calendar_today_outlined,
                                      size: 19,
                                    ),
                                  ),
                                  child: Text(
                                    DateHelper.formatShortDate(_selectedDate),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              flex: 2,
                              child: InkWell(
                                onTap: _pickTime,
                                borderRadius: BorderRadius.circular(12),
                                child: InputDecorator(
                                  decoration: const InputDecoration(
                                    labelText: 'Jam',
                                    prefixIcon: Icon(
                                      Icons.schedule_rounded,
                                      size: 19,
                                    ),
                                  ),
                                  child: Text(
                                    DateHelper.formatHourMinute(
                                      _selectedTime.hour,
                                      _selectedTime.minute,
                                    ),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Text(
                          'Tingkat Prioritas Tugas',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 8),
                        RadioGroup<TaskPriority>(
                          groupValue: _selectedPriority,
                          onChanged: (TaskPriority? value) {
                            if (value != null) {
                              setState(() => _selectedPriority = value);
                            }
                          },
                          child: Column(
                            children: TaskPriority.values
                                .map(
                                  (TaskPriority p) =>
                                      RadioListTile<TaskPriority>(
                                        contentPadding: EdgeInsets.zero,
                                        dense: true,
                                        value: p,
                                        title: Text(
                                          'Prioritas ${p.label}',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        subtitle: Text(_priorityDescription(p)),
                                      ),
                                )
                                .toList(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                CustomButton(
                  label: _isEditMode ? 'Simpan Perubahan' : 'Simpan Tugas',
                  icon: Icons.check_circle_outline_rounded,
                  isLoading: _isSaving,
                  onPressed: _saveTask,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _priorityDescription(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.high:
        return 'Bobot nilai besar atau harus segera diselesaikan terlebih dahulu';
      case TaskPriority.medium:
        return 'Tugas perkuliahan reguler mingguan';
      case TaskPriority.low:
        return 'Tugas ringan atau tenggat waktu masih cukup panjang';
    }
  }
}
