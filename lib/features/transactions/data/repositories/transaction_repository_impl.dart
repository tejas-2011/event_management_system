import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:event_management_system/features/transactions/domain/entities/transaction_entity.dart';
import 'package:event_management_system/features/transactions/domain/repositories/transaction_repository.dart';

class TransactionRepositoryImpl implements TransactionRepository {
  static const _key = 'ems_transactions_list';

  @override
  Future<List<TransactionEntity>> getTransactions() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return [];
    try {
      final List<dynamic> decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((e) => TransactionEntity.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  @override
  Future<void> addTransaction(TransactionEntity tx) async {
    final prefs = await SharedPreferences.getInstance();
    final list = await getTransactions();
    list.add(tx);
    await prefs.setString(
      _key,
      jsonEncode(list.map((e) => e.toJson()).toList()),
    );
  }
}