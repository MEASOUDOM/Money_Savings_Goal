import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/dashboard_controller.dart';
import '../models/goal.dart';
import '../theme/app_tokens.dart';
import '../widgets/create_goal_dialog.dart';
import '../widgets/edit_goal_dialog.dart';
import '../widgets/responsive_goal_list.dart';
import 'goal_detail_screen.dart';
import 'settings_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  void _openEditDialog(
      BuildContext context, DashboardController controller, Goal goal) {
    showDialog(
      context: context,
      builder: (_) => EditGoalDialog(
        goal: goal,
        onUpdated: (updated) {
          controller.applyLocalEdit(goal, updated);
        },
      ),
    );
  }

  void _removeGoalLocal(
      BuildContext context, DashboardController controller, Goal goal) {
    controller.removeLocal(goal);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Removed locally (not deleted from DB).")),
    );
  }

  void _showGoalActions(
      BuildContext context, DashboardController controller, Goal goal) {
    final parentContext = context;
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 36),
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
            decoration: BoxDecoration(
              color: const Color(0xFFD8D8D8),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  goal.name,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w700),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                _actionButton(
                  label: "Edit",
                  onTap: () {
                    Navigator.pop(dialogContext);
                    _openEditDialog(parentContext, controller, goal);
                  },
                ),
                const SizedBox(height: 12),
                _actionButton(
                  label: "Delete",
                  onTap: () {
                    Navigator.pop(dialogContext);
                    _removeGoalLocal(parentContext, controller, goal);
                  },
                ),
                const SizedBox(height: 12),
                _actionButton(
                  label: "Cancel",
                  onTap: () => Navigator.pop(dialogContext),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _actionButton({required String label, required VoidCallback onTap}) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF9E9E9E),
          foregroundColor: Colors.black,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(DashboardController());
    return Scaffold(
      backgroundColor: Colors.white,
      drawer: Drawer(
        child: ListView(
          children: [
            const DrawerHeader(child: Text("Menu")),
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text("Settings"),
              onTap: () {
                Get.back();
                Get.to(() => const SettingsScreen());
              },
            ),
          ],
        ),
      ),
      body: Obx(() {
        if (controller.loading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.err.value != null) {
          return Center(child: Text("Error: ${controller.err.value}"));
        }
        final goals = controller.goals.toList();
        return SafeArea(
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 0),
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.base, vertical: AppSpacing.base),
                decoration: BoxDecoration(
                  color: AppColors.slate,
                  borderRadius: BorderRadius.circular(0),
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Get.to(() => const SettingsScreen()),
                      icon: const Icon(Icons.settings, color: AppColors.gold),
                    ),
                    const Expanded(
                      child: Center(
                        child: Text(
                          "Dashboard",
                          style: TextStyle(
                            color: AppColors.gold,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: controller.loadGoals,
                  child: ResponsiveGoalList(
                    goals: goals,
                    onGoalTap: (g) async {
                      if (g.id <= 0) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                                "This item has invalid ID in DB. Please fix goals.id to unique AUTO_INCREMENT."),
                          ),
                        );
                        return;
                      }
                      await Get.to(() => GoalDetailScreen(goalId: g.id));
                      controller.loadGoals();
                    },
                    onGoalLongPress: (g) =>
                        _showGoalActions(context, controller, g),
                    onReorder: (oldIndex, newIndex) {
                      if (newIndex > oldIndex) {
                        newIndex -= 1;
                      }
                      final item = controller.goals.removeAt(oldIndex);
                      controller.goals.insert(newIndex, item);
                    },
                  ),
                ),
              ),
            ],
          ),
        );
      }),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showDialog(
            context: context,
            builder: (_) => CreateGoalDialog(onCreated: controller.loadGoals),
          );
        },
        backgroundColor: Colors.white,
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: const Icon(Icons.add, color: AppColors.teal),
      ),
    );
  }
}
