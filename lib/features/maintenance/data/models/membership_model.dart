import 'package:event_management_system/features/maintenance/domain/entities/membership_entity.dart';

class MembershipModel extends MembershipEntity {
  const MembershipModel({
    required super.membershipNumber,
    required super.memberName,
    required super.email,
    required super.phone,
    required super.address,
    required super.dateOfBirth,
    required super.duration,
    required super.startDate,
    required super.expiryDate,
    required super.status,
  });

  factory MembershipModel.fromEntity(MembershipEntity e) {
    return MembershipModel(
      membershipNumber: e.membershipNumber,
      memberName: e.memberName,
      email: e.email,
      phone: e.phone,
      address: e.address,
      dateOfBirth: e.dateOfBirth,
      duration: e.duration,
      startDate: e.startDate,
      expiryDate: e.expiryDate,
      status: e.status,
    );
  }

  factory MembershipModel.fromMap(Map<String, dynamic> map) {
    return MembershipModel(
      membershipNumber: map['membershipNumber'] as String,
      memberName: map['memberName'] as String,
      email: map['email'] as String,
      phone: map['phone'] as String,
      address: map['address'] as String,
      dateOfBirth: DateTime.parse(map['dateOfBirth'] as String),
      duration: MembershipDuration.values[map['duration'] as int],
      startDate: DateTime.parse(map['startDate'] as String),
      expiryDate: DateTime.parse(map['expiryDate'] as String),
      status: MembershipStatus.values[map['status'] as int],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'membershipNumber': membershipNumber,
      'memberName': memberName,
      'email': email,
      'phone': phone,
      'address': address,
      'dateOfBirth': dateOfBirth.toIso8601String(),
      'duration': duration.index,
      'startDate': startDate.toIso8601String(),
      'expiryDate': expiryDate.toIso8601String(),
      'status': status.index,
    };
  }
}