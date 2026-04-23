import '../../domain/entities/user_entity.dart';
import '../models/user_model.dart';
import 'auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  // Hardcoded users — replace with DB/API calls later without
  // touching any other layer (that's the power of Clean Architecture)
  static const List<UserModel> _users = [
    UserModel(
      id: '1',
      username: 'admin',
      password: 'admin123',
      role: UserRole.admin,
    ),
    UserModel(
      id: '2',
      username: 'user',
      password: 'user123',
      role: UserRole.user,
    ),
  ];

  @override
  Future<UserEntity?> login(String username, String password) async {
    // Simulate a small network/DB delay
    await Future.delayed(const Duration(milliseconds: 500));

    try {
      return _users.firstWhere(
            (u) => u.username == username && u.password == password,
      );
    } catch (_) {
      // firstWhere throws if nothing found — we return null instead
      return null;
    }
  }
}