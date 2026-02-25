import 'dart:io' show File;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../controllers/dashboard_controller.dart';
import '../controllers/goal_detail_controller.dart';
import '../models/goal.dart';
import '../theme/app_tokens.dart';
import '../widgets/add_money_dialog.dart';
import '../widgets/edit_goal_dialog.dart';
import '../widgets/target_date_dialog.dart';

class GoalDetailScreen extends StatelessWidget {
  final int goalId;
  const GoalDetailScreen({super.key, required this.goalId});

  String typeText(int t) =>
      t == 1 ? "Saving" : (t == 2 ? "Withdraw" : "Transfer");

  @override
  Widget build(BuildContext context) {
    final tag = goalId.toString();
    final controller = Get.put(GoalDetailController(goalId: goalId), tag: tag);
    return DefaultTabController(
      length: 2,
      child: Obx(() {
        final goalName = controller.goal.value?.name ?? "Goal";
        return Scaffold(
          backgroundColor: AppColors.slate,
          body: SafeArea(
            child: Column(
              children: [
                Container(
                  margin: EdgeInsets.zero,
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.base, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.slate,
                    borderRadius: BorderRadius.circular(0),
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Get.back(),
                        icon:
                            const Icon(Icons.arrow_back, color: AppColors.gold),
                      ),
                      Expanded(
                        child: Center(
                          child: Text(
                            goalName,
                            style: const TextStyle(
                              color: AppColors.gold,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: controller.goal.value == null
                            ? null
                            : () {
                                showDialog(
                                  context: context,
                                  builder: (_) => EditGoalDialog(
                                    goal: controller.goal.value!,
                                    onUpdated: (updated) {
                                      final oldGoal = controller.goal.value;
                                      controller.goal.value = updated;
                                      controller.goal.refresh();
                                      if (oldGoal != null &&
                                          Get.isRegistered<
                                              DashboardController>()) {
                                        Get.find<DashboardController>()
                                            .applyLocalEdit(oldGoal, updated);
                                      }
                                    },
                                  ),
                                );
                              },
                        icon: const Icon(Icons.edit, color: AppColors.gold),
                      ),
                    ],
                  ),
                ),
                Container(
                  margin: EdgeInsets.zero,
                  decoration: BoxDecoration(
                    color: AppColors.slate,
                    borderRadius: BorderRadius.circular(0),
                  ),
                  child: const TabBar(
                    indicatorColor: AppColors.gold,
                    indicatorWeight: 2,
                    labelColor: Colors.white,
                    unselectedLabelColor: Color(0xFFB7BCC1),
                    labelStyle: TextStyle(fontWeight: FontWeight.w600),
                    tabs: [
                      Tab(text: "GOAL"),
                      Tab(text: "RECORDS"),
                    ],
                  ),
                ),
                Expanded(
                  child: Container(
                    margin: EdgeInsets.zero,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(0),
                    ),
                    child: controller.loading.value
                        ? const Center(child: CircularProgressIndicator())
                        : controller.err.value != null
                            ? Center(
                                child: Text("Error: ${controller.err.value}"))
                            : TabBarView(
                                children: [
                                  _goalTab(context, controller),
                                  _recordsTab(controller),
                                ],
                              ),
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _goalTab(BuildContext context, GoalDetailController controller) {
    final g = controller.goal.value!;
    final sym = g.currency.symbol;
    final hasImage =
        !kIsWeb && (g.imagePath != null && g.imagePath!.trim().isNotEmpty);
    final progress = (g.progress / 100).clamp(0.0, 1.0);
    final note = (g.note ?? "").trim();
    final targetDate = g.targetDate;
    DateTime? parsedTarget;
    if (targetDate != null && targetDate.trim().isNotEmpty) {
      parsedTarget = DateTime.tryParse(targetDate);
    }
    final targetLabel = parsedTarget == null
        ? null
        : "Target on ${DateFormat('dd MMM yyyy').format(parsedTarget)}";
    final hasReachedTarget =
        parsedTarget != null && DateTime.now().isAfter(parsedTarget);

    return LayoutBuilder(
      builder: (context, constraints) {
        final noteWidth = constraints.maxWidth * 0.85;
        final actionWidth = constraints.maxWidth * 0.8;
        const buttonHeight = 44.0;
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: IntrinsicHeight(
              child: Column(
                children: [
                  const SizedBox(height: AppSpacing.base),
                  SizedBox(
                    width: 150,
                    height: 150,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        CircularProgressIndicator(
                          value: progress,
                          strokeWidth: 6,
                          backgroundColor: const Color(0xFFE1E1E1),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                              Color(0xFFE034B5)),
                        ),
                        CircleAvatar(
                          radius: 56,
                          backgroundColor: Colors.grey.shade300,
                          backgroundImage:
                              hasImage ? FileImage(File(g.imagePath!)) : null,
                          child: hasImage
                              ? null
                              : const Icon(Icons.image,
                                  size: 38, color: Colors.black38),
                        ),
                        Positioned(
                          bottom: 10,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE034B5),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              "${g.progress.toStringAsFixed(0)}%",
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text("SAVED",
                      style: TextStyle(fontSize: 11, color: Color(0xFF7A7A7A))),
                  const SizedBox(height: 2),
                  Text(
                    "$sym${g.savedAmount.toStringAsFixed(2)}",
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: AppSpacing.base),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _stat(
                          "REMAINING", "$sym${g.remaining.toStringAsFixed(2)}"),
                      _stat("GOAL", "$sym${g.goalAmount.toStringAsFixed(2)}"),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.base),
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: AppSpacing.base),
                    child: Align(
                      alignment: Alignment.center,
                      child: SizedBox(
                        width: noteWidth,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(color: Colors.black12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            note.isEmpty ? "Note" : note,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: note.isEmpty
                                  ? Colors.black38
                                  : Colors.black87,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.base),
                  Expanded(
                    child: SizedBox(
                      width: double.infinity,
                      child: Stack(
                        alignment: Alignment.topCenter,
                        children: [
                          Positioned.fill(
                            top: buttonHeight / 2,
                            child: Container(
                              color: AppColors.slate,
                              padding: const EdgeInsets.fromLTRB(0, 28, 0, 16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    width: actionWidth,
                                    child: OutlinedButton(
                                      onPressed: () {
                                        final current = controller.goal.value!;
                                        showDialog(
                                          context: context,
                                          builder: (_) => TargetDateDialog(
                                            initialDate: current.targetDate,
                                            onSaved: (date) {
                                              final updated = Goal(
                                                id: current.id,
                                                name: current.name,
                                                currency: current.currency,
                                                goalAmount: current.goalAmount,
                                                savedAmount:
                                                    current.savedAmount,
                                                imagePath: current.imagePath,
                                                note: current.note,
                                                targetDate: date,
                                              );
                                              controller.goal.value = updated;
                                              controller.goal.refresh();
                                              if (Get.isRegistered<
                                                  DashboardController>()) {
                                                Get.find<DashboardController>()
                                                    .applyLocalEdit(
                                                        current, updated);
                                              }
                                            },
                                          ),
                                        );
                                      },
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: Colors.white,
                                        side: const BorderSide(
                                            color: Color(0xFF7A8A96)),
                                        shape: const StadiumBorder(),
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 10),
                                      ),
                                      child: Text(
                                          targetLabel ?? "Set Target date"),
                                    ),
                                  ),
                                  if (hasReachedTarget)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 6),
                                      child: Text(
                                        "You have reach or passed your target date",
                                        style: TextStyle(
                                            color: Colors.yellow.shade700,
                                            fontSize: 12),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(
                            width: actionWidth,
                            height: buttonHeight,
                            child: ElevatedButton(
                              onPressed: () {
                                showModalBottomSheet(
                                  context: context,
                                  isScrollControlled: true,
                                  backgroundColor: Colors.transparent,
                                  builder: (_) => AddMoneyDialog(
                                    goalId: controller.goalId,
                                    onDone: controller.loadAll,
                                    maxSaving:
                                        g.remaining < 0 ? 0 : g.remaining,
                                    maxWithdraw:
                                        g.savedAmount < 0 ? 0 : g.savedAmount,
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: const Color(0xFF2F3A44),
                                elevation: 2,
                                shadowColor: Colors.black26,
                                side:
                                    const BorderSide(color: Color(0xFFD9D9D9)),
                                shape: const StadiumBorder(),
                                padding: const EdgeInsets.symmetric(
                                    vertical: 8, horizontal: 12),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(5),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: Border.all(color: AppColors.teal),
                                    ),
                                    child: const Icon(Icons.add,
                                        size: 18, color: AppColors.teal),
                                  ),
                                  const SizedBox(width: 10),
                                  const Text(
                                    "Add saving",
                                    style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _recordsTab(GoalDetailController controller) {
    final sym = controller.goal.value!.currency.symbol;
    final fmt = DateFormat("dd MMM yyyy");

    if (controller.txns.isEmpty) {
      return const Center(child: Text("No records yet"));
    }

    return ListView.builder(
      itemCount: controller.txns.length,
      itemBuilder: (context, i) {
        final t = controller.txns[i];
        final isWithdraw = t.type == 2;
        final sign = isWithdraw ? "-" : "+";

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: ListTile(
            title: Text(fmt.format(t.txnDate)),
            subtitle:
                Text(typeText(t.type) + (t.note != null ? " • ${t.note}" : "")),
            trailing: Text(
              "$sign $sym${t.amount.toStringAsFixed(2)}",
              style: TextStyle(
                  color: isWithdraw ? Colors.red : Colors.green,
                  fontWeight: FontWeight.w600),
            ),
          ),
        );
      },
    );
  }

  Widget _stat(String label, String value) {
    return Column(
      children: [
        Text(label,
            style: const TextStyle(color: Color(0xFF7A7A7A), fontSize: 11)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
      ],
    );
  }
}
