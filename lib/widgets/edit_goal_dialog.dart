import 'dart:io' show File;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/currency.dart';
import '../models/goal.dart';
import '../services/api_service.dart';
import '../theme/app_tokens.dart';

class EditGoalDialog extends StatefulWidget {
  final Goal goal;
  final ValueChanged<Goal> onUpdated;

  const EditGoalDialog(
      {super.key, required this.goal, required this.onUpdated});

  @override
  State<EditGoalDialog> createState() => _EditGoalDialogState();
}

class _EditGoalDialogState extends State<EditGoalDialog> {
  final nameCtrl = TextEditingController();
  final amountCtrl = TextEditingController();
  final noteCtrl = TextEditingController();
  final _picker = ImagePicker();
  XFile? _pickedImage;

  List<Currency> currencies = [];
  Currency? selected;
  bool loading = true;
  bool submitting = false;
  String? err;

  @override
  void initState() {
    super.initState();
    nameCtrl.text = widget.goal.name;
    amountCtrl.text = widget.goal.goalAmount.toStringAsFixed(0);
    noteCtrl.text = widget.goal.note ?? "";
    _loadCurrencies();
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    amountCtrl.dispose();
    noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadCurrencies() async {
    try {
      final list = await ApiService.getCurrencies();
      Currency? current;
      for (final c in list) {
        if (c.id == widget.goal.currency.id) {
          current = c;
          break;
        }
      }
      final currentCurrency = current ?? widget.goal.currency;
      final merged = list.any((c) => c.id == currentCurrency.id)
          ? list
          : [currentCurrency, ...list];
      setState(() {
        currencies = merged;
        selected = currentCurrency;
        loading = false;
      });
    } catch (e) {
      setState(() {
        currencies = [widget.goal.currency];
        selected = widget.goal.currency;
        err = e.toString();
        loading = false;
      });
    }
  }

  Future<void> _pickImage() async {
    final file = await _picker.pickImage(source: ImageSource.gallery);
    if (file == null) return;
    setState(() {
      _pickedImage = file;
    });
  }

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
    final name = nameCtrl.text.trim();
    final amount = num.tryParse(amountCtrl.text.trim()) ?? 0;
    if (name.isEmpty || amount <= 0 || selected == null || submitting) return;

    final imagePath = _pickedImage?.path ?? widget.goal.imagePath;
    final normalizedImagePath =
        imagePath == null || imagePath.trim().isEmpty ? null : imagePath.trim();
    final normalizedNote =
        noteCtrl.text.trim().isEmpty ? null : noteCtrl.text.trim();

    setState(() => submitting = true);
    try {
      final updated = await ApiService.updateGoal(
        goalId: widget.goal.id,
        name: name,
        currencyId: selected!.id,
        goalAmount: amount,
        note: normalizedNote,
        imagePath: normalizedImagePath,
        targetDate: widget.goal.targetDate,
      );
      widget.onUpdated(updated);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Update failed: $e")),
      );
    } finally {
      if (mounted) setState(() => submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasPickedImage = _pickedImage != null && !kIsWeb;
    final hasExistingImage = !kIsWeb &&
        widget.goal.imagePath != null &&
        widget.goal.imagePath!.trim().isNotEmpty;
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
      backgroundColor: AppColors.dialogBg,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.base),
          child: loading
              ? const SizedBox(
                  height: 160,
                  child: Center(child: CircularProgressIndicator()))
              : err != null
                  ? Text(err!)
                  : SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            "Edit Goal",
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w700),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              const Expanded(
                                child: Text(
                                  "Goal Image",
                                  style: TextStyle(fontWeight: FontWeight.w600),
                                ),
                              ),
                              InkWell(
                                onTap: _pickImage,
                                borderRadius: BorderRadius.circular(40),
                                child: CircleAvatar(
                                  radius: 26,
                                  backgroundColor: Colors.grey.shade300,
                                  backgroundImage: hasPickedImage
                                      ? FileImage(File(_pickedImage!.path))
                                      : hasExistingImage
                                          ? FileImage(
                                              File(widget.goal.imagePath!))
                                          : null,
                                  child: hasPickedImage || hasExistingImage
                                      ? null
                                      : const Icon(Icons.image,
                                          color: Colors.black54),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          TextField(
                              controller: nameCtrl,
                              decoration: _fieldDecoration("Goal name")),
                          const SizedBox(height: 10),
                          TextField(
                            controller: amountCtrl,
                            keyboardType: TextInputType.number,
                            decoration: _fieldDecoration("Goal Amount"),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                              controller: noteCtrl,
                              decoration: _fieldDecoration("Note")),
                          const SizedBox(height: 12),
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
                                const Text("Currency:"),
                                const Spacer(),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFDFF2F1),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton<Currency>(
                                      value: selected,
                                      items: currencies
                                          .map((c) => DropdownMenuItem(
                                                value: c,
                                                child: Text(
                                                    "${c.symbol} ${c.code}"),
                                              ))
                                          .toList(),
                                      selectedItemBuilder: (context) {
                                        return currencies
                                            .map((c) => Text(c.symbol))
                                            .toList();
                                      },
                                      onChanged: (v) =>
                                          setState(() => selected = v),
                                      dropdownColor: Colors.white,
                                      iconEnabledColor: Colors.black87,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          color: Colors.black87),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: submitting
                                      ? null
                                      : () => Navigator.pop(context),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: Colors.black87,
                                    backgroundColor: Colors.white,
                                    side:
                                        const BorderSide(color: Colors.black12),
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(18)),
                                  ),
                                  child: const Text("Cancel"),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed:
                                      loading || submitting ? null : _submit,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.teal,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(18)),
                                  ),
                                  child: submitting
                                      ? const SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2.2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : const Text("Done"),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
        ),
      ),
    );
  }
}
