import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../theme/app_tokens.dart';

class TargetDateDialog extends StatefulWidget {
  final String? initialDate; // yyyy-MM-dd
  final ValueChanged<String?> onSaved;

  const TargetDateDialog(
      {super.key, required this.initialDate, required this.onSaved});

  @override
  State<TargetDateDialog> createState() => _TargetDateDialogState();
}

class _TargetDateDialogState extends State<TargetDateDialog> {
  late int _year;
  late int _month;
  late int _day;
  late List<int> _years;

  FixedExtentScrollController? _monthCtrl;
  FixedExtentScrollController? _dayCtrl;
  FixedExtentScrollController? _yearCtrl;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    DateTime initial = now;
    if (widget.initialDate != null && widget.initialDate!.trim().isNotEmpty) {
      final parsed = DateTime.tryParse(widget.initialDate!);
      if (parsed != null) initial = parsed;
    }

    _year = initial.year;
    _month = initial.month;
    _day = initial.day;

    _years = List.generate(10, (i) => now.year - 1 + i);
    if (!_years.contains(_year)) {
      _years.insert(0, _year);
    }

    _monthCtrl = FixedExtentScrollController(initialItem: _month - 1);
    _dayCtrl = FixedExtentScrollController(initialItem: _day - 1);
    _yearCtrl = FixedExtentScrollController(initialItem: _years.indexOf(_year));
  }

  @override
  void dispose() {
    _monthCtrl?.dispose();
    _dayCtrl?.dispose();
    _yearCtrl?.dispose();
    super.dispose();
  }

  int _daysInMonth(int year, int month) {
    return DateTime(year, month + 1, 0).day;
  }

  void _clampDay() {
    final maxDay = _daysInMonth(_year, _month);
    if (_day > maxDay) {
      _day = maxDay;
      _resetDayController();
    }
  }

  void _resetDayController() {
    _dayCtrl?.dispose();
    _dayCtrl = FixedExtentScrollController(initialItem: _day - 1);
  }

  @override
  Widget build(BuildContext context) {
    final months = List.generate(
        12, (i) => DateFormat('MMM').format(DateTime(2000, i + 1, 1)));
    final days = List.generate(
        _daysInMonth(_year, _month), (i) => (i + 1).toString().padLeft(2, '0'));

    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.base, 18, AppSpacing.base, AppSpacing.base),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Create Target Date',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 120,
              child: Row(
                children: [
                  Expanded(
                    child: CupertinoPicker(
                      scrollController: _monthCtrl,
                      itemExtent: 32,
                      useMagnifier: true,
                      magnification: 1.05,
                      onSelectedItemChanged: (i) {
                        setState(() {
                          _month = i + 1;
                          _clampDay();
                        });
                      },
                      children:
                          months.map((m) => Center(child: Text(m))).toList(),
                    ),
                  ),
                  Expanded(
                    child: CupertinoPicker(
                      scrollController: _dayCtrl,
                      itemExtent: 32,
                      useMagnifier: true,
                      magnification: 1.05,
                      onSelectedItemChanged: (i) {
                        setState(() {
                          _day = i + 1;
                        });
                      },
                      children:
                          days.map((d) => Center(child: Text(d))).toList(),
                    ),
                  ),
                  Expanded(
                    child: CupertinoPicker(
                      scrollController: _yearCtrl,
                      itemExtent: 32,
                      useMagnifier: true,
                      magnification: 1.05,
                      onSelectedItemChanged: (i) {
                        setState(() {
                          _year = _years[i];
                          _clampDay();
                        });
                      },
                      children: _years
                          .map((y) => Center(child: Text(y.toString())))
                          .toList(),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  widget.onSaved(null);
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD9ECF4),
                  foregroundColor: Colors.black87,
                  elevation: 0,
                  shape: const StadiumBorder(),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: const Text('Delete Target Date',
                    style: TextStyle(fontWeight: FontWeight.w600)),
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
                      side: const BorderSide(color: Colors.black26),
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      final date = DateTime(_year, _month, _day);
                      widget.onSaved(DateFormat('yyyy-MM-dd').format(date));
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.teal,
                      foregroundColor: Colors.white,
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text('Done'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
