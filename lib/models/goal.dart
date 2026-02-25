import 'currency.dart';

class Goal {
  final int id;
  final String name;
  final String? imagePath;
  final String? note;
  final Currency currency;
  final num goalAmount;
  final num savedAmount;
  final String? targetDate;
  final String? createdAt;
  final String? updatedAt;

  Goal({
    required this.id,
    required this.name,
    required this.currency,
    required this.goalAmount,
    required this.savedAmount,
    this.imagePath,
    this.note,
    this.targetDate,
    this.createdAt,
    this.updatedAt,
  });

  num get remaining => (goalAmount - savedAmount);
  double get progress {
    if (goalAmount <= 0) return 0;
    final p = (savedAmount / goalAmount) * 100;
    return p.clamp(0, 100).toDouble();
  }

  String get stableKey {
    if (id > 0) return "id:$id";
    if (createdAt != null && createdAt!.trim().isNotEmpty) {
      return "created:${createdAt!.trim()}";
    }
    if (updatedAt != null && updatedAt!.trim().isNotEmpty) {
      return "updated:${updatedAt!.trim()}";
    }
    return "fallback:$id|$name|$goalAmount|$savedAmount|${targetDate ?? ''}|${imagePath ?? ''}|${note ?? ''}";
  }

  factory Goal.fromJson(Map<String, dynamic> json) {
    return Goal(
      id: int.tryParse((json["id"] ?? "").toString()) ?? 0,
      name: json["name"],
      imagePath: json["image_path"],
      note: json["note"],
      currency: Currency.fromJson(json["currency"]),
      goalAmount: num.parse(json["goal_amount"].toString()),
      savedAmount: num.parse(json["saved_amount"].toString()),
      targetDate: json["target_date"],
      createdAt: json["created_at"]?.toString(),
      updatedAt: json["updated_at"]?.toString(),
    );
  }
}
