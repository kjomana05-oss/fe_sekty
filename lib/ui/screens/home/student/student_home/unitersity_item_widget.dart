import 'package:fe_sekty/api/model/university.dart';
import 'package:fe_sekty/utils/resources/app_colors.dart';
import 'package:fe_sekty/utils/resources/app_sizes.dart';
import 'package:fe_sekty/utils/resources/app_styles.dart';
import 'package:flutter/material.dart';

class UniversityItemWidget extends StatelessWidget {
  final University university;
  final VoidCallback? onTap;

  const UniversityItemWidget({
    super.key,
    required this.university,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.sizeOf(context).width;
    final double iconBoxSize =
    AppSizes.scaled(screenWidth, 34, min: 30, max: 38);
    final double titleSize =
    AppSizes.scaled(screenWidth, 14, min: 13, max: 15.5);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppSizes.scaled(screenWidth, 14, min: 12, max: 18),
            vertical: AppSizes.scaled(screenWidth, 13, min: 11, max: 15),
          ),
          child: Row(
            children: [
              Container(
                width: iconBoxSize,
                height: iconBoxSize,
                decoration: BoxDecoration(
                  color: AppColors.beigeBackGroundColor,
                  borderRadius: BorderRadius.circular(AppSizes.radiusS),
                ),
                child: Icon(
                  Icons.school_outlined,
                  size: AppSizes.scaled(screenWidth, 18, min: 16, max: 20),
                  color: AppColors.darkGreenColor,
                ),
              ),
              const SizedBox(width: AppSizes.spaceM),
              Expanded(
                child: Text(
                  university.name ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppStyles.cardTitle.copyWith(fontSize: titleSize),
                ),
              ),
              const SizedBox(width: AppSizes.spaceS),
              const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: AppColors.grayColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}