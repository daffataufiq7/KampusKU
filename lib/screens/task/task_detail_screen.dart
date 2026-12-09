import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/app_routes.dart';
import '../../config/app_theme.dart';
import '../../models/task_model.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/task_provider.dart';
import '../../utils/date_helper.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/priority_badge.dart';

class TaskDetailScreen extends StatelessWidget {
  final TaskModel initialTask;

  const TaskDetailScreen({super.key, required this.initialTask});

  Future<void> _openEdit(BuildContext context, TaskModel current) async {
    final Object? result = await Navigator.pushNamed(
      context,
      AppRoutes.taskForm,
      arguments: current,
    );
    if (!context.mounted) return;
    if (result is String && result.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result), backgroundColor: AppColors.success),
      );
    }
  }

  Future<void> _deleteTask(BuildContext context, TaskModel current) async {
    final bool confirmed = await ConfirmDialog.show(
      context: context,
      title: 'Hapus Tugas Kuliah?',
      message:
          'Apakah Anda yakin ingin menghapus tugas "${current.title}" secara permanen?',
      confirmLabel: 'Hapus',
    );
    if (!confirmed || !context.mounted) return;

    final UserModel? user = context.read<AuthProvider>().currentUser;
    if (user == null) return;

    try {
      await context.read<TaskProvider>().deleteTask(user.uid, current.id);
      if (!context.mounted) return;
      Navigator.pop(context, 'Tugas "${current.title}" berhasil dihapus.');
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: AppColors.error),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final TaskProvider taskProvider = context.watch<TaskProvider>();
    final TaskModel task = taskProvider.findById(initialTask.id) ?? initialTask;
    final TaskStatus status = task.dynamicStatus();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Tugas'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Edit Tugas',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => _openEdit(context, task),
          ),
          IconButton(
            tooltip: 'Hapus Tugas',
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: AppColors.error,
            ),
            onPressed: () => _deleteTask(context, task),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: <Widget>[
                          TaskStatusBadge(status: status),
                          PriorityBadge(priority: task.priority),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        task.title,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          decoration: task.isCompleted
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: <Widget>[
                          const Icon(
                            Icons.menu_book_rounded,
                            size: 17,
                            color: AppColors.secondary,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              task.courseName,
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.secondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Divider(height: 1),
                      ),
                      _infoTile(
                        context,
                        icon: Icons.event_rounded,
                        label: 'Tenggat Waktu Pengumpulan',
                        value: DateHelper.formatDateTime(task.deadline),
                        highlight: DateHelper.relativeDeadlineLabel(
                          task.deadline,
                          isCompleted: task.isCompleted,
                        ),
                      ),
                      const SizedBox(height: 14),
                      _infoTile(
                        context,
                        icon: Icons.history_rounded,
                        label: 'Waktu Pencatatan Tugas',
                        value: DateHelper.formatDateTime(task.createdAt),
                      ),
                      if (task.completedAt != null) ...<Widget>[
                        const SizedBox(height: 14),
                        _infoTile(
                          context,
                          icon: Icons.task_alt_rounded,
                          label: 'Diselesaikan Pada',
                          value: DateHelper.formatDateTime(task.completedAt!),
                        ),
                      ],
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Divider(height: 1),
                      ),
                      Text(
                        'Deskripsi Tugas',
                        style: Theme.of(context).textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        task.description.isEmpty
                            ? 'Tidak ada catatan deskripsi tambahan.'
                            : task.description,
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(height: 1.5),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              CustomButton(
                label: task.isCompleted
                    ? 'Kembalikan ke Belum Selesai'
                    : 'Tandai Tugas Selesai',
                icon: task.isCompleted
                    ? Icons.replay_rounded
                    : Icons.check_circle_outline_rounded,
                backgroundColor: task.isCompleted
                    ? AppColors.warning
                    : AppColors.success,
                onPressed: () async {
                  try {
                    await taskProvider.toggleTaskCompletion(task);
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          task.isCompleted
                              ? 'Status tugas dikembalikan menjadi belum selesai.'
                              : 'Selamat! Tugas telah ditandai selesai.',
                        ),
                        backgroundColor: AppColors.success,
                      ),
                    );
                  } catch (e) {
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(e.toString()),
                        backgroundColor: AppColors.error,
                      ),
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoTile(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
    String? highlight,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.09),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: AppColors.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.secondaryText,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (highlight != null) ...<Widget>[
                const SizedBox(height: 2),
                Text(
                  highlight,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.secondary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
