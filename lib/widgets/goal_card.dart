import 'dart:io' show File;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

import '../models/goal.dart';

class GoalCard extends StatelessWidget {
  final Goal goal;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final Widget? dragHandle;

  const GoalCard({
    super.key,
    required this.goal,
    required this.onTap,
    this.onLongPress,
    this.dragHandle,
  });

  Color _progressColor(double progress) {
    if (progress < 35) return const Color(0xFFE44D4D);
    if (progress < 70) return const Color(0xFFF2B31A);
    return const Color(0xFF2FAF4D);
  }

  @override
  Widget build(BuildContext context) {
    final sym = goal.currency.symbol;
    final hasImage = !kIsWeb &&
        (goal.imagePath != null && goal.imagePath!.trim().isNotEmpty);
    final progress = (goal.progress / 100.0).clamp(0, 1).toDouble();
    final remaining = (goal.remaining).clamp(0, double.infinity);
    final handle = dragHandle ??
        const Icon(Icons.swap_vert_rounded, size: 16, color: Color(0xFF808A93));
    return Card(
      elevation: 0,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        onLongPress: onLongPress,
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              handle,
              const SizedBox(width: 8),
              CircleAvatar(
                radius: 20,
                backgroundColor: const Color(0xFFE6E6E6),
                backgroundImage:
                    hasImage ? FileImage(File(goal.imagePath!)) : null,
                child: hasImage
                    ? null
                    : const Icon(Icons.image, color: Color(0xFF9DA3A7)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                goal.name,
                                style: const TextStyle(
                                    fontSize: 15, fontWeight: FontWeight.w600),
                                maxLines: 1,
                                softWrap: false,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerRight,
                              child: Text(
                                "$sym${goal.goalAmount.toStringAsFixed(0)}",
                                style: const TextStyle(
                                    fontSize: 15, fontWeight: FontWeight.w600),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 6,
                        backgroundColor: const Color(0xFFE3E3E3),
                        valueColor: AlwaysStoppedAnimation<Color>(
                            _progressColor(goal.progress)),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            "$sym${goal.savedAmount.toStringAsFixed(0)}",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            "$sym${remaining.toStringAsFixed(0)}",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.right,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
