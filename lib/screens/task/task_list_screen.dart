import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../config/app_routes.dart';
import '../../config/app_theme.dart';
import '../../models/task_model.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/task_provider.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/loading_state.dart';
import '../../widgets/task_card.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openCreateForm(BuildContext context) async {
    final Object? result = await Navigator.pushNamed(
      context,
      AppRoutes.taskForm,
    );
    if (!context.mounted) return;
    if (result is String && result.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result), backgroundColor: AppColors.success),
      );
    }
  }

  Future<void> _openDetail(BuildContext context, TaskModel task) async {
    final Object? result = await Navigator.pushNamed(
      context,
      AppRoutes.taskDetail,
      arguments: task,
    );
    if (!context.mounted) return;
    if (result is String && result.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result), backgroundColor: AppColors.success),
      );
    }
  }

  Future<void> _confirmDelete(BuildContext context, TaskModel task) async {
    final bool confirmed = await ConfirmDialog.show(
      context: context,
      title: 'Hapus Tugas Kuliah?',
      message: 'Tugas "${task.title}" akan dihapus permanen dari daftar Anda.',
      confirmLabel: 'Hapus',
    );
    if (!confirmed || !context.mounted) return;

    final UserModel? user = context.read<AuthProvider>().currentUser;
    if (user == null) return;

    try {
      await context.read<TaskProvider>().deleteTask(user.uid, task.id);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tugas kuliah berhasil dihapus.'),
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

  void _showAdvancedFilterSheet(BuildContext context, TaskProvider provider) {
    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext sheetContext) {
        return Consumer<TaskProvider>(
          builder: (BuildContext ctx, TaskProvider tp, _) {
            final List<String> courses = tp.availableCourses;
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Text(
                          'Filter Tugas Kuliah',
                          style: Theme.of(ctx).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const Spacer(),
                        TextButton(
                          onPressed: () {
                            _searchController.clear();
                            tp.resetFilters();
                          },
                          child: const Text('Reset Semua'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Prioritas Tugas',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: <Widget>[
                        ChoiceChip(
                          label: const Text('Semua'),
                          selected: tp.priorityFilter == null,
                          onSelected: (_) => tp.setPriorityFilter(null),
                        ),
                        ...TaskPriority.values.map(
                          (TaskPriority p) => ChoiceChip(
                            label: Text(p.label),
                            selected: tp.priorityFilter == p,
                            onSelected: (_) => tp.setPriorityFilter(p),
                          ),
                        ),
                      ],
                    ),
                    if (courses.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 16),
                      const Text(
                        'Mata Kuliah',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        initialValue: tp.courseFilter ?? '',
                        isExpanded: true,
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.menu_book_outlined, size: 20),
                        ),
                        items: <DropdownMenuItem<String>>[
                          const DropdownMenuItem<String>(
                            value: '',
                            child: Text('Semua Mata Kuliah'),
                          ),
                          ...courses.map(
                            (String c) => DropdownMenuItem<String>(
                              value: c,
                              child: Text(c, overflow: TextOverflow.ellipsis),
                            ),
                          ),
                        ],
                        onChanged: (String? val) => tp.setCourseFilter(val),
                      ),
                    ],
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(sheetContext),
                        child: const Text('Terapkan Filter'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final TaskProvider provider = context.watch<TaskProvider>();
    final UserModel? user = context.watch<AuthProvider>().currentUser;
    final List<TaskModel> tasks = provider.filteredTasks;

    return Scaffold(
      appBar: AppBar(
        title: Text('Tugas Kuliah (${provider.totalCount})'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Filter Prioritas & Mata Kuliah',
            icon: Badge(
              isLabelVisible:
                  provider.priorityFilter != null ||
                  provider.courseFilter != null,
              child: const Icon(Icons.tune_rounded),
            ),
            onPressed: () => _showAdvancedFilterSheet(context, provider),
          ),
          IconButton(
            tooltip: 'Segarkan Tugas',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: user == null
                ? null
                : () => provider.loadTasks(user.uid, forceRefresh: true),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_task',
        onPressed: () => _openCreateForm(context),
        icon: const Icon(Icons.add_task_rounded),
        label: const Text('Tugas Baru'),
      ),
      body: Column(
        children: <Widget>[
          Container(
            color: Theme.of(context).cardTheme.color,
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            child: Column(
              children: <Widget>[
                TextField(
                  controller: _searchController,
                  onChanged: provider.setSearchQuery,
                  decoration: InputDecoration(
                    hintText:
                        'Cari judul tugas, mata kuliah, atau deskripsi...',
                    prefixIcon: const Icon(Icons.search_rounded, size: 21),
                    suffixIcon: provider.searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded, size: 19),
                            onPressed: () {
                              _searchController.clear();
                              provider.setSearchQuery('');
                            },
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: <Widget>[
                      _statusChip(provider, null, 'Semua'),
                      const SizedBox(width: 8),
                      _statusChip(
                        provider,
                        TaskStatus.pending,
                        'Belum Selesai',
                      ),
                      const SizedBox(width: 8),
                      _statusChip(
                        provider,
                        TaskStatus.approaching,
                        'Mendekati Tenggat',
                      ),
                      const SizedBox(width: 8),
                      _statusChip(provider, TaskStatus.overdue, 'Terlambat'),
                      const SizedBox(width: 8),
                      _statusChip(provider, TaskStatus.completed, 'Selesai'),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: provider.isLoading
                ? const LoadingState(message: 'Memuat daftar tugas kuliah...')
                : provider.allTasks.isEmpty
                ? EmptyState(
                    icon: Icons.assignment_turned_in_outlined,
                    title: 'Belum Ada Tugas Kuliah',
                    subtitle: 'Catat tugas beserta tenggat dan prioritasnya agar tidak ada pengumpulan yang terlewat.',
                    actionLabel: 'Tambah Tugas Pertama',
                    onAction: () => _openCreateForm(context),
                  )
                : tasks.isEmpty
                ? EmptyState(
                    icon: Icons.filter_alt_off_outlined,
                    title: 'Tugas Tidak Ditemukan',
                    subtitle: 'Tidak ada tugas yang cocok dengan kata kunci atau filter saat ini.',
                    actionLabel: 'Reset Filter',
                    onAction: () {
                      _searchController.clear();
                      provider.resetFilters();
                    },
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
                    itemCount: tasks.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (BuildContext context, int index) {
                      final TaskModel item = tasks[index];
                      return TaskCard(
                        task: item,
                        onTap: () => _openDetail(context, item),
                        onToggleComplete: () async {
                          try {
                            await provider.toggleTaskCompletion(item);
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
                        onDelete: () => _confirmDelete(context, item),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _statusChip(TaskProvider provider, TaskStatus? status, String label) {
    final bool selected = provider.statusFilter == status;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => provider.setStatusFilter(status),
    );
  }
}
