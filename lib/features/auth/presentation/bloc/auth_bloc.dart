import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../../../core/session/session_manager.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final LoginUseCase loginUseCase;
  final SessionManager sessionManager;

  AuthBloc({
    required this.loginUseCase,
    required this.sessionManager,
  }) : super(AuthInitial()) {
    on<AppStarted>(_onAppStarted);
    on<LoginSubmitted>(_onLoginSubmitted);
    on<LogoutRequested>(_onLogoutRequested);
  }

  Future<void> _onAppStarted(
      AppStarted event,
      Emitter<AuthState> emit,
      ) async {
    emit(AuthLoading());
    final user = await sessionManager.getSession();
    if (user != null) {
      emit(AuthAuthenticated(user));
    } else {
      emit(AuthUnauthenticated());
    }
  }

  Future<void> _onLoginSubmitted(
      LoginSubmitted event,
      Emitter<AuthState> emit,
      ) async {
    emit(AuthLoading());
    final user = await loginUseCase(event.username, event.password);
    if (user != null) {
      await sessionManager.saveSession(user);
      emit(AuthAuthenticated(user));
    } else {
      emit(AuthFailure('Invalid username or password'));
    }
  }

  Future<void> _onLogoutRequested(
      LogoutRequested event,
      Emitter<AuthState> emit,
      ) async {
    // Clear session first, then emit unauthenticated directly
    // NO AuthLoading emitted here — that caused the black screen
    await sessionManager.clearSession();
    emit(AuthUnauthenticated());
  }
}