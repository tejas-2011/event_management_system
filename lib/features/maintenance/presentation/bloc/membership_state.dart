import 'package:equatable/equatable.dart';
import 'package:event_management_system/features/maintenance/domain/entities/membership_entity.dart';

abstract class MembershipState extends Equatable {
  const MembershipState();
  @override
  List<Object?> get props => [];
}

/// Initial — nothing loaded yet
class MembershipInitial extends MembershipState {
  const MembershipInitial();
}

/// Loading (any async op in progress)
class MembershipLoading extends MembershipState {
  const MembershipLoading();
}

/// All memberships loaded
class MembershipsLoaded extends MembershipState {
  final List<MembershipEntity> memberships;
  const MembershipsLoaded(this.memberships);
  @override
  List<Object?> get props => [memberships];
}

/// Add succeeded
class MembershipAdded extends MembershipState {
  final MembershipEntity membership;
  const MembershipAdded(this.membership);
  @override
  List<Object?> get props => [membership];
}

/// Update succeeded
class MembershipUpdated extends MembershipState {
  final MembershipEntity membership;
  const MembershipUpdated(this.membership);
  @override
  List<Object?> get props => [membership];
}

/// Search result
class MembershipSearchResult extends MembershipState {
  final MembershipEntity? result; // null = not found
  const MembershipSearchResult(this.result);
  @override
  List<Object?> get props => [result];
}

/// Any error
class MembershipError extends MembershipState {
  final String message;
  const MembershipError(this.message);
  @override
  List<Object?> get props => [message];
}