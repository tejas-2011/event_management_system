import 'package:event_management_system/features/maintenance/domain/entities/membership_entity.dart';

abstract class MembershipRepository {
  /// Returns all memberships
  Future<List<MembershipEntity>> getAll();

  /// Add a new membership
  Future<void> add(MembershipEntity membership);

  /// Find by membership number — returns null if not found
  Future<MembershipEntity?> findByNumber(String number);

  /// Update an existing membership
  Future<void> update(MembershipEntity membership);
}