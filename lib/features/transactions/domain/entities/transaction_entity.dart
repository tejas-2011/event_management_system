enum TransactionType { payment, refund, adjustment }

class TransactionEntity {
  final String id;
  final String membershipNumber;
  final String memberName;
  final double amount;
  final TransactionType type;
  final DateTime date;
  final String notes;

  const TransactionEntity({
    required this.id,
    required this.membershipNumber,
    required this.memberName,
    required this.amount,
    required this.type,
    required this.date,
    required this.notes,
  });

  String get typeLabel {
    switch (type) {
      case TransactionType.payment:
        return 'Payment';
      case TransactionType.refund:
        return 'Refund';
      case TransactionType.adjustment:
        return 'Adjustment';
    }
  }

  factory TransactionEntity.fromJson(Map<String, dynamic> json) {
    return TransactionEntity(
      id: json['id'] as String,
      membershipNumber: json['membershipNumber'] as String,
      memberName: json['memberName'] as String,
      amount: (json['amount'] as num).toDouble(),
      type: TransactionType.values.firstWhere(
            (e) => e.name == json['type'],
        orElse: () => TransactionType.payment,
      ),
      date: DateTime.parse(json['date'] as String),
      notes: json['notes'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'membershipNumber': membershipNumber,
    'memberName': memberName,
    'amount': amount,
    'type': type.name,
    'date': date.toIso8601String(),
    'notes': notes,
  };
}