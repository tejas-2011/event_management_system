import 'package:equatable/equatable.dart';
import 'package:event_management_system/features/maintenance/domain/entities/membership_entity.dart';

abstract class MembershipEvent extends Equatable {
  const MembershipEvent();
  @override
  List<Object?> get props => [];
}

/// Load all memberships
class LoadMemberships extends MembershipEvent {
  const LoadMemberships();
}

/// Add a new membership
class AddMembership extends MembershipEvent {
  final MembershipEntity membership;
  const AddMembership(this.membership);
  @override
  List<Object?> get props => [membership];
}

/// Update (extend or cancel) an existing membership
class UpdateMembership extends MembershipEvent {
  final MembershipEntity membership;
  const UpdateMembership(this.membership);
  @override
  List<Object?> get props => [membership];
}

/// Search by membership number
class SearchMembership extends MembershipEvent {
  final String membershipNumber;
  const SearchMembership(this.membershipNumber);
  @override
  List<Object?> get props => [membershipNumber];
}