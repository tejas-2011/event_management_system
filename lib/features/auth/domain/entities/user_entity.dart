// Defines the two roles in the system.
// Admin → Maintenance + Reports + Transactions
// User  → Reports + Transactions only
enum UserRole { admin, user }

class UserEntity {
  final String id;
  final String username;
  final UserRole role;

  const UserEntity({
    required this.id,
    required this.username,
    required this.role,
  });

  // Convenience getters for role checks used across the app
  bool get isAdmin => role == UserRole.admin;
  bool get isUser => role == UserRole.user;
}