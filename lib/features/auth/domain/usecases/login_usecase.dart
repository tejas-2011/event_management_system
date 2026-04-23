import '../../data/repositories/auth_repository.dart';
import '../entities/user_entity.dart';

class LoginUseCase {
  final AuthRepository repository;

  const LoginUseCase(this.repository);

  Future<UserEntity?> call(String username, String password) {
    return repository.login(username, password);
  }
}