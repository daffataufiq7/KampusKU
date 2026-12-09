import '../models/schedule_model.dart';
import '../services/database_service.dart';
import '../services/firestore_service.dart';

class RepositoryLoadResult<T> {
  final List<T> items;
  final bool isFromCache;
  final String? warningMessage;

  const RepositoryLoadResult({
    required this.items,
    required this.isFromCache,
    this.warningMessage,
  });
}

class RepositoryWriteException implements Exception {
  final String message;
  const RepositoryWriteException(this.message);

  @override
  String toString() => message;
}

class ScheduleRepository {
  final FirestoreService _firestoreService;
  final DatabaseService _databaseService;

  ScheduleRepository({
    FirestoreService? firestoreService,
    DatabaseService? databaseService,
  }) : _firestoreService = firestoreService ?? FirestoreService(),
       _databaseService = databaseService ?? DatabaseService.instance;

  String generateId(String uid) => _firestoreService.generateScheduleId(uid);

  /// Membaca jadwal dari Cloud Firestore dan menyinkronkannya ke SQLite.
  /// Apabila koneksi terbatas/terputus, otomatis membaca cache SQLite milik `uid`
  /// tanpa menyebabkan aplikasi crash.
  Future<RepositoryLoadResult<ScheduleModel>> fetchSchedules(String uid) async {
    try {
      final List<ScheduleModel> remote = await _firestoreService.getSchedules(
        uid,
      );
      await _databaseService.replaceUserSchedules(uid, remote);
      return RepositoryLoadResult<ScheduleModel>(
        items: remote,
        isFromCache: false,
      );
    } catch (_) {
      try {
        final List<ScheduleModel> cached = await _databaseService
            .getCachedSchedules(uid);
        return RepositoryLoadResult<ScheduleModel>(
          items: cached,
          isFromCache: true,
          warningMessage: 'Koneksi terbatas. Menampilkan jadwal dari penyimpanan lokal (SQLite).',
        );
      } catch (_) {
        return const RepositoryLoadResult<ScheduleModel>(
          items: <ScheduleModel>[],
          isFromCache: true,
          warningMessage: 'Gagal memuat data jadwal kuliah.',
        );
      }
    }
  }

  Future<void> createSchedule(ScheduleModel schedule) async {
    try {
      await _firestoreService.upsertSchedule(schedule);
      await _databaseService.upsertCachedSchedule(schedule);
    } catch (_) {
      throw const RepositoryWriteException(
        'Tidak dapat menyimpan jadwal. Pastikan perangkat terhubung ke internet.',
      );
    }
  }

  Future<void> updateSchedule(ScheduleModel schedule) async {
    try {
      await _firestoreService.upsertSchedule(schedule);
      await _databaseService.upsertCachedSchedule(schedule);
    } catch (_) {
      throw const RepositoryWriteException(
        'Tidak dapat memperbarui jadwal saat koneksi terbatas. Coba lagi saat online.',
      );
    }
  }

  Future<void> deleteSchedule(String uid, String scheduleId) async {
    try {
      await _firestoreService.deleteSchedule(uid, scheduleId);
      await _databaseService.deleteCachedSchedule(uid, scheduleId);
    } catch (_) {
      throw const RepositoryWriteException(
        'Tidak dapat menghapus jadwal saat koneksi terbatas. Coba lagi saat online.',
      );
    }
  }
}
