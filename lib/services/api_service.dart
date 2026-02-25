import 'dart:convert';
import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/currency.dart';
import '../models/goal.dart';
import '../models/goal_transaction.dart';

class ApiService {
  static String get _base => ApiConfig.baseUrl;

  static Future<List<Currency>> getCurrencies() async {
    final res = await http.get(Uri.parse("$_base/api/currencies"));
    if (res.statusCode != 200) {
      throw Exception("Failed currencies: ${res.body}");
    }
    final data = jsonDecode(res.body) as List;
    return data.map((e) => Currency.fromJson(e)).toList();
  }

  static Future<List<Goal>> getGoals() async {
    final res = await http.get(Uri.parse("$_base/api/goals"));
    if (res.statusCode != 200) throw Exception("Failed goals: ${res.body}");
    final data = jsonDecode(res.body) as List;
    return data.map((e) => Goal.fromJson(e)).toList();
  }

  static Future<Goal> getGoalDetail(int goalId) async {
    final res = await http.get(Uri.parse("$_base/api/goals/$goalId"));
    if (res.statusCode != 200) {
      throw Exception("Failed goal detail: ${res.body}");
    }
    return Goal.fromJson(jsonDecode(res.body));
  }

  static Future<Goal> createGoal({
    required String name,
    required int currencyId,
    required num goalAmount,
    String? note,
    String? imagePath,
    String? targetDate, // yyyy-MM-dd
  }) async {
    final body = {
      "name": name,
      "currency_id": currencyId,
      "goal_amount": goalAmount,
      "note": note,
      "image_path": imagePath,
      "target_date": targetDate,
    };

    final res = await http.post(
      Uri.parse("$_base/api/goals"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(body),
    );

    if (res.statusCode != 200) {
      throw Exception("Create goal failed: ${res.body}");
    }
    return Goal.fromJson(jsonDecode(res.body));
  }

  static Future<Goal> updateGoal({
    required int goalId,
    required String name,
    required int currencyId,
    required num goalAmount,
    String? note,
    String? imagePath,
    String? targetDate, // yyyy-MM-dd
  }) async {
    final body = {
      "name": name,
      "currency_id": currencyId,
      "goal_amount": goalAmount,
      "note": note,
      "image_path": imagePath,
      "target_date": targetDate,
    };
    final baseUri = Uri.parse("$_base/api/goals/$goalId");
    final updateSuffixUri = Uri.parse("$_base/api/goals/$goalId/update");
    final updatePrefixUri = Uri.parse("$_base/api/goals/update/$goalId");
    final headers = {"Content-Type": "application/json"};
    final encodedBody = jsonEncode(body);

    final requests = <MapEntry<String, Uri>>[
      MapEntry("PATCH", baseUri),
      MapEntry("PUT", baseUri),
      MapEntry("POST", baseUri),
      MapEntry("POST", updateSuffixUri),
      MapEntry("POST", updatePrefixUri),
    ];

    http.Response? success;
    http.Response? lastResponse;

    for (final req in requests) {
      http.Response res;
      switch (req.key) {
        case "PATCH":
          res =
              await http.patch(req.value, headers: headers, body: encodedBody);
          break;
        case "PUT":
          res = await http.put(req.value, headers: headers, body: encodedBody);
          break;
        default:
          res = await http.post(req.value, headers: headers, body: encodedBody);
      }
      lastResponse = res;
      if (res.statusCode == 200 ||
          res.statusCode == 201 ||
          res.statusCode == 204) {
        success = res;
        break;
      }
    }

    if (success == null) {
      throw Exception(
          "Update goal failed: ${lastResponse?.body ?? "unknown error"}");
    }

    if (success.statusCode == 204 || success.body.trim().isEmpty) {
      return getGoalDetail(goalId);
    }

    final decoded = jsonDecode(success.body);
    if (decoded is Map<String, dynamic>) {
      if (decoded["id"] != null) {
        return Goal.fromJson(decoded);
      }
      final wrapped = decoded["data"] ?? decoded["goal"];
      if (wrapped is Map<String, dynamic>) {
        return Goal.fromJson(wrapped);
      }
    }

    return getGoalDetail(goalId);
  }

  static Future<List<GoalTransaction>> getTransactions(int goalId) async {
    final res =
        await http.get(Uri.parse("$_base/api/goals/$goalId/transactions"));
    if (res.statusCode != 200) {
      throw Exception("Failed transactions: ${res.body}");
    }
    final data = jsonDecode(res.body) as List;
    return data.map((e) => GoalTransaction.fromJson(e)).toList();
  }

  static Future<void> addSaving(int goalId, num amount, String? note) async {
    final res = await http.post(
      Uri.parse("$_base/api/goals/$goalId/saving"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"amount": amount, "note": note}),
    );
    if (res.statusCode != 200) throw Exception("Saving failed: ${res.body}");
  }

  static Future<void> addWithdraw(int goalId, num amount, String? note) async {
    final res = await http.post(
      Uri.parse("$_base/api/goals/$goalId/withdraw"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"amount": amount, "note": note}),
    );
    if (res.statusCode != 200) throw Exception("Withdraw failed: ${res.body}");
  }

  static Future<void> transfer({
    required int fromGoalId,
    required int toGoalId,
    required num amount,
    String? note,
  }) async {
    final res = await http.post(
      Uri.parse("$_base/api/transfer"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "from_goal_id": fromGoalId,
        "to_goal_id": toGoalId,
        "amount": amount,
        "note": note,
      }),
    );
    if (res.statusCode != 200) throw Exception("Transfer failed: ${res.body}");
  }
}
