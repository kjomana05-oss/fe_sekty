import 'package:fe_sekty/api/model/university.dart';
import 'package:fe_sekty/ui/screens/home/student/student_home/unitersity_item_widget.dart';
import 'package:fe_sekty/utils/resources/app_colors.dart';
import 'package:fe_sekty/utils/resources/app_sizes.dart';
import 'package:fe_sekty/utils/resources/app_styles.dart';
import 'package:flutter/material.dart';

import '../rides_near_you/rides_near_you.dart';

class WhereToScreen extends StatefulWidget {
  final String? origin;

  const WhereToScreen({
    super.key,
    this.origin,
  });

  @override
  State<WhereToScreen> createState() => _WhereToScreenState();
}

class _WhereToScreenState extends State<WhereToScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  final List<University> _mockUniversities = [
    University(id: '1', name: 'Cairo University'),
    University(id: '2', name: 'Ain Shams University'),
    University(id: '3', name: 'Al-Azhar University'),
    University(id: '4', name: 'Helwan University'),
    University(id: '5', name: 'American University in Cairo'),
    University(id: '6', name: 'German University in Cairo'),
    University(id: '7', name: 'British University in Egypt'),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.sizeOf(context).width;
    final double horizontalPadding =
    screenWidth < 360 ? AppSizes.spaceM : AppSizes.spaceL;
    final double backButtonSize = screenWidth < 360 ? 36 : 40;
    final double titleFontSize = screenWidth < 360 ? 20 : 22;

    final List<University> filteredList = _searchQuery.isEmpty
        ? _mockUniversities
        : _mockUniversities.where((uni) {
      final name = (uni.name ?? '').toLowerCase();
      return name.contains(_searchQuery);
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.beigeBackGroundColor,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: AppSizes.spaceM),

              // 1. الـ Header: زر الرجوع + عنوان Where to?
              Row(
                children: [
                  Material(
                    color: AppColors.whiteColor,
                    borderRadius: BorderRadius.circular(AppSizes.radiusM),
                    child: InkWell(
                      onTap: () => Navigator.pop(context),
                      borderRadius: BorderRadius.circular(AppSizes.radiusM),
                      child: Container(
                        width: backButtonSize,
                        height: backButtonSize,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(AppSizes.radiusM),
                          border: Border.all(color: AppColors.beigeTapsColor),
                        ),
                        child: const Icon(
                          Icons.arrow_back_rounded,
                          size: 20,
                          color: AppColors.blackColor,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSizes.spaceM),
                  Expanded(
                    child: Text(
                      'Where to?',
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                      style: AppStyles.headline.copyWith(
                        fontStyle: FontStyle.normal,
                        fontSize: titleFontSize,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: AppSizes.spaceM),

              // 2. مربع البحث: Type university name
              TextField(
                controller: _searchController,
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value.trim().toLowerCase();
                  });
                },
                style: AppStyles.label.copyWith(
                  fontWeight: FontWeight.w500,
                  fontSize: screenWidth < 360 ? 13 : 14,
                ),
                decoration: InputDecoration(
                  hintText: 'Type university name',
                  hintStyle: AppStyles.body.copyWith(
                    fontSize: screenWidth < 360 ? 12.5 : 13.5,
                  ),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: AppColors.grayColor,
                    size: 20,
                  ),
                  filled: true,
                  fillColor: AppColors.whiteColor,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppSizes.spaceM,
                    vertical: 12,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppSizes.radiusM),
                    borderSide: const BorderSide(
                      color: AppColors.darkGreenColor,
                      width: 1.2,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppSizes.radiusM),
                    borderSide: const BorderSide(
                      color: AppColors.darkGreenColor,
                      width: 1.6,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: AppSizes.spaceL),

              // 3. عنوان القسم: UNIVERSITIES
              Text(
                'UNIVERSITIES',
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                style: AppStyles.caption.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                  fontSize: screenWidth < 360 ? 11 : 11.5,
                ),
              ),

              const SizedBox(height: AppSizes.spaceS),

              // 4. قائمة الجامعات داخل حاوية بيضاء موحدة
              Expanded(
                child: filteredList.isEmpty
                    ? const Center(
                  child: Text(
                    'No universities found',
                    style: AppStyles.body,
                  ),
                )
                    : Container(
                  margin: const EdgeInsets.only(bottom: AppSizes.spaceL),
                  decoration: BoxDecoration(
                    color: AppColors.whiteColor,
                    borderRadius: BorderRadius.circular(AppSizes.radiusL),
                    border: Border.all(color: AppColors.beigeTapsColor),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppSizes.radiusL),
                    child: ListView.separated(
                      keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                      itemCount: filteredList.length,
                      separatorBuilder: (_, __) => const Divider(
                        height: 1,
                        thickness: 1,
                        indent: AppSizes.spaceM,
                        endIndent: AppSizes.spaceM,
                        color: AppColors.beigeTapsColor,
                      ),
                      itemBuilder: (context, index) {
                        final uni = filteredList[index];
                        return UniversityItemWidget(
                          university: uni,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => RidesNearYou(
                                  origin: widget.origin,
                                  destination: uni.name,
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}