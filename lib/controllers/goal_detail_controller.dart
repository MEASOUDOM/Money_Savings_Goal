import 'package:get/get.dart';

import '../controllers/dashboard_controller.dart';
import '../models/goal.dart';
import '../models/goal_transaction.dart';
import '../services/api_service.dart';

class GoalDetailController extends GetxController {
  GoalDetailController({required this.goalId});

  final int goalId;
  final loading = true.obs;
  final err = RxnString();
  final goal = Rxn<Goal>();
  final txns = <GoalTransaction>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadAll();
  }

  Future<void> loadAll() async {
    loading.value = true;
    err.value = null;

    try {
      final serverGoal = await ApiService.getGoalDetail(goalId);
      final t = await ApiService.getTransactions(goalId);
      Goal effectiveGoal = serverGoal;
      if (Get.isRegistered<DashboardController>()) {
        final local = Get.find<DashboardController>().localEditById(goalId);
        if (local != null) {
          effectiveGoal = Goal(
            id: serverGoal.id,
            name: local.name,
            currency: local.currency,
            goalAmount: local.goalAmount,
            savedAmount: serverGoal.savedAmount,
            imagePath: local.imagePath,
            note: local.note,
            targetDate: local.targetDate,
            createdAt: serverGoal.createdAt,
            updatedAt: serverGoal.updatedAt,
          );
        }
      }
      goal.value = effectiveGoal;
      txns.assignAll(t);
    } catch (e) {
      err.value = e.toString();
    } finally {
      loading.value = false;
    }
  }
}
