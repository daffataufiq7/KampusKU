import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/app_theme.dart';
import '../../models/schedule_model.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/schedule_provider.dart';
import '../../utils/app_constants.dart';
import '../../utils/date_helper.dart';
import '../../utils/validators.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class ScheduleFormScreen extends StatefulWidget {
  final ScheduleModel? existingSchedule;

  const ScheduleFormScreen({super.key, this.existingSchedule});

  @override
  State<ScheduleFormScreen> createState() => _ScheduleFormScreenState();
}

class _ScheduleFormScreenState extends State<ScheduleFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _courseController;
  late final TextEditingController _lecturerController;
  late final TextEditingController _classroomController;
  late final TextEditingController _notesController;

  late int _dayOfWeek;
  late String _startTime;
  late String _endTime;
  late int _selectedColor;
  bool _isSaving = false;

  bool get _isEditMode => widget.existingSchedule != null;

  @override
  void initState() {
    super.initState();
    final ScheduleModel? s = widget.existingSchedule;
    _courseController = TextEditingController(text: s?.courseName ?? '');
    _lecturerController = TextEditingController(text: s?.lecturer ?? '');
    _classroomController = TextEditingController(text: s?.classroom ?? '');
    _notesController = TextEditingController(text: s?.notes ?? '');
    _dayOfWeek = s?.dayOfWeek ?? DateTime.now().weekday;
    _startTime = s?.startTime ?? '07:30';
    _endTime = s?.endTime ?? '09:10';
    _selectedColor = s?.color ?? AppColors.schedulePalette.first;
  }

  @override
  void dispose() {
    _courseController.dispose();
    _lecturerController.dispose();
    _classroomController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  TimeOfDay _parseTimeOfDay(String hhmm) {
    final List<String> parts = hhmm.split(':');
    final int h = int.tryParse(parts.first) ?? 7;
    final int m = parts.length > 1 ? (int.tryParse(parts[1]) ?? 30) : 30;
    return TimeOfDay(hour: h, minute: m);
  }

  Future<void> _pickTime({required bool isStart}) async {
    final TimeOfDay initial = _parseTimeOfDay(isStart ? _startTime : _endTime);
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: initial,
      builder: (BuildContext context, Widget? child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );

    if (picked != null) {
      setState(() {
        final String formatted = DateHelper.formatHourMinute(
          picked.hour,
          picked.minute,
        );
        if (isStart) {
          _startTime = formatted;
        } else {
          _endTime = formatted;
        }
      });
    }
  }

  Future<void> _saveSchedule() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final String? timeError = Validators.validateTimeRange(
      _startTime,
      _endTime,
    );
    if (timeError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(timeError), backgroundColor: AppColors.error),
      );
      return;
    }

    final ScheduleProvider scheduleProvider = context.read<ScheduleProvider>();
    final List<ScheduleModel> conflicts = scheduleProvider.detectConflicts(
      dayOfWeek: _dayOfWeek,
      startTime: _startTime,
      endTime: _endTime,
      excludeScheduleId: widget.existingSchedule?.id,
    );

    if (conflicts.isNotEmpty) {
      final String conflictSummary = conflicts
          .map((ScheduleModel c) => '• ${c.courseName} (${c.timeRange})')
          .join('\n');

      final bool proceedAnyway = await ConfirmDialog.show(
        context: context,
        title: 'Jadwal Bertabrakan Terdeteksi!',
        message:
            'Waktu kuliah ini beririsan dengan jadwal berikut pada hari ${DateHelper.dayName(_dayOfWeek)}:\n\n$conflictSummary\n\nApakah Anda tetap ingin menyimpan jadwal ini?',
        confirmLabel: 'Tetap Simpan',
        cancelLabel: 'Ubah Jam',
        isDestructive: false,
      );
      if (!proceedAnyway || !mounted) return;
    }

    final UserModel? user = context.read<AuthProvider>().currentUser;
    if (user == null) return;

    setState(() => _isSaving = true);
    try {
      if (_isEditMode) {
        final ScheduleModel updated = widget.existingSchedule!.copyWith(
          courseName: _courseController.text.trim(),
          lecturer: _lecturerController.text.trim(),
          dayOfWeek: _dayOfWeek,
          startTime: _startTime,
          endTime: _endTime,
          classroom: _classroomController.text.trim(),
          color: _selectedColor,
          notes: _notesController.text.trim().isEmpty
              ? null
              : _notesController.text.trim(),
        );
        await scheduleProvider.updateSchedule(updated);
        if (!mounted) return;
        Navigator.pop(context, 'Jadwal perkuliahan berhasil diperbarui.');
      } else {
        await scheduleProvider.addSchedule(
          uid: user.uid,
          courseName: _courseController.text.trim(),
          lecturer: _lecturerController.text.trim(),
          dayOfWeek: _dayOfWeek,
          startTime: _startTime,
          endTime: _endTime,
          classroom: _classroomController.text.trim(),
          color: _selectedColor,
          notes: _notesController.text.trim(),
        );
        if (!mounted) return;
        Navigator.pop(context, 'Jadwal perkuliahan baru berhasil disimpan.');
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
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditMode ? 'Edit Jadwal Kuliah' : 'Tambah Jadwal Kuliah',
        ),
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
                          controller: _courseController,
                          label: 'Nama Mata Kuliah',
                          hint: 'Contoh: Pengembangan Aplikasi Mobile',
                          prefixIcon: Icons.menu_book_rounded,
                          validator: (String? v) =>
                              Validators.requiredField(v, 'Nama mata kuliah'),
                        ),
                        const SizedBox(height: 14),
                        CustomTextField(
                          controller: _lecturerController,
                          label: 'Nama Dosen Pengampu',
                          hint: 'Contoh: Dzul Fadli Rahman, M.Sc.',
                          prefixIcon: Icons.person_outline_rounded,
                          validator: (String? v) =>
                              Validators.requiredField(v, 'Nama dosen'),
                        ),
                        const SizedBox(height: 14),
                        DropdownButtonFormField<int>(
                          initialValue: _dayOfWeek,
                          decoration: const InputDecoration(
                            labelText: 'Hari Perkuliahan',
                            prefixIcon: Icon(
                              Icons.calendar_today_outlined,
                              size: 20,
                            ),
                          ),
                          items: AppConstants.dayNames.entries
                              .map(
                                (MapEntry<int, String> e) =>
                                    DropdownMenuItem<int>(
                                      value: e.key,
                                      child: Text(e.value),
                                    ),
                              )
                              .toList(),
                          onChanged: (int? val) {
                            if (val != null) {
                              setState(() => _dayOfWeek = val);
                            }
                          },
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: _buildTimeSelector(
                                context,
                                label: 'Jam Mulai',
                                value: _startTime,
                                onTap: () => _pickTime(isStart: true),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildTimeSelector(
                                context,
                                label: 'Jam Selesai',
                                value: _endTime,
                                onTap: () => _pickTime(isStart: false),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        CustomTextField(
                          controller: _classroomController,
                          label: 'Ruang Kelas / Laboratorium',
                          hint: 'Contoh: Lab Mobile Lt. 2',
                          prefixIcon: Icons.meeting_room_outlined,
                          validator: (String? v) =>
                              Validators.requiredField(v, 'Ruang kelas'),
                        ),
                        const SizedBox(height: 14),
                        CustomTextField(
                          controller: _notesController,
                          label: 'Catatan Tambahan (Opsional)',
                          hint: 'Contoh: Membawa modul praktikum',
                          prefixIcon: Icons.notes_rounded,
                          maxLines: 3,
                          textInputAction: TextInputAction.done,
                        ),
                        const SizedBox(height: 18),
                        Text(
                          'Warna Penanda Mata Kuliah',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: AppColors.schedulePalette.map((int c) {
                            final bool selected = _selectedColor == c;
                            return InkWell(
                              onTap: () => setState(() => _selectedColor = c),
                              borderRadius: BorderRadius.circular(22),
                              child: Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: Color(c),
                                  shape: BoxShape.circle,
                                  border: selected
                                      ? Border.all(
                                          color: AppColors.primaryText,
                                          width: 2.5,
                                        )
                                      : null,
                                ),
                                child: selected
                                    ? const Icon(
                                        Icons.check_rounded,
                                        color: Colors.white,
                                        size: 20,
                                      )
                                    : null,
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                CustomButton(
                  label: _isEditMode ? 'Simpan Perubahan' : 'Simpan Jadwal',
                  icon: Icons.save_outlined,
                  isLoading: _isSaving,
                  onPressed: _saveSchedule,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTimeSelector(
    BuildContext context, {
    required String label,
    required String value,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: const Icon(Icons.access_time_rounded, size: 20),
        ),
        child: Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
      ),
    );
  }
}
