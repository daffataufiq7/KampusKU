import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String name;
  final String email;
  final String nim;
  final String studyProgram;
  final DateTime createdAt;
  final DateTime updatedAt;

  const UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.nim,
    required this.studyProgram,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Mengambil inisial maksimal 2 huruf dari nama lengkap untuk Avatar Profil.
  String get initials {
    final List<String> parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((String s) => s.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'M';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
  }

  UserModel copyWith({
    String? name,
    String? email,
    String? nim,
    String? studyProgram,
    DateTime? updatedAt,
  }) {
    return UserModel(
      uid: uid,
      name: name ?? this.name,
      email: email ?? this.email,
      nim: nim ?? this.nim,
      studyProgram: studyProgram ?? this.studyProgram,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory UserModel.fromMap(Map<String, dynamic> map, {String? docId}) {
    return UserModel(
      uid: (map['uid'] as String?) ?? docId ?? '',
      name: (map['name'] as String?) ?? '',
      email: (map['email'] as String?) ?? '',
      nim: (map['nim'] as String?) ?? '',
      studyProgram:
          (map['studyProgram'] as String?) ?? 'S-1 Teknologi Informasi',
      createdAt: _parseDateTime(map['createdAt']),
      updatedAt: _parseDateTime(map['updatedAt']),
    );
  }

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      UserModel.fromMap(json);

  /// Konversi ke Map untuk disimpan di Cloud Firestore (TANPA menyimpan password).
  Map<String, dynamic> toFirestoreMap() {
    return <String, dynamic>{
      'uid': uid,
      'name': name,
      'email': email,
      'nim': nim,
      'studyProgram': studyProgram,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'uid': uid,
      'name': name,
      'email': email,
      'nim': nim,
      'studyProgram': studyProgram,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  static DateTime _parseDateTime(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
    return DateTime.now();
  }
}
