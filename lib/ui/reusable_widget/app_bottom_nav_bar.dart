import 'package:fe_sekty/utils/resources/app_assets.dart';
import 'package:fe_sekty/utils/resources/app_colors.dart';
import 'package:fe_sekty/utils/resources/app_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// تبويبات شريط التنقل السفلي الرئيسي، بترتيب ظهورها.
enum AppTab {
  home('Home', AppAssets.home_icon),
  ride('Ride', AppAssets.car_icon),
  group('Group', AppAssets.groups_icon),
  profile('Profile', AppAssets.profile_icon);

  final String label;
  final String icon;

  const AppTab(this.label, this.icon);
}

/// شريط التنقل السفلي المشترك بين الشاشات الرئيسية.
class AppBottomNavBar extends StatelessWidget {
  final AppTab currentTab;
  final ValueChanged<AppTab> onTabSelected;

  const AppBottomNavBar({
    super.key,
    required this.currentTab,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        border: Border(
          top: BorderSide(
            color: AppColors.beigeTapsColor.withValues(alpha: 0.6),
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            children: [
              for (final tab in AppTab.values) // عنصر لكل تبويب بعرض متساوٍ
                Expanded(
                  child: _NavItem(
                    tab: tab,
                    isSelected: tab == currentTab,
                    onTap: () => onTabSelected(tab),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// عنصر تبويب واحد: أيقونة SVG وتحتها الاسم، ويتلوّن حسب حالة الاختيار.
class _NavItem extends StatelessWidget {
  final AppTab tab;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavItem({
    required this.tab,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // أخضر للتبويب المختار، ورمادي باهت للباقي
    final Color color = isSelected
        ? AppColors.darkGreenColor
        : AppColors.grayColor.withValues(alpha: 0.5);

    return Semantics(
      selected: isSelected,
      button: true,
      label: tab.label,
      excludeSemantics: true, // قارئ الشاشة يقرأ الاسم مرة واحدة فقط
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SvgPicture.asset(
                tab.icon,
                width: 22,
                height: 22,
                colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
              ),
              const SizedBox(height: 4),
              Text(
                tab.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppStyles.navLabel.copyWith(
                  color: color,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
