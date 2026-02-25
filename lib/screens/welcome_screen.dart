import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../theme/app_tokens.dart';
import 'dashboard_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.slate,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.base),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'wellcome',
                  style: TextStyle(
                    color: AppColors.gold,
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.base),
                const Text(
                  'Money Saving',
                  style: TextStyle(
                    color: AppColors.gold,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.base),
                const Text(
                  'Dont save\nwhat is left After Spending\nBut Spend\nwhat is left After Savings',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    height: 1.3,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: 40),
                GestureDetector(
                  onTap: () => Get.off(() => const DashboardScreen()),
                  child: const CircleAvatar(
                    radius: 26,
                    backgroundColor: AppColors.gold,
                    child: Icon(Icons.arrow_forward, color: Colors.black87),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
