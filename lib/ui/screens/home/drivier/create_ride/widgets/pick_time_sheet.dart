import 'package:fe_sekty/ui/reusable_widget/app_bottom_sheet.dart';
import 'package:fe_sekty/ui/reusable_widget/custom_elevated_botton.dart';
import 'package:fe_sekty/utils/helpers/date_time_formatter.dart';
import 'package:fe_sekty/utils/resources/app_colors.dart';
import 'package:fe_sekty/utils/resources/app_sizes.dart';
import 'package:fe_sekty/utils/resources/app_styles.dart';
import 'package:flutter/material.dart';

/// ما أكّده السائق في sheet "Pick a time".
class PickTimeResult {
  /// عدد الدقائق بعد منتصف الليل.
  final int minutes;
  final bool applyToAllDays;

  const PickTimeResult({required this.minutes, required this.applyToAllDays});
}

/// شاشة N06b · تفتح sheet "Pick a time" لليوم [day].
/// تُرجع `null` إن أُغلقت بدون الضغط على Done.
Future<PickTimeResult?> showPickTimeSheet(
  BuildContext context, {
  required DateTime day,
  required int initialMinutes,
  required bool canApplyToAll,
}) {
  return showAppBottomSheet<PickTimeResult>(
    context,
    builder: (_) => PickTimeSheet(
      day: day,
      initialMinutes: initialMinutes,
      canApplyToAll: canApplyToAll,
    ),
  );
}

class PickTimeSheet extends StatefulWidget {
  final DateTime day;
  final int initialMinutes;

  /// يُظهر "Use this time for all my days" (مفيد فقط مع يومين أو أكثر).
  final bool canApplyToAll;

  const PickTimeSheet({
    super.key,
    required this.day,
    required this.initialMinutes,
    required this.canApplyToAll,
  });

  /// مواعيد الالتقاء كل 30 دقيقة من 6:30 AM حتى 10:00 PM (تغطي المحاضرات
  /// والمعامل المتأخرة)، ومخزنة كدقائق بعد منتصف الليل.
  static final List<int> timeSlots = [
    for (int minutes = 6 * 60 + 30; minutes <= 22 * 60; minutes += 30) minutes,
  ];

  @override
  State<PickTimeSheet> createState() => _PickTimeSheetState();
}

class _PickTimeSheetState extends State<PickTimeSheet> {
  late int _minutes = widget.initialMinutes;
  bool _applyToAll = false;

  static const double _gap = AppSizes.spaceS + 2;
  static const double _chipHeight = 42;
  static const double _rowExtent = _chipHeight + _gap; // ارتفاع الصف الواحد مع المسافة

  /// منطقة عرض الشبكة تُظهر 5½ صفوف؛ الصف المقطوع يلمّح بأنها قابلة للتمرير.
  static const double _gridHeight = _rowExtent * 5.5;

  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // الفتح والوقت الحالي ظاهر في العرض (مثلًا موعد التقاء مسائي).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final int index = PickTimeSheet.timeSlots.indexOf(_minutes);
      if (index < 0 || !_scrollController.hasClients) return;
      final double target = (index ~/ 3 - 2) * _rowExtent; // تقريبًا في الصف الثالث
      _scrollController.jumpTo(
        target.clamp(0.0, _scrollController.position.maxScrollExtent),
      );
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetHeader(
          title: 'Pick a time',
          subtitle: 'for ${DateTimeFormatter.dayLabel(widget.day)}',
        ),
        const SizedBox(height: AppSizes.spaceL),

        // شبكة قابلة للتمرير من 3 أعمدة لشرائح الوقت (منطقة عرض بارتفاع ثابت)؛
        // وعرض الشريحة يتبع عرض الـ sheet.
        SizedBox(
          height: _gridHeight,
          child: Scrollbar(
            controller: _scrollController,
            thumbVisibility: true,
            child: GridView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.only(right: AppSizes.spaceS),
              itemCount: PickTimeSheet.timeSlots.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: _gap,
                crossAxisSpacing: _gap,
                mainAxisExtent: _chipHeight,
              ),
              itemBuilder: (context, index) {
                final int slot = PickTimeSheet.timeSlots[index];
                return _TimeChip(
                  label: DateTimeFormatter.time(slot),
                  isSelected: slot == _minutes,
                  onTap: () => setState(() => _minutes = slot),
                );
              },
            ),
          ),
        ),

        if (widget.canApplyToAll) ...[
          const SizedBox(height: AppSizes.spaceM),
          InkWell(
            onTap: () => setState(() => _applyToAll = !_applyToAll),
            borderRadius: BorderRadius.circular(AppSizes.radiusS),
            child: Row(
              children: [
                Checkbox(
                  value: _applyToAll,
                  onChanged: (value) =>
                      setState(() => _applyToAll = value ?? false),
                  activeColor: AppColors.darkGreenColor,
                  side: const BorderSide(
                    color: AppColors.grayColor,
                    width: 1.4,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                  visualDensity: VisualDensity.compact,
                ),
                Expanded(
                  child: Text(
                    'Use this time for all my days',
                    style: AppStyles.label.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: AppSizes.spaceL),

        CustomElevatedButton(
          text: 'Done',
          onPressed: () => Navigator.pop( // إغلاق الـ sheet وإرجاع الاختيار
            context,
            PickTimeResult(minutes: _minutes, applyToAllDays: _applyToAll),
          ),
        ),
      ],
    );
  }
}

class _TimeChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _TimeChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppSizes.radiusS),
      side: isSelected
          ? BorderSide.none
          : const BorderSide(color: AppColors.beigeTapsColor),
    );

    return Semantics(
      selected: isSelected,
      button: true,
      child: Material(
        color: isSelected
            ? AppColors.darkGreenColor
            : AppColors.beigeBackGroundColor,
        shape: shape,
        child: InkWell(
          customBorder: shape,
          onTap: onTap,
          child: SizedBox(
            height: 42,
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown, // لا يحدث overflow أبدًا على الهواتف الضيقة
                child: Text(
                  label,
                  style: TextStyle(
                    color: isSelected
                        ? AppColors.whiteColor
                        : AppColors.blackColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
