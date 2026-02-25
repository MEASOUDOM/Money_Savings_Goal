import 'package:flutter/material.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text("Settings")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: Row(
                  children: [
                    const Expanded(child: Text("Default Currency: \$")),
                    ElevatedButton(onPressed: () {}, child: const Text("Change")),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("How Much To Save options"),
                    RadioListTile(
                      value: 1,
                      groupValue: 1,
                      onChanged: (_) {},
                      activeColor: scheme.primary,
                      title: const Text("Daily, Weekly, Monthly"),
                    ),
                    RadioListTile(
                      value: 2,
                      groupValue: 1,
                      onChanged: (_) {},
                      activeColor: scheme.primary,
                      title: const Text("Daily, Biweekly, Monthly"),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
