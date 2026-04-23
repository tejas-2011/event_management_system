import 'package:equatable/equatable.dart';

// Base class — all auth events extend this
abstract class AuthEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

// Fired when the login button is pressed
class LoginSubmitted extends AuthEvent {
  final String username;
  final String password;

  LoginSubmitted({required this.username, required this.password});

  @override
  List<Object?> get props => [username, password];
}

// Fired on app start to check for existing session
class AppStarted extends AuthEvent {}

// Fired when logout button is pressed
class LogoutRequested extends AuthEvent {}
