import 'package:flutter/material.dart';
import '../models/goal.dart';
import 'goal_card.dart';

class ResponsiveGoalList extends StatelessWidget {
  final List<Goal> goals;
  final ValueChanged<Goal> onGoalTap;
  final void Function(int oldIndex, int newIndex)? onReorder;
  final ValueChanged<Goal>? onGoalLongPress;
  final EdgeInsets? padding;

  const ResponsiveGoalList({
    super.key,
    required this.goals,
    required this.onGoalTap,
    this.onReorder,
    this.onGoalLongPress,
    this.padding,
  });

  int _crossAxisCountForWidth(double width) {
    if (width >= 900) return 3;
    if (width >= 600) return 2;
    return 1;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = _crossAxisCountForWidth(constraints.maxWidth);
        if (crossAxisCount == 1 && onReorder != null) {
          return ReorderableListView.builder(
            buildDefaultDragHandles: false,
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: goals.length,
            onReorder: onReorder!,
            padding: padding,
            itemBuilder: (context, i) {
              final g = goals[i];
              return Container(
                key: ObjectKey(g),
                child: GoalCard(
                  goal: g,
                  onTap: () => onGoalTap(g),
                  onLongPress: onGoalLongPress == null ? null : () => onGoalLongPress!(g),
                  dragHandle: ReorderableDragStartListener(
                    index: i,
                    child: const Padding(
                      padding: EdgeInsets.all(2),
                      child: Icon(Icons.swap_vert_rounded, size: 16, color: Color(0xFF808A93)),
                    ),
                  ),
                ),
              );
            },
          );
        }

        if (crossAxisCount == 1) {
          return ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: goals.length,
            padding: padding,
            itemBuilder: (context, i) {
              final g = goals[i];
              return GoalCard(
                goal: g,
                onTap: () => onGoalTap(g),
                onLongPress: onGoalLongPress == null ? null : () => onGoalLongPress!(g),
              );
            },
          );
        }

        return GridView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: padding ?? const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            childAspectRatio: 2.4,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
          ),
          itemCount: goals.length,
          itemBuilder: (context, i) {
            final g = goals[i];
            return GoalCard(
              goal: g,
              onTap: () => onGoalTap(g),
              onLongPress: onGoalLongPress == null ? null : () => onGoalLongPress!(g),
            );
          },
        );
      },
    );
  }
}
