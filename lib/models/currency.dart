class Currency {
  final int id;
  final String code;
  final String symbol;
  final String name;

  Currency({
    required this.id,
    required this.code,
    required this.symbol,
    required this.name,
  });

  factory Currency.fromJson(Map<String, dynamic> json) {
    return Currency(
      id: json["id"],
      code: json["code"],
      symbol: json["symbol"],
      name: json["name"],
    );
  }
}
