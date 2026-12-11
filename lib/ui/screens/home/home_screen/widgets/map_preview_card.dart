import 'package:fe_sekty/data/models/location_model.dart';
import 'package:fe_sekty/ui/screens/home/home_screen/widgets/location_bar.dart';
import 'package:fe_sekty/utils/resources/app_assets.dart';
import 'package:fe_sekty/utils/resources/app_colors.dart';
import 'package:fe_sekty/utils/resources/app_sizes.dart';
import 'package:flutter/material.dart';

/// Static map preview with the user's location bar on top.
///
/// This is a UI mockup: the map is an image with the pin drawn in. Replace
/// [_MapBackground] with a real map widget once a maps SDK is added; the rest
/// of the card stays the same.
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
        // Visible map strip above the location bar, proportional to width.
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
                      SizedBox(height: mapHeight),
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

class _MapBackground extends StatelessWidget {
  const _MapBackground();

  @override
  Widget build(BuildContext context) {
    // The pin sits near the top of the image, so anchor the crop to the top.
    return Image.asset(
      AppAssets.location_home,
      fit: BoxFit.cover,
      alignment: Alignment.topCenter,
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: true,
    );
  }
}
