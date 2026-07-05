enum TransactionType { transfer, payment }

class Transaction {
  const Transaction({
    required this.id,
    required this.type,
    required this.counterparty,
    required this.amount,
    required this.createdAt,
  });

  final String id;
  final TransactionType type;
  final String counterparty;
  final double amount;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.name,
        'counterparty': counterparty,
        'amount': amount,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'] as String,
      type: TransactionType.values.byName(json['type'] as String),
      counterparty: json['counterparty'] as String,
      amount: (json['amount'] as num).toDouble(),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}
