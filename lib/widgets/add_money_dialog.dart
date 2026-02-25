import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme/app_tokens.dart';

class AddMoneyDialog extends StatefulWidget {
  final int goalId;
  final VoidCallback onDone;
  final num? maxSaving;
  final num? maxWithdraw;

  const AddMoneyDialog({
    super.key,
    required this.goalId,
    required this.onDone,
    this.maxSaving,
    this.maxWithdraw,
  });

  @override
  State<AddMoneyDialog> createState() => _AddMoneyDialogState();
}

class _AddMoneyDialogState extends State<AddMoneyDialog> {
  final amountCtrl = TextEditingController();
  final noteCtrl = TextEditingController();
  int type = 1; // 1 saving, 2 withdraw
  String? errText;

  InputDecoration _fieldDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      isDense: true,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.black12),
      ),
    );
  }

  Future<void> _submit() async {
    final amount = num.tryParse(amountCtrl.text.trim()) ?? 0;
    if (amount <= 0) return;

    if (type == 1 && widget.maxSaving != null && amount > widget.maxSaving!) {
      setState(() {
        errText =
            "Amount exceeds remaining: ${widget.maxSaving!.toStringAsFixed(2)}";
      });
      return;
    }
    if (type == 2 &&
        widget.maxWithdraw != null &&
        amount > widget.maxWithdraw!) {
      setState(() {
        errText =
            "Amount exceeds available: ${widget.maxWithdraw!.toStringAsFixed(2)}";
      });
      return;
    }

    try {
      if (type == 1) {
        await ApiService.addSaving(widget.goalId, amount,
            noteCtrl.text.trim().isEmpty ? null : noteCtrl.text.trim());
      } else {
        await ApiService.addWithdraw(widget.goalId, amount,
            noteCtrl.text.trim().isEmpty ? null : noteCtrl.text.trim());
      }
      widget.onDone();
      if (mounted) Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Failed: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return SafeArea(
      child: Center(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
              AppSpacing.base, 12, AppSpacing.base, 12 + bottomInset),
          child: Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            elevation: 6,
            shadowColor: Colors.black12,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.base),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      "Add new Savings or Withdraw",
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: amountCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: _fieldDecoration("Amount"),
                      onChanged: (_) {
                        if (errText != null) {
                          setState(() => errText = null);
                        }
                      },
                    ),
                    if (errText != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        errText!,
                        style: const TextStyle(color: Colors.red, fontSize: 12),
                      ),
                    ],
                    const SizedBox(height: 10),
                    TextField(
                        controller: noteCtrl,
                        decoration: _fieldDecoration("Note")),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: Colors.black12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: InkWell(
                              onTap: () => setState(() => type = 1),
                              borderRadius: BorderRadius.circular(10),
                              child: Row(
                                children: [
                                  Radio<int>(
                                    value: 1,
                                    groupValue: type,
                                    onChanged: (v) =>
                                        setState(() => type = v ?? 1),
                                    activeColor: const Color(0xFF2FAF4D),
                                  ),
                                  const Text("Saving"),
                                ],
                              ),
                            ),
                          ),
                          Expanded(
                            child: InkWell(
                              onTap: () => setState(() => type = 2),
                              borderRadius: BorderRadius.circular(10),
                              child: Row(
                                children: [
                                  Radio<int>(
                                    value: 2,
                                    groupValue: type,
                                    onChanged: (v) =>
                                        setState(() => type = v ?? 2),
                                    activeColor: const Color(0xFF8B2B2B),
                                  ),
                                  const Text("Withdraw"),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(color: Colors.black12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Text("Date:"),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFDDE9E9),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Text(
                              "Today",
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(context),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.black87,
                              backgroundColor: Colors.white,
                              side: const BorderSide(color: Colors.black12),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18)),
                            ),
                            child: const Text("Cancel"),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _submit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.teal,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18)),
                            ),
                            child: const Text("Done"),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
