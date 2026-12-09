import '../models/task_model.dart';
import '../services/database_service.dart';
import '../services/firestore_service.dart';
import 'schedule_repository.dart';

class TaskRepository {
  final FirestoreService _firestoreService;
  final DatabaseService _databaseService;

  TaskRepository({
    FirestoreService? firestoreService,
    DatabaseService? databaseService,
  }) : _firestoreService = firestoreService ?? FirestoreService(),
       _databaseService = databaseService ?? DatabaseService.instance;

  String generateId(String uid) => _firestoreService.generateTaskId(uid);

  /// Membaca tugas kuliah dari Cloud Firestore dan menyinkronkannya ke cache SQLite.
  /// Saat offline, aplikasi tetap menyajikan cache lokal SQLite milik `uid` aktif.
  Future<RepositoryLoadResult<TaskModel>> fetchTasks(String uid) async {
    try {
      final List<TaskModel> remote = await _firestoreService.getTasks(uid);
      await _databaseService.replaceUserTasks(uid, remote);
      return RepositoryLoadResult<TaskModel>(items: remote, isFromCache: false);
    } catch (_) {
      try {
        final List<TaskModel> cached = await _databaseService.getCachedTasks(
          uid,
        );
        return RepositoryLoadResult<TaskModel>(
          items: cached,
          isFromCache: true,
          warningMessage: 'Koneksi terbatas. Menampilkan daftar tugas dari cache lokal (SQLite).',
        );
      } catch (_) {
        return const RepositoryLoadResult<TaskModel>(
          items: <TaskModel>[],
          isFromCache: true,
          warningMessage: 'Gagal memuat data tugas kuliah.',
        );
      }
    }
  }

  Future<void> createTask(TaskModel task) async {
    try {
      await _firestoreService.upsertTask(task);
      await _databaseService.upsertCachedTask(task);
    } catch (_) {
      throw const RepositoryWriteException(
        'Tidak dapat menambah tugas saat offline. Periksa koneksi internet Anda.',
      );
    }
  }

  Future<void> updateTask(TaskModel task) async {
    try {
      await _firestoreService.upsertTask(task);
      await _databaseService.upsertCachedTask(task);
    } catch (_) {
      throw const RepositoryWriteException(
        'Tidak dapat memperbarui tugas saat offline. Periksa koneksi internet Anda.',
      );
    }
  }

  Future<void> deleteTask(String uid, String taskId) async {
    try {
      await _firestoreService.deleteTask(uid, taskId);
      await _databaseService.deleteCachedTask(uid, taskId);
    } catch (_) {
      throw const RepositoryWriteException(
        'Tidak dapat menghapus tugas saat offline. Periksa koneksi internet Anda.',
      );
    }
  }
}
