// lib/features/students/domain/student_model.dart

// ─────────────────────────────────────────────────────────
//  Enums
// ─────────────────────────────────────────────────────────
enum StudentStatus   { active, inactive, graduated, transferred }
enum AttendanceStatus { present, absent, late, holiday }
enum Gender          { male, female, other }

extension StudentStatusExt on StudentStatus {
  String get label {
    switch (this) {
      case StudentStatus.active:      return 'Active';
      case StudentStatus.inactive:    return 'Inactive';
      case StudentStatus.graduated:   return 'Graduated';
      case StudentStatus.transferred: return 'Transferred';
    }
  }
}

// ─────────────────────────────────────────────────────────
//  RFIDCard model
// ─────────────────────────────────────────────────────────
class RFIDCard {
  final int    id;
  final String uid;          // hex e.g. "A3F9B244"
  final bool   isActive;
  final DateTime assignedAt;
  final DateTime? expiresAt;

  const RFIDCard({
    required this.id,
    required this.uid,
    required this.isActive,
    required this.assignedAt,
    this.expiresAt,
  });

  factory RFIDCard.fromJson(Map<String, dynamic> j) => RFIDCard(
    id:         j['id']         as int,
    uid:        j['uid']        as String,
    isActive:   j['is_active']  as bool,
    assignedAt: DateTime.parse(j['assigned_at'] as String),
    expiresAt:  j['expires_at'] != null
                  ? DateTime.parse(j['expires_at'] as String)
                  : null,
  );

  String get formattedUid {
    // "A3F9B244" → "A3-F9-B2-44"
    final clean = uid.replaceAll('-', '').toUpperCase();
    final parts = <String>[];
    for (var i = 0; i < clean.length; i += 2) {
      parts.add(clean.substring(i, (i + 2).clamp(0, clean.length)));
    }
    return parts.join('-');
  }
}

// ─────────────────────────────────────────────────────────
//  Guardian / Parent info
// ─────────────────────────────────────────────────────────
class GuardianInfo {
  final String name;
  final String relation;   // Father / Mother / Guardian
  final String phone;
  final String? email;

  const GuardianInfo({
    required this.name,
    required this.relation,
    required this.phone,
    this.email,
  });

  factory GuardianInfo.fromJson(Map<String, dynamic> j) => GuardianInfo(
    name:     j['name']     as String,
    relation: j['relation'] as String,
    phone:    j['phone']    as String,
    email:    j['email']    as String?,
  );
}

// ─────────────────────────────────────────────────────────
//  Student model
// ─────────────────────────────────────────────────────────
class StudentModel {
  final int           id;
  final String        name;
  final String        rollNumber;
  final String        className;    // "8-B"
  final String        section;
  final int           grade;
  final Gender        gender;
  final DateTime      dateOfBirth;
  final String        address;
  final String?       avatarUrl;
  final StudentStatus status;
  final RFIDCard?     rfidCard;
  final GuardianInfo  guardian;
  final double        attendanceRate;   // 0.0–1.0
  final DateTime      enrolledAt;

  const StudentModel({
    required this.id,
    required this.name,
    required this.rollNumber,
    required this.className,
    required this.section,
    required this.grade,
    required this.gender,
    required this.dateOfBirth,
    required this.address,
    this.avatarUrl,
    required this.status,
    this.rfidCard,
    required this.guardian,
    required this.attendanceRate,
    required this.enrolledAt,
  });

  String get initials =>
      name.trim().split(' ').map((w) => w.isNotEmpty ? w[0] : '').take(2).join().toUpperCase();

  int get age {
    final now   = DateTime.now();
    int   years = now.year - dateOfBirth.year;
    if (now.month < dateOfBirth.month ||
        (now.month == dateOfBirth.month && now.day < dateOfBirth.day)) {
      years--;
    }
    return years;
  }

  factory StudentModel.fromJson(Map<String, dynamic> j) => StudentModel(
    id:             j['id']              as int,
    name:           j['name']            as String,
    rollNumber:     j['roll_number']     as String,
    className:      j['class_name']      as String,
    section:        j['section']         as String,
    grade:          j['grade']           as int,
    gender:         Gender.values.firstWhere((g) => g.name == j['gender']),
    dateOfBirth:    DateTime.parse(j['date_of_birth'] as String),
    address:        j['address']         as String,
    avatarUrl:      j['avatar_url']      as String?,
    status:         StudentStatus.values.firstWhere((s) => s.name == j['status']),
    rfidCard:       j['rfid_card'] != null
                      ? RFIDCard.fromJson(j['rfid_card'] as Map<String, dynamic>)
                      : null,
    guardian:       GuardianInfo.fromJson(j['guardian'] as Map<String, dynamic>),
    attendanceRate: (j['attendance_rate'] as num).toDouble(),
    enrolledAt:     DateTime.parse(j['enrolled_at'] as String),
  );

  StudentModel copyWith({
    String? name, String? rollNumber, String? className,
    String? section, int? grade, Gender? gender,
    DateTime? dateOfBirth, String? address, String? avatarUrl,
    StudentStatus? status, RFIDCard? rfidCard,
    GuardianInfo? guardian, double? attendanceRate,
  }) {
    return StudentModel(
      id:             id,
      name:           name            ?? this.name,
      rollNumber:     rollNumber      ?? this.rollNumber,
      className:      className       ?? this.className,
      section:        section         ?? this.section,
      grade:          grade           ?? this.grade,
      gender:         gender          ?? this.gender,
      dateOfBirth:    dateOfBirth     ?? this.dateOfBirth,
      address:        address         ?? this.address,
      avatarUrl:      avatarUrl       ?? this.avatarUrl,
      status:         status          ?? this.status,
      rfidCard:       rfidCard        ?? this.rfidCard,
      guardian:       guardian        ?? this.guardian,
      attendanceRate: attendanceRate  ?? this.attendanceRate,
      enrolledAt:     enrolledAt,
    );
  }

  // ── Mock data ──────────────────────────────────────────
  static List<StudentModel> get mockList => [
    StudentModel(
      id: 1, name: 'Arun',       rollNumber: '2024-081',
      className: 'CSE I-B', section: 'B',  grade: 8,
      gender: Gender.male,
      dateOfBirth: DateTime(2010, 4, 15),
      address: 'House 12, Block C, B N Nagar',
      status: StudentStatus.active,
      rfidCard: RFIDCard(
        id: 1, uid: 'A3F9B244', isActive: true,
        assignedAt: DateTime(2024, 1, 10),
      ),
      guardian: const GuardianInfo(
        name: 'Mr. Som', relation: 'Father',
        phone: '+91-300-1234567', email: 'som19@email.com',
      ),
      attendanceRate: 0.92,
      enrolledAt: DateTime(2020, 4, 1),
    ),
    StudentModel(
      id: 2, name: 'Dev',      rollNumber: '2024-045',
      className: 'CSE II-A', section: 'A',  grade: 6,
      gender: Gender.male,
      dateOfBirth: DateTime(2012, 8, 20),
      address: 'House 45, DHA, Pratap Nagar',
      status: StudentStatus.active,
      rfidCard: RFIDCard(
        id: 2, uid: 'B4C1D355', isActive: true,
        assignedAt: DateTime(2024, 1, 10),
      ),
      guardian: const GuardianInfo(
        name: 'Mrs. Ayesha', relation: 'Mother',
        phone: '+92-321-9876543',
      ),
      attendanceRate: 0.85,
      enrolledAt: DateTime(2022, 4, 1),
    ),
    StudentModel(
      id: 3, name: 'Arun',       rollNumber: '2024-112',
      className: 'CSE II-A', section: 'A', grade: 10,
      gender: Gender.female,
      dateOfBirth: DateTime(2008, 1, 5),
      address: 'Flat 7, F-7, Sector 12, Thokar',
      status: StudentStatus.active,
      rfidCard: null,   // no card assigned
      guardian: const GuardianInfo(
        name: 'Mr. Ali Malik', relation: 'Father',
        phone: '+92-333-5556677',
      ),
      attendanceRate: 0.78,
      enrolledAt: DateTime(2018, 4, 1),
    ),
    StudentModel(
      id: 4, name: 'Karan',      rollNumber: '2024-067',
      className: 'CSE III-C', section: 'C',  grade: 7,
      gender: Gender.male,
      dateOfBirth: DateTime(2011, 11, 30),
      address: 'House 90, Sector-5, Delhi Colony',
      status: StudentStatus.inactive,
      rfidCard: RFIDCard(
        id: 4, uid: 'C5D2E466', isActive: false,
        assignedAt: DateTime(2024, 1, 10),
      ),
      guardian: const GuardianInfo(
        name: 'Mr. Narendra', relation: 'Father',
        phone: '+92-312-4445566',
      ),
      attendanceRate: 0.60,
      enrolledAt: DateTime(2021, 4, 1),
    ),
    StudentModel(
      id: 5, name: 'Zara Hussain',     rollNumber: '2024-033',
      className: 'CSE III-B', section: 'B',  grade: 5,
      gender: Gender.female,
      dateOfBirth: DateTime(2013, 6, 22),
      address: 'House 3, Debari Town, Debari',
      status: StudentStatus.active,
      rfidCard: RFIDCard(
        id: 5, uid: 'D6E3F577', isActive: true,
        assignedAt: DateTime(2024, 1, 10),
      ),
      guardian: const GuardianInfo(
        name: 'Mr. Kamran Hussain', relation: 'Father',
        phone: '+92-345-7778899',
      ),
      attendanceRate: 0.97,
      enrolledAt: DateTime(2023, 4, 1),
    ),
  ];
}

// ─────────────────────────────────────────────────────────
//  Filter model
// ─────────────────────────────────────────────────────────
class StudentFilter {
  final String?        searchQuery;
  final int?           grade;
  final String?        section;
  final StudentStatus? status;
  final bool?          hasRfid;

  const StudentFilter({
    this.searchQuery,
    this.grade,
    this.section,
    this.status,
    this.hasRfid,
  });

  bool get isEmpty =>
      searchQuery == null &&
      grade       == null &&
      section     == null &&
      status      == null &&
      hasRfid     == null;

  StudentFilter copyWith({
    String? searchQuery,
    int? grade, String? section,
    StudentStatus? status, bool? hasRfid,
    bool clearSearch = false,
  }) {
    return StudentFilter(
      searchQuery: clearSearch ? null : (searchQuery ?? this.searchQuery),
      grade:       grade   ?? this.grade,
      section:     section ?? this.section,
      status:      status  ?? this.status,
      hasRfid:     hasRfid ?? this.hasRfid,
    );
  }
}
