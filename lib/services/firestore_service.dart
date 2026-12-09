import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/schedule_model.dart';
import '../models/task_model.dart';
import '../models/user_model.dart';

class FirestoreService {
  final FirebaseFirestore? _injectedFirestore;
  static const Duration _timeout = Duration(seconds: 10);

  FirestoreService({FirebaseFirestore? firestore})
    : _injectedFirestore = firestore;

  FirebaseFirestore get _firestore =>
      _injectedFirestore ?? FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> _userDoc(String uid) =>
      _firestore.collection('users').doc(uid);

  CollectionReference<Map<String, dynamic>> _schedulesCol(String uid) =>
      _userDoc(uid).collection('schedules');

  CollectionReference<Map<String, dynamic>> _tasksCol(String uid) =>
      _userDoc(uid).collection('tasks');

  /// Menghasilkan ID dokumen baru yang unik dari Firestore.
  String generateScheduleId(String uid) => _schedulesCol(uid).doc().id;

  String generateTaskId(String uid) => _tasksCol(uid).doc().id;

  // ==================== USER PROFILE ====================

  Future<void> saveUserProfile(UserModel user) async {
    await _userDoc(user.uid)
        .set(user.toFirestoreMap(), SetOptions(merge: true))
        .timeout(_timeout);
  }

  Future<UserModel?> getUserProfile(String uid) async {
    final DocumentSnapshot<Map<String, dynamic>> snapshot = await _userDoc(uid)
        .get()
        .timeout(_timeout);
    if (!snapshot.exists || snapshot.data() == null) {
      return null;
    }
    return UserModel.fromMap(snapshot.data()!, docId: snapshot.id);
  }

  // ==================== SCHEDULES ====================

  Future<List<ScheduleModel>> getSchedules(String uid) async {
    final QuerySnapshot<Map<String, dynamic>> snapshot = await _schedulesCol(
      uid,
    ).get(const GetOptions(source: Source.server)).timeout(_timeout);
    return snapshot.docs
        .map(
          (QueryDocumentSnapshot<Map<String, dynamic>> doc) =>
              ScheduleModel.fromFirestore(doc.data(), docId: doc.id),
        )
        .toList();
  }

  Future<void> upsertSchedule(ScheduleModel schedule) async {
    await _schedulesCol(schedule.userId)
        .doc(schedule.id)
        .set(schedule.toFirestoreMap())
        .timeout(_timeout);
  }

  Future<void> deleteSchedule(String uid, String scheduleId) async {
    await _schedulesCol(uid).doc(scheduleId).delete().timeout(_timeout);
  }

  // ==================== TASKS ====================

  Future<List<TaskModel>> getTasks(String uid) async {
    final QuerySnapshot<Map<String, dynamic>> snapshot = await _tasksCol(uid)
        .get(const GetOptions(source: Source.server))
        .timeout(_timeout);
    return snapshot.docs
        .map(
          (QueryDocumentSnapshot<Map<String, dynamic>> doc) =>
              TaskModel.fromFirestore(doc.data(), docId: doc.id),
        )
        .toList();
  }

  Future<void> upsertTask(TaskModel task) async {
    await _tasksCol(task.userId)
        .doc(task.id)
        .set(task.toFirestoreMap())
        .timeout(_timeout);
  }

  Future<void> deleteTask(String uid, String taskId) async {
    await _tasksCol(uid).doc(taskId).delete().timeout(_timeout);
  }
}
