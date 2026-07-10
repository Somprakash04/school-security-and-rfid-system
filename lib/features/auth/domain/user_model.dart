
enum UserRole { admin, teacher, parent, student }

extension UserRoleExtension on UserRole {
  String get label {
    switch (this) {
      case UserRole.admin:   return 'Admin';
      case UserRole.teacher: return 'Teacher';
      case UserRole.parent:  return 'Parent';
      case UserRole.student: return 'Student';
    }
  }

  String get dashboardRoute {
    switch (this) {
      case UserRole.admin:   return '/admin/dashboard';
      case UserRole.teacher: return '/teacher/dashboard';
      case UserRole.parent:  return '/parent/home';
      case UserRole.student: return '/student/home';
    }
  }
}

class UserModel {
  final int    id;
  final String name;
  final String email;
  final String phone;
  final UserRole role;
  final String? avatarUrl;
  final String  schoolName;
  final bool    isActive;
  final String  accessToken;
  final String  refreshToken;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    this.avatarUrl,
    required this.schoolName,
    required this.isActive,
    required this.accessToken,
    required this.refreshToken,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id:           json['id'] as int,
      name:         json['name'] as String,
      email:        json['email'] as String,
      phone:        json['phone'] as String,
      role:         UserRole.values.firstWhere(
            (r) => r.name == json['role'],
      ),
      avatarUrl:    json['avatar_url'] as String?,
      schoolName:   json['school_name'] as String,
      isActive:     json['is_active'] as bool,
      accessToken:  json['access_token'] as String,
      refreshToken: json['refresh_token'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
    'id':           id,
    'name':         name,
    'email':        email,
    'phone':        phone,
    'role':         role.name,
    'avatar_url':   avatarUrl,
    'school_name':  schoolName,
    'is_active':    isActive,
    'access_token': accessToken,
    'refresh_token':refreshToken,
  };

  UserModel copyWith({
    int? id, String? name, String? email,
    String? phone, UserRole? role,
    String? avatarUrl, String? schoolName,
    bool? isActive, String? accessToken, String? refreshToken,
  }) {
    return UserModel(
      id:           id           ?? this.id,
      name:         name         ?? this.name,
      email:        email        ?? this.email,
      phone:        phone        ?? this.phone,
      role:         role         ?? this.role,
      avatarUrl:    avatarUrl    ?? this.avatarUrl,
      schoolName:   schoolName   ?? this.schoolName,
      isActive:     isActive     ?? this.isActive,
      accessToken:  accessToken  ?? this.accessToken,
      refreshToken: refreshToken ?? this.refreshToken,
    );
  }
}
