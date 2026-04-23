import 'package:equatable/equatable.dart';
import '../../domain/entities/user_entity.dart';

abstract class AuthState extends Equatable {
  @override
  List<Object?> get props => [];
}

// Initial state before we check for a session
class AuthInitial extends AuthState {}

// While login is in progress or session is being checked
class AuthLoading extends AuthState {}

// Successfully authenticated — carries the logged-in user
class AuthAuthenticated extends AuthState {
  final UserEntity user;

  AuthAuthenticated(this.user);

  @override
  List<Object?> get props => [user];
}

// Not logged in / logged out
class AuthUnauthenticated extends AuthState {}

// Login failed — carries an error message for the UI
class AuthFailure extends AuthState {
  final String message;

  AuthFailure(this.message);

  @override
  List<Object?> get props => [message];
}