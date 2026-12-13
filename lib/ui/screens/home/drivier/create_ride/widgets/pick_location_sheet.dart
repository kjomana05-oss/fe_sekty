import 'package:fe_sekty/data/models/location_model.dart';
import 'package:fe_sekty/ui/reusable_widget/app_bottom_sheet.dart';
import 'package:fe_sekty/utils/resources/app_colors.dart';
import 'package:fe_sekty/utils/resources/app_sizes.dart';
import 'package:fe_sekty/utils/resources/app_styles.dart';
import 'package:flutter/material.dart';

/// يفتح sheet تجريبية لاختيار مكان بالدبوس (اسم + إحداثيات).
/// تُرجع `null` لو اتقفلت من غير اختيار.
// TODO(backend): لما الخريطة تجهز، الـ sheet دي تتبدل بخريطة حقيقية يحرّك فيها
// السائق الدبوس، والاسم ييجي من reverse geocoding.
// المطلوب من البديل: يرجّع نفس LocationModel (address + latitude + longitude)
// عشان الشاشة والـ payload ميتغيروش.
Future<LocationModel?> showPickLocationSheet(
  BuildContext context, {
  required String title,
  required String subtitle,
  required List<LocationModel> places,
  LocationModel? selected,
}) {
  return showAppBottomSheet<LocationModel>(
    context,
    builder: (_) => PickLocationSheet(
      title: title,
      subtitle: subtitle,
      places: places,
      selected: selected,
    ),
  );
}

class PickLocationSheet extends StatelessWidget {
  final String title;
  final String subtitle;
  final List<LocationModel> places;

  // المكان المختار حاليًا (لو فيه) عشان يظهر متعلّم
  final LocationModel? selected;

  const PickLocationSheet({
    super.key,
    required this.title,
    required this.subtitle,
    required this.places,
    this.selected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetHeader(title: title, subtitle: subtitle),
        const SizedBox(height: AppSizes.spaceM),
        // صف لكل مكان؛ الضغط عليه يقفل الـ sheet ويرجّع المكان
        for (final place in places)
          _PlaceTile(
            place: place,
            isSelected: selected?.address == place.address,
            onTap: () => Navigator.pop(context, place),
          ),
      ],
    );
  }
}

class _PlaceTile extends StatelessWidget {
  final LocationModel place;
  final bool isSelected;
  final VoidCallback onTap;

  const _PlaceTile({
    required this.place,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: isSelected,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.radiusS),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: AppSizes.spaceS + 2,
            horizontal: AppSizes.spaceS,
          ),
          child: Row(
            children: [
              Icon(
                isSelected ? Icons.location_on : Icons.location_on_outlined,
                color: AppColors.darkGreenColor,
              ),
              const SizedBox(width: AppSizes.spaceM),
              // الاسم والإحداثيات، والنص الطويل يتقطع بدل الـ overflow
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      place.address,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppStyles.label.copyWith(
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w600,
                      ),
                    ),
                    if (place.hasCoordinates)
                      Text(
                        // عرض الإحداثيات بـ 4 أرقام عشرية
                        '${place.latitude!.toStringAsFixed(4)}, '
                        '${place.longitude!.toStringAsFixed(4)}',
                        style: AppStyles.cardSubtitle,
                      ),
                  ],
                ),
              ),
              if (isSelected)
                const Icon(
                  Icons.check,
                  color: AppColors.darkGreenColor,
                  size: 20,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
