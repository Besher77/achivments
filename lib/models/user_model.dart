/// User model
class UserModel {
  final String id;
  final String? email;
  final String identityNumber;
  final String password; // In production, this should be hashed
  final String fullName;
  final DateTime birthday;
  final String role; // 'admin' or 'user'
  final DateTime createdAt;
  final DateTime updatedAt;

  UserModel({
    required this.id,
    this.email,
    required this.identityNumber,
    required this.password,
    required this.fullName,
    required this.birthday,
    required this.role,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Convert UserModel to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'email': email,
      'identityNumber': identityNumber,
      'password': password, // In production, hash this before saving
      'fullName': fullName,
      'birthday': birthday.toIso8601String(),
      'role': role,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  /// Create UserModel from Firestore document
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] ?? '',
      email: map['email'],
      identityNumber: map['identityNumber'] ?? '',
      password: map['password'] ?? '',
      fullName: map['fullName'] ?? '',
      birthday: DateTime.parse(map['birthday']),
      role: map['role'] ?? 'user', // Default to 'user' for backward compatibility
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: DateTime.parse(map['updatedAt']),
    );
  }

  /// Create a copy of UserModel with updated fields
  UserModel copyWith({
    String? id,
    String? email,
    String? identityNumber,
    String? password,
    String? fullName,
    DateTime? birthday,
    String? role,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      identityNumber: identityNumber ?? this.identityNumber,
      password: password ?? this.password,
      fullName: fullName ?? this.fullName,
      birthday: birthday ?? this.birthday,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
  
  /// Check if user is admin
  bool get isAdmin => role == 'admin';
  
  /// Check if user is regular user
  bool get isUser => role == 'user';
}
