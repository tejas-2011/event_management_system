import 'package:shared_preferences/shared_preferences.dart';
import '../../features/auth/data/models/user_model.dart';
import '../../features/auth/domain/entities/user_entity.dart';

class SessionManager {
  // Keys used in SharedPreferences storage
  static const _keyId = 'session_id';
  static const _keyUsername = 'session_username';
  static const _keyRole = 'session_role';

  // Save user session after successful login
  Future<void> saveSession(UserEntity user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyId, user.id);
    await prefs.setString(_keyUsername, user.username);
    await prefs.setString(_keyRole, user.role.name);
  }

  Future<UserEntity?> getSession() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getString(_keyId);

    if (id == null) return null;

    return UserModel.fromMap({
      'id': id,
      'username': prefs.getString(_keyUsername) ?? '',
      'role': prefs.getString(_keyRole) ?? 'user',
    });
  }

  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}