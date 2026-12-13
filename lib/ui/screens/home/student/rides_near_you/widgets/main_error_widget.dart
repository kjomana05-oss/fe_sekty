import 'package:fe_sekty/utils/resources/app_colors.dart';
import 'package:flutter/material.dart';

class MainErrorWidget extends StatelessWidget {
  final String errorMassage;
  final VoidCallback onPressed;
  const MainErrorWidget({
    super.key,
    required this.errorMassage,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final double height = MediaQuery.of(context).size.height;
    return Container(
      alignment: .center,
      width: .infinity,
      height: .infinity,
      color: AppColors.beigeTapsColor,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: .center,
          mainAxisAlignment: .center,
          spacing: height * 0.04,
          children: [Text(errorMassage, style: TextStyle(
            color: AppColors.blackColor,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          )),
          ElevatedButton(
              onPressed: onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.beigeTapsColor,
                elevation: 1,
                padding: EdgeInsets.symmetric(
                  horizontal: 24,vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                )
              ),
              child: Text("Try Again ",style: TextStyle(
            color: AppColors.redColor,fontSize: 16,
            fontWeight: FontWeight.w400,
          ),))
          ],
        ),
      ),
    );
  }
}
