import '../../domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  // password is stored here (data concern, not domain concern)
  final String password;

  const UserModel({
    required super.id,
    required super.username,
    required super.role,
    required this.password,
  });

  Map<String, String> toMap() {
    return {
      'id': id,
      'username': username,
      'role': role.name,
    };
  }

  factory UserModel.fromMap(Map<String, String> map) {
    return UserModel(
      id: map['id']!,
      username: map['username']!,
      role: UserRole.values.firstWhere((r) => r.name == map['role']),
      password: '',
    );
  }
}