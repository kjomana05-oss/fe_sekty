import 'dart:math';

import 'package:fe_sekty/ui/reusable_widget/app_bottom_sheet.dart';
import 'package:fe_sekty/ui/reusable_widget/custom_elevated_botton.dart';
import 'package:fe_sekty/utils/helpers/date_time_formatter.dart';
import 'package:fe_sekty/utils/resources/app_colors.dart';
import 'package:fe_sekty/utils/resources/app_sizes.dart';
import 'package:fe_sekty/utils/resources/app_styles.dart';
import 'package:flutter/material.dart';

/// شاشة N06a · تفتح sheet التقويم "Choose your days".
/// تُرجع التواريخ المختارة (تاريخ فقط بدون وقت)، أو `null` إن أُغلقت بدون Done.
Future<Set<DateTime>?> showChooseDaysSheet(
  BuildContext context, {
  required Set<DateTime> initialDays,
}) {
  return showAppBottomSheet<Set<DateTime>>(
    context,
    builder: (_) => ChooseDaysSheet(initialDays: initialDays),
  );
}

class ChooseDaysSheet extends StatefulWidget {
  final Set<DateTime> initialDays;

  const ChooseDaysSheet({super.key, required this.initialDays});

  /// عدد الأشهر القادمة التي يمكن للسائق الجدولة فيها.
  static const int monthsAhead = 3;

  @override
  State<ChooseDaysSheet> createState() => _ChooseDaysSheetState();
}

class _ChooseDaysSheetState extends State<ChooseDaysSheet> {
  late final DateTime _today = DateTimeFormatter.dateOnly(DateTime.now());
  late final DateTime _firstMonth = DateTime(_today.year, _today.month);
  late final DateTime _lastMonth = DateTime(
    _today.year,
    _today.month + ChooseDaysSheet.monthsAhead,
  );

  late final Set<DateTime> _selected = {...widget.initialDays};
  late DateTime _visibleMonth = _initialMonth();

  /// تفتح على شهر أقدم يوم مختار، وإلا فعلى الشهر الحالي.
  DateTime _initialMonth() {
    if (_selected.isEmpty) return _firstMonth;
    final DateTime first = _selected.reduce((a, b) => a.isBefore(b) ? a : b);
    final DateTime month = DateTime(first.year, first.month);
    return month.isBefore(_firstMonth) ? _firstMonth : month; // لا نفتح على شهر ماضٍ
  }

  bool get _canGoBack => _visibleMonth.isAfter(_firstMonth); // لا رجوع قبل الشهر الحالي
  bool get _canGoForward => _visibleMonth.isBefore(_lastMonth); // ولا تقدّم بعد monthsAhead

  void _changeMonth(int delta) => setState(
    () => _visibleMonth = DateTime(
      _visibleMonth.year,
      _visibleMonth.month + delta,
    ),
  );

  void _toggle(DateTime day) => setState(
    () => _selected.contains(day) ? _selected.remove(day) : _selected.add(day),
  );

  /// يضيف كل أيام الأحد–الخميس القادمة في الشهر المعروض.
  void _selectSunToThu() {
    final int daysInMonth = DateUtils.getDaysInMonth(
      _visibleMonth.year,
      _visibleMonth.month,
    );
    setState(() {
      for (int d = 1; d <= daysInMonth; d++) {
        final day = DateTime(_visibleMonth.year, _visibleMonth.month, d);
        final bool isWeekend =
            day.weekday == DateTime.friday || day.weekday == DateTime.saturday;
        if (!isWeekend && !day.isBefore(_today)) _selected.add(day); // تخطي الويكند والأيام الماضية
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final int count = _selected.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetHeader(
          title: 'Choose your days',
          subtitle:
              '${DateTimeFormatter.monthYear(_visibleMonth)} · pick one or more',
        ),
        const SizedBox(height: AppSizes.spaceM),

        // إجراءات سريعة + التنقل بين الأشهر
        Row(
          children: [
            _QuickChip(label: 'Every Sun–Thu', onTap: _selectSunToThu),
            const SizedBox(width: AppSizes.spaceS),
            _QuickChip(
              label: 'Clear',
              onTap: count == 0 ? null : () => setState(_selected.clear),
            ),
            const Spacer(),
            _MonthArrow(
              icon: Icons.chevron_left,
              tooltip: 'Previous month',
              onTap: _canGoBack ? () => _changeMonth(-1) : null,
            ),
            _MonthArrow(
              icon: Icons.chevron_right,
              tooltip: 'Next month',
              onTap: _canGoForward ? () => _changeMonth(1) : null,
            ),
          ],
        ),
        const SizedBox(height: AppSizes.spaceL),

        _CalendarGrid(
          month: _visibleMonth,
          today: _today,
          selected: _selected,
          onToggle: _toggle,
        ),
        const SizedBox(height: AppSizes.spaceL),

        CustomElevatedButton(
          text: count == 0
              ? 'Done'
              : 'Done · $count ${count == 1 ? 'day' : 'days'}',
          onPressed: () => Navigator.pop(context, _selected), // إرجاع الأيام المختارة للشاشة
        ),
      ],
    );
  }
}

/// زر صغير بيج على شكل pill يُستخدم لـ "Every Sun–Thu" / "Clear".
class _QuickChip extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;

  const _QuickChip({required this.label, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.beigeTapsColor.withValues(alpha: 0.55),
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: Text(
            label,
            style: AppStyles.label.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: onTap == null
                  ? AppColors.grayColor.withValues(alpha: 0.5)
                  : AppColors.blackColor,
            ),
          ),
        ),
      ),
    );
  }
}

class _MonthArrow extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  const _MonthArrow({required this.icon, required this.tooltip, this.onTap});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onTap,
      tooltip: tooltip,
      visualDensity: VisualDensity.compact,
      color: AppColors.darkGreenColor,
      disabledColor: AppColors.grayColor.withValues(alpha: 0.3),
      icon: Icon(icon),
    );
  }
}

/// شبكة الشهر، والأسبوع فيها يبدأ يوم السبت (Sa … Fr).
class _CalendarGrid extends StatelessWidget {
  final DateTime month;
  final DateTime today;
  final Set<DateTime> selected;
  final ValueChanged<DateTime> onToggle;

  const _CalendarGrid({
    required this.month,
    required this.today,
    required this.selected,
    required this.onToggle,
  });

  static const List<String> _weekdayLabels = [
    'Sa', 'Su', 'Mo', 'Tu', 'We', 'Th', 'Fr', //
  ];

  /// رقم عمود التاريخ في أسبوع يبدأ بالسبت (Sat = 0 … Fri = 6).
  static int _column(DateTime date) => (date.weekday + 1) % 7;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // الخلايا تتناسب مع عرض الـ sheet لكن لا تكبر بشكل مبالغ.
        final double cellWidth = constraints.maxWidth / 7;
        final double boxSize = min(cellWidth - 6, 42);

        final int leading = _column(DateTime(month.year, month.month)); // خلايا فارغة قبل اليوم الأول
        final int daysInMonth = DateUtils.getDaysInMonth(
          month.year,
          month.month,
        );
        final int rows = ((leading + daysInMonth) / 7).ceil(); // عدد الأسابيع (الصفوف)

        return Column(
          children: [
            Row(
              children: [
                for (final label in _weekdayLabels)
                  SizedBox(
                    width: cellWidth,
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: AppStyles.caption,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSizes.spaceS),
            for (int row = 0; row < rows; row++)
              Row(
                children: [
                  for (int col = 0; col < 7; col++)
                    SizedBox(
                      width: cellWidth,
                      height: boxSize + 6,
                      child: _cellFor(
                        row * 7 + col - leading + 1,
                        daysInMonth,
                        boxSize,
                      ),
                    ),
                ],
              ),
          ],
        );
      },
    );
  }

  Widget _cellFor(int dayNumber, int daysInMonth, double boxSize) {
    if (dayNumber < 1 || dayNumber > daysInMonth) return const SizedBox(); // خلية خارج الشهر
    final date = DateTime(month.year, month.month, dayNumber);
    return Center(
      child: _DayCell(
        date: date,
        size: boxSize,
        isToday: date == today,
        isPast: date.isBefore(today),
        isSelected: selected.contains(date),
        onTap: () => onToggle(date),
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  final DateTime date;
  final double size;
  final bool isToday;
  final bool isPast;
  final bool isSelected;
  final VoidCallback onTap;

  const _DayCell({
    required this.date,
    required this.size,
    required this.isToday,
    required this.isPast,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color textColor = isSelected
        ? AppColors.whiteColor
        : isPast
        ? AppColors.grayColor.withValues(alpha: 0.35)
        : AppColors.blackColor;

    // المختار = خلفية خضراء؛ اليوم = إطار أخضر؛ الباقي بدون تنسيق.
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppSizes.radiusS),
      side: isToday && !isSelected
          ? const BorderSide(color: AppColors.darkGreenColor, width: 1.4)
          : BorderSide.none,
    );

    return Semantics(
      label: DateTimeFormatter.dayLabel(date),
      selected: isSelected,
      enabled: !isPast,
      button: true,
      excludeSemantics: true,
      child: Material(
        color: isSelected ? AppColors.darkGreenColor : Colors.transparent,
        shape: shape,
        child: InkWell(
          customBorder: shape,
          onTap: isPast ? null : onTap, // الأيام الماضية غير قابلة للاختيار
          child: SizedBox(
            width: size,
            height: size,
            child: Center(
              child: Text(
                '${date.day}',
                style: TextStyle(
                  color: textColor,
                  fontSize: 14,
                  fontWeight: isSelected || isToday
                      ? FontWeight.w700
                      : FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
