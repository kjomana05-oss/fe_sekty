import 'package:fe_sekty/utils/resources/app_colors.dart';
import 'package:flutter/material.dart';

class MainLoadingWidget extends StatelessWidget {
  const MainLoadingWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: CircularProgressIndicator(
        // بنعمل شكل ال Loading
        backgroundColor: AppColors.beigeTapsColor,
        color: AppColors.grayColor,
      ),
    );
  }
}

