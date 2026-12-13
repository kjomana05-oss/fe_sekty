import 'package:fe_sekty/data/models/location_model.dart';
import 'package:fe_sekty/ui/screens/home/home_screen/widgets/location_bar.dart';
import 'package:fe_sekty/utils/resources/app_assets.dart';
import 'package:fe_sekty/utils/resources/app_colors.dart';
import 'package:fe_sekty/utils/resources/app_sizes.dart';
import 'package:flutter/material.dart';

/// معاينة خريطة ثابتة يعلوها شريط موقع المستخدم.
///
/// هذا UI mockup: الخريطة صورة مرسوم عليها الـ pin. استبدل [_MapBackground]
/// بـ widget خريطة حقيقية عند إضافة maps SDK؛ وباقي البطاقة يبقى كما هو.
class MapPreviewCard extends StatelessWidget {
  final LocationModel? location;
  final bool isUpdating;
  final VoidCallback onUpdate;

  const MapPreviewCard({
    super.key,
    required this.location,
    required this.isUpdating,
    required this.onUpdate,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // الجزء الظاهر من الخريطة فوق شريط الموقع، متناسب مع العرض.
        final double mapHeight =
            (constraints.maxWidth * 0.32).clamp(84.0, 150.0);

        return ClipRRect(
          borderRadius: BorderRadius.circular(AppSizes.radiusL),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.beigeTapsColor,
              border: Border.all(color: AppColors.beigeTapsColor),
              borderRadius: BorderRadius.circular(AppSizes.radiusL),
            ),
            child: Stack(
              children: [
                const Positioned.fill(child: _MapBackground()),
                Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    children: [
                      SizedBox(height: mapHeight), // يدفع شريط الموقع أسفل الخريطة
                      LocationBar(
                        location: location,
                        isUpdating: isUpdating,
                        onUpdate: onUpdate,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// خلفية الخريطة (صورة مؤقتة إلى أن تُضاف خريطة حقيقية).
class _MapBackground extends StatelessWidget {
  const _MapBackground();

  @override
  Widget build(BuildContext context) {
    // الـ pin قريب من أعلى الصورة، لذلك نثبّت القص من الأعلى.
    return Image.asset(
      AppAssets.location_home,
      fit: BoxFit.cover,
      alignment: Alignment.topCenter,
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: true,
    );
  }
}
