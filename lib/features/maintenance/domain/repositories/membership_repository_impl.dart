import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:event_management_system/features/maintenance/data/models/membership_model.dart';
import 'package:event_management_system/features/maintenance/domain/entities/membership_entity.dart';

import 'membership_repository.dart';

class MembershipRepositoryImpl implements MembershipRepository {
  static const _key = 'memberships';

  // ── Read all from SharedPreferences ──────────────────────────
  Future<List<MembershipModel>> _readAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return [];
    final List<dynamic> list = jsonDecode(raw);
    return list
        .map((e) => MembershipModel.fromMap(Map<String, dynamic>.from(e)))
        .toList();
  }

  // ── Write all to SharedPreferences ───────────────────────────
  Future<void> _writeAll(List<MembershipModel> list) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(list.map((m) => m.toMap()).toList());
    await prefs.setString(_key, encoded);
  }

  @override
  Future<List<MembershipEntity>> getAll() async {
    return _readAll();
  }

  @override
  Future<void> add(MembershipEntity membership) async {
    final list = await _readAll();
    list.add(MembershipModel.fromEntity(membership));
    await _writeAll(list);
  }

  @override
  Future<MembershipEntity?> findByNumber(String number) async {
    final list = await _readAll();
    try {
      return list.firstWhere(
            (m) => m.membershipNumber.toLowerCase() == number.toLowerCase(),
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> update(MembershipEntity membership) async {
    final list = await _readAll();
    final index = list.indexWhere(
          (m) => m.membershipNumber == membership.membershipNumber,
    );
    if (index != -1) {
      list[index] = MembershipModel.fromEntity(membership);
      await _writeAll(list);
    }
  }
}