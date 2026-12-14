import 'package:flutter/material.dart';
import '../../../base/localization/i18n_service.dart';
import 'package:intl/intl.dart';

import '../../../base/localization/dynamic_language_shim.dart';
import '../../../base/utils/basic_import.dart';

/// Branded bottom-sheet date picker: three wheels (day · month · year),
/// localized month names, and a live summary of the chosen date.
///
/// Returns the picked date, or null if dismissed.
Future<DateTime?> showAppDateWheelSheet({
  required BuildContext context,
  required String title,
  required DateTime firstDate,
  required DateTime lastDate,
  DateTime? initialDate,
  IconData icon = Icons.calendar_month_rounded,
}) {
  return showModalBottomSheet<DateTime>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _AppDateWheelSheet(
      title: title,
      firstDate: DateUtils.dateOnly(firstDate),
      lastDate: DateUtils.dateOnly(lastDate),
      initialDate: initialDate,
      icon: icon,
    ),
  );
}

class _AppDateWheelSheet extends StatefulWidget {
  const _AppDateWheelSheet({
    required this.title,
    required this.firstDate,
    required this.lastDate,
    required this.initialDate,
    required this.icon,
  });

  final String title;
  final DateTime firstDate;
  final DateTime lastDate;
  final DateTime? initialDate;
  final IconData icon;

  @override
  State<_AppDateWheelSheet> createState() => _AppDateWheelSheetState();
}

class _AppDateWheelSheetState extends State<_AppDateWheelSheet> {
  static const double _itemExtent = 44;

  late int _year;
  late int _month;
  late int _day;

  late final FixedExtentScrollController _dayCtrl;
  late final FixedExtentScrollController _monthCtrl;
  late final FixedExtentScrollController _yearCtrl;

  String get _locale => I18n.currentLocale.languageCode;

  List<int> get _years => [
    for (var y = widget.firstDate.year; y <= widget.lastDate.year; y++) y,
  ];

  int _daysIn(int year, int month) => DateUtils.getDaysInMonth(year, month);

  DateTime get _value => DateTime(_year, _month, _day);

  @override
  void initState() {
    super.initState();
    var start = DateUtils.dateOnly(widget.initialDate ?? widget.lastDate);
    if (start.isBefore(widget.firstDate)) start = widget.firstDate;
    if (start.isAfter(widget.lastDate)) start = widget.lastDate;
    _year = start.year;
    _month = start.month;
    _day = start.day;
    _dayCtrl = FixedExtentScrollController(initialItem: _day - 1);
    _monthCtrl = FixedExtentScrollController(initialItem: _month - 1);
    _yearCtrl = FixedExtentScrollController(initialItem: _years.indexOf(_year));
  }

  @override
  void dispose() {
    _dayCtrl.dispose();
    _monthCtrl.dispose();
    _yearCtrl.dispose();
    super.dispose();
  }

  /// Keep the day valid for the month and the date within range.
  void _normalize() {
    final maxDay = _daysIn(_year, _month);
    if (_day > maxDay) _day = maxDay;
    var v = _value;
    if (v.isBefore(widget.firstDate)) v = widget.firstDate;
    if (v.isAfter(widget.lastDate)) v = widget.lastDate;
    final changed = v != _value;
    _year = v.year;
    _month = v.month;
    _day = v.day;
    if (changed) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _jump(_dayCtrl, _day - 1);
        _jump(_monthCtrl, _month - 1);
        _jump(_yearCtrl, _years.indexOf(_year));
      });
    }
  }

  void _jump(FixedExtentScrollController c, int i) {
    if (c.hasClients && c.selectedItem != i) {
      c.animateToItem(
        i,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final primary = CustomColor.primary;
    final monthFmt = DateFormat.MMMM(_locale);
    final summaryFmt = DateFormat.yMMMMEEEEd(_locale);
    final daysInMonth = _daysIn(_year, _month);

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        10,
        20,
        16 + MediaQuery.of(context).padding.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0xFFE2E8F0),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 18),

          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(widget.icon, color: primary, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 2),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 180),
                      child: Text(
                        summaryFmt.format(_value),
                        key: ValueKey(_value),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Wheels
          SizedBox(
            height: _itemExtent * 5,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Selection band
                Container(
                  height: _itemExtent,
                  decoration: BoxDecoration(
                    color: primary.withValues(alpha: 0.07),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: primary.withValues(alpha: 0.18)),
                  ),
                ),
                Directionality(
                  // Day · Month · Year reads naturally in both languages.
                  textDirection: Directionality.of(context),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: _wheel(
                          controller: _dayCtrl,
                          count: daysInMonth,
                          label: (i) => '${i + 1}',
                          selected: _day - 1,
                          onChanged: (i) => setState(() {
                            _day = i + 1;
                            _normalize();
                          }),
                        ),
                      ),
                      Expanded(
                        flex: 4,
                        child: _wheel(
                          controller: _monthCtrl,
                          count: 12,
                          label: (i) => monthFmt.format(DateTime(2000, i + 1)),
                          selected: _month - 1,
                          onChanged: (i) => setState(() {
                            _month = i + 1;
                            _normalize();
                          }),
                        ),
                      ),
                      Expanded(
                        flex: 3,
                        child: _wheel(
                          controller: _yearCtrl,
                          count: _years.length,
                          label: (i) => '${_years[i]}',
                          selected: _years.indexOf(_year),
                          onChanged: (i) => setState(() {
                            _year = _years[i];
                            _normalize();
                          }),
                        ),
                      ),
                    ],
                  ),
                ),
                // Soft fade top/bottom
                IgnorePointer(
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.white,
                          Color(0x00FFFFFF),
                          Color(0x00FFFFFF),
                          Colors.white,
                        ],
                        stops: [0, 0.28, 0.72, 1],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Actions
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 50,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF475569),
                      side: const BorderSide(color: Color(0xFFE2E8F0)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      DynamicLanguage.key(Strings.cancel),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primary,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () => Navigator.pop(context, _value),
                    child: Text(
                      DynamicLanguage.key(Strings.confirm),
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _wheel({
    required FixedExtentScrollController controller,
    required int count,
    required String Function(int) label,
    required int selected,
    required ValueChanged<int> onChanged,
  }) {
    return ListWheelScrollView.useDelegate(
      controller: controller,
      itemExtent: _itemExtent,
      physics: const FixedExtentScrollPhysics(),
      perspective: 0.004,
      diameterRatio: 1.6,
      onSelectedItemChanged: onChanged,
      childDelegate: ListWheelChildBuilderDelegate(
        childCount: count,
        builder: (context, i) {
          final isSel = i == selected;
          return Center(
            child: AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 150),
              style: TextStyle(
                fontFamily: DefaultTextStyle.of(context).style.fontFamily,
                fontSize: isSel ? 17 : 15,
                fontWeight: isSel ? FontWeight.w700 : FontWeight.w500,
                color: isSel
                    ? const Color(0xFF0F172A)
                    : const Color(0xFF94A3B8),
              ),
              child: Text(label(i)),
            ),
          );
        },
      ),
    );
  }
}
