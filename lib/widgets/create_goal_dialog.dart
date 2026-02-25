import 'dart:io' show File;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/currency.dart';
import '../services/api_service.dart';
import '../theme/app_tokens.dart';

class CreateGoalDialog extends StatefulWidget {
  final VoidCallback onCreated;
  const CreateGoalDialog({super.key, required this.onCreated});

  @override
  State<CreateGoalDialog> createState() => _CreateGoalDialogState();
}

class _CreateGoalDialogState extends State<CreateGoalDialog> {
  final nameCtrl = TextEditingController();
  final amountCtrl = TextEditingController();
  final noteCtrl = TextEditingController();
  final imageCtrl = TextEditingController();
  final _picker = ImagePicker();
  XFile? _pickedImage;

  List<Currency> currencies = [];
  Currency? selected;
  bool loading = true;
  String? err;

  @override
  void initState() {
    super.initState();
    _loadCurrencies();
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    amountCtrl.dispose();
    noteCtrl.dispose();
    imageCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadCurrencies() async {
    try {
      final list = await ApiService.getCurrencies();
      setState(() {
        currencies = list;
        selected = list.isNotEmpty ? list.first : null;
        loading = false;
      });
    } catch (e) {
      setState(() {
        err = e.toString();
        loading = false;
      });
    }
  }

  Future<void> _submit() async {
    final name = nameCtrl.text.trim();
    final amount = num.tryParse(amountCtrl.text.trim()) ?? 0;

    if (name.isEmpty || amount <= 0 || selected == null) return;

    try {
      await ApiService.createGoal(
        name: name,
        currencyId: selected!.id,
        goalAmount: amount,
        note: noteCtrl.text.trim().isEmpty ? null : noteCtrl.text.trim(),
        imagePath: imageCtrl.text.trim().isEmpty ? null : imageCtrl.text.trim(),
      );
      widget.onCreated();
      if (mounted) Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Create failed: $e")),
      );
    }
  }

  Future<void> _pickImage() async {
    final file = await _picker.pickImage(source: ImageSource.gallery);
    if (file == null) return;
    setState(() {
      _pickedImage = file;
      imageCtrl.text = file.path;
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

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
      backgroundColor: Colors.white,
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
                            "Create New Goal",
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
                                  backgroundImage:
                                      _pickedImage == null || kIsWeb
                                          ? null
                                          : FileImage(File(_pickedImage!.path)),
                                  child: _pickedImage == null
                                      ? const Icon(Icons.image,
                                          color: Colors.black54)
                                      : null,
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
                                  onPressed: () => Navigator.pop(context),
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
                                  onPressed: loading ? null : _submit,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.teal,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(18)),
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
    );
  }
}
