import 'package:fe_sekty/utils/resources/app_colors.dart';
import 'package:fe_sekty/utils/resources/app_sizes.dart';
import 'package:flutter/material.dart';

/// أداة اختيار سريعة لعدد المقاعد المعروضة (1 … [maxSeats])؛ القيمة دائمًا
/// صحيحة، على عكس حقل رقمي نصي حر.
class SeatsSelector extends StatelessWidget {
  final int value;
  final int maxSeats;
  final ValueChanged<int> onChanged;

  const SeatsSelector({
    super.key,
    required this.value,
    required this.onChanged,
    this.maxSeats = 4,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (int seats = 1; seats <= maxSeats; seats++) ...[
          if (seats > 1) const SizedBox(width: AppSizes.spaceS), // مسافة بين الخيارات
          Expanded(
            child: _SeatOption(
              seats: seats,
              isSelected: seats == value,
              onTap: () => onChanged(seats),
            ),
          ),
        ],
      ],
    );
  }
}

class _SeatOption extends StatelessWidget {
  final int seats;
  final bool isSelected;
  final VoidCallback onTap;

  const _SeatOption({
    required this.seats,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppSizes.radiusM),
      side: isSelected
          ? BorderSide.none
          : const BorderSide(color: AppColors.beigeTapsColor),
    );
    return Semantics(
      label: '$seats ${seats == 1 ? 'seat' : 'seats'}',
      selected: isSelected,
      button: true,
      excludeSemantics: true,
      child: Material(
        color: isSelected ? AppColors.darkGreenColor : AppColors.whiteColor,
        shape: shape,
        child: InkWell(
          customBorder: shape,
          onTap: onTap,
          child: SizedBox(
            height: 52,
            child: Center(
              child: Text(
                '$seats',
                style: TextStyle(
                  color: isSelected
                      ? AppColors.whiteColor
                      : AppColors.blackColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
