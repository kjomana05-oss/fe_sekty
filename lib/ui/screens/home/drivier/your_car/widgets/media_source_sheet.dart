import 'package:fe_sekty/data/services/car_media_picker.dart';
import 'package:fe_sekty/utils/resources/app_colors.dart';
import 'package:fe_sekty/utils/resources/app_sizes.dart';
import 'package:fe_sekty/utils/resources/app_styles.dart';
import 'package:flutter/material.dart';

/// bottom sheet يسأل من أين نأخذ الملف (الكاميرا، المعرض، الملفات).
/// يُرجع [MediaSource] المختار، أو `null` إن أُغلق.
Future<MediaSource?> showMediaSourceSheet(
  BuildContext context, {
  required String title,
}) {
  return showModalBottomSheet<MediaSource>(
    context: context,
    backgroundColor: AppColors.whiteColor,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(AppSizes.radiusL),
      ),
    ),
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSizes.spaceL,
          AppSizes.spaceM,
          AppSizes.spaceL,
          AppSizes.spaceL,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // مقبض السحب
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.beigeTapsColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: AppSizes.spaceL),
            Text(title, style: AppStyles.cardTitle),
            const SizedBox(height: AppSizes.spaceS),
            const _SourceTile(
              icon: Icons.photo_camera_outlined,
              label: 'Take photo',
              source: MediaSource.camera,
            ),
            const _SourceTile(
              icon: Icons.photo_library_outlined,
              label: 'Choose from gallery',
              source: MediaSource.gallery,
            ),
          ],
        ),
      ),
    ),
  );
}

/// صف خيار واحد؛ يغلق الـ sheet ويُرجع [source] الخاص به.
class _SourceTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final MediaSource source;

  const _SourceTile({
    required this.icon,
    required this.label,
    required this.source,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.lightGreenColor,
          borderRadius: BorderRadius.circular(AppSizes.radiusS),
        ),
        child: Icon(icon, color: AppColors.darkGreenColor, size: 22),
      ),
      title: Text(label, style: AppStyles.label.copyWith(fontSize: 14)),
      onTap: () => Navigator.pop(context, source), // إغلاق الـ sheet مع المصدر المختار
    );
  }
}
