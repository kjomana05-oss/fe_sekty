import 'package:fe_sekty/ui/reusable_widget/dashed_border_box.dart';
import 'package:fe_sekty/utils/resources/app_colors.dart';
import 'package:fe_sekty/utils/resources/app_sizes.dart';
import 'package:fe_sekty/utils/resources/app_styles.dart';
import 'package:flutter/material.dart';

/// دورة حياة بطاقة رفع واحدة.
enum UploadStatus {
  /// لم يُختر شيء بعد.
  empty,

  /// الـ sheet الخاص بالمصدر / الـ picker مفتوح.
  picking,

  /// تم اختيار الملف محليًا، في انتظار "Save and continue".
  selected,

  /// الملف قيد الرفع.
  uploading,

  /// انتهى الرفع.
  uploaded,
}

/// بطاقة "tap to upload" بإطار متقطع تُستخدم للرخصة ولصورة السيارة.
class UploadCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final UploadStatus status;
  final String? fileName;
  final bool hasError;
  final VoidCallback onTap;

  const UploadCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.status = UploadStatus.empty,
    this.fileName,
    this.hasError = false,
  });

  bool get _hasFile => fileName != null && status != UploadStatus.empty;

  /// قابلة للضغط فقط عندما لا يكون هناك رفع جارٍ أو منتهٍ.
  bool get _isTappable =>
      status == UploadStatus.empty || status == UploadStatus.selected;

  Color get _borderColor {
    if (hasError) return AppColors.redColor; // الخطأ له الأولوية
    if (_hasFile) return AppColors.darkGreenColor;
    return AppColors.grayColor.withValues(alpha: 0.45);
  }

  String get _subtitleText => switch (status) {
    UploadStatus.selected => 'Ready to upload · tap to change',
    UploadStatus.uploading => 'Uploading…',
    UploadStatus.uploaded => 'Uploaded',
    _ => subtitle,
  };

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.whiteColor,
      borderRadius: BorderRadius.circular(AppSizes.radiusM),
      child: InkWell(
        onTap: _isTappable ? onTap : null,
        borderRadius: BorderRadius.circular(AppSizes.radiusM),
        child: DashedBorderBox(
          color: _borderColor,
          radius: AppSizes.radiusM,
          child: Padding(
            padding: const EdgeInsets.all(AppSizes.spaceL),
            child: Row(
              children: [
                _IconBox(status: status, emptyIcon: icon),
                const SizedBox(width: AppSizes.spaceM),
                // Expanded يسمح للنص الطويل بالالتفاف / الاختصار بدل تجاوز الحدود.
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _hasFile ? fileName! : title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppStyles.cardTitle.copyWith(
                          color: AppColors.darkGreenColor,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(_subtitleText, style: AppStyles.cardSubtitle),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// مربع أخضر فاتح بزوايا دائرية يعرض الحالة: الأيقونة الافتراضية، أو أيقونة
/// صورة بعد الاختيار، أو مؤشر دوّار أثناء الانشغال، أو علامة صح بعد الرفع.
class _IconBox extends StatelessWidget {
  final UploadStatus status;
  final IconData emptyIcon;

  const _IconBox({required this.status, required this.emptyIcon});

  static const double _size = 44;

  @override
  Widget build(BuildContext context) {
    final bool isBusy =
        status == UploadStatus.picking || status == UploadStatus.uploading;
    final IconData icon = switch (status) {
      UploadStatus.selected => Icons.image_outlined,
      UploadStatus.uploaded => Icons.check_rounded,
      _ => emptyIcon,
    };

    return Container(
      width: _size,
      height: _size,
      decoration: BoxDecoration(
        color: AppColors.lightGreenColor,
        borderRadius: BorderRadius.circular(AppSizes.radiusS),
      ),
      alignment: Alignment.center,
      child: isBusy
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.darkGreenColor,
              ),
            )
          : Icon(icon, color: AppColors.darkGreenColor, size: 22),
    );
  }
}
