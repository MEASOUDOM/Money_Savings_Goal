import 'package:get/get.dart';

import '../models/goal.dart';
import '../services/api_service.dart';

class DashboardController extends GetxController {
  final loading = true.obs;
  final err = RxnString();
  final goals = <Goal>[].obs;
  final List<Goal> _serverGoals = [];
  final Map<String, Goal> _localEdits = {};
  final Set<String> _localDeletes = {};

  @override
  void onInit() {
    super.onInit();
    loadGoals();
  }

  Future<void> loadGoals() async {
    loading.value = true;
    err.value = null;

    try {
      final list = await ApiService.getGoals();
      _serverGoals
        ..clear()
        ..addAll(list);
      _rebuildGoals();
    } catch (e) {
      err.value = e.toString();
    } finally {
      loading.value = false;
    }
  }

  void applyLocalEdit(Goal original, Goal updated) {
    final key = _goalKey(original);
    _localEdits[key] = updated;
    _localDeletes.remove(key);
    _rebuildGoals();
  }

  Goal? localEditById(int goalId) {
    for (final goal in _localEdits.values) {
      if (goal.id == goalId) return goal;
    }
    return null;
  }

  void removeLocal(Goal goal) {
    final key = _goalKey(goal);
    _localDeletes.add(key);
    _localEdits.remove(key);
    _rebuildGoals();
  }

  String _goalKey(Goal goal) => goal.stableKey;

  void _rebuildGoals() {
    final merged = <Goal>[];
    for (final g in _serverGoals) {
      final key = _goalKey(g);
      if (_localDeletes.contains(key)) continue;
      merged.add(_localEdits[key] ?? g);
    }
    for (final entry in _localEdits.entries) {
      if (_localDeletes.contains(entry.key)) continue;
      final exists = _serverGoals.any((g) => _goalKey(g) == entry.key);
      if (!exists) merged.add(entry.value);
    }
    goals.assignAll(merged);
  }
}
