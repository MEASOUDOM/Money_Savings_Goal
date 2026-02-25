class GoalTransaction {
  final int id;
  final int goalId;
  final int type; // 1 saving, 2 withdraw, 3 transfer
  final num amount;
  final String? note;
  final DateTime txnDate;

  GoalTransaction({
    required this.id,
    required this.goalId,
    required this.type,
    required this.amount,
    required this.txnDate,
    this.note,
  });

  factory GoalTransaction.fromJson(Map<String, dynamic> json) {
    return GoalTransaction(
      id: json["id"],
      goalId: json["goal_id"],
      type: json["type"],
      amount: num.parse(json["amount"].toString()),
      note: json["note"],
      txnDate: DateTime.parse(json["txn_date"]),
    );
  }
}
