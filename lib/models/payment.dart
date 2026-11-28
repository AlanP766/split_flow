class Payment {
  final String id;
  final String groupId;
  final String fromId;
  final String toId;
  final double amount;
  final DateTime date;

  Payment({
    required this.id,
    required this.groupId,
    required this.fromId,
    required this.toId,
    required this.amount,
    required this.date,
  });
}

/// Deuda calculada (no se guarda, se deriva de gastos y pagos).
class Debt {
  final String fromId;
  final String toId;
  final double amount;
  const Debt({required this.fromId, required this.toId, required this.amount});
}
