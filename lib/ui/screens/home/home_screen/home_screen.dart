import 'package:fe_sekty/api/api_client.dart';
import 'package:fe_sekty/data/models/location_model.dart';
import 'package:fe_sekty/data/services/car_setup_repository.dart';
import 'package:fe_sekty/data/services/location_service.dart';
import 'package:fe_sekty/ui/reusable_widget/app_bottom_nav_bar.dart';
import 'package:fe_sekty/ui/screens/home/home_screen/widgets/home_header.dart';
import 'package:fe_sekty/ui/screens/home/home_screen/widgets/map_preview_card.dart';
import 'package:fe_sekty/ui/screens/home/home_screen/widgets/role_action_card.dart';
import 'package:fe_sekty/utils/resources/app_assets.dart';
import 'package:fe_sekty/utils/resources/app_colors.dart';
import 'package:fe_sekty/utils/resources/app_routes.dart';
import 'package:fe_sekty/utils/resources/app_sizes.dart';
import 'package:fe_sekty/utils/resources/app_styles.dart';
import 'package:flutter/material.dart';

/// N01 · Home: ترحّب بالمستخدم، وتعرض موقعه، وتتيح له الانضمام إلى رحلة أو
/// إنشاء رحلة.
///
/// نقاط الربط مع الـ backend:
/// * [locationService]: مصدر بيانات "My location" وزر Update.
/// * [onJoinRide] / [onCreateRide] / [onNotificationsTap]: تستبدل التنقل
///   الافتراضي عندما تصبح الـ flows الحقيقية جاهزة.
/// * [hasUnreadNotifications]: تتحكم في النقطة الحمراء على أيقونة الجرس.
class HomeScreen extends StatefulWidget {
  final LocationService locationService;
  final VoidCallback? onJoinRide;
  final VoidCallback? onCreateRide;
  final VoidCallback? onNotificationsTap;
  final bool hasUnreadNotifications;

  const HomeScreen({
    super.key,
    this.locationService = const MockLocationService(),
    this.onJoinRide,
    this.onCreateRide,
    this.onNotificationsTap,
    this.hasUnreadNotifications = true,
    this.carSetupRepository = defaultCarSetupRepository,
  });

  /// يحدد ما إذا كان "Create a ride" سيفتح إعداد السيارة (لمرة واحدة) أولًا.
  final CarSetupRepository carSetupRepository;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  LocationModel? _location; // null حتى يصل أول موقع
  bool _isUpdatingLocation = false; // يُظهر مؤشر التحميل في زر Update

  @override
  void initState() {
    super.initState();
    _updateLocation(); // جلب الموقع فور فتح الشاشة
  }

  Future<void> _updateLocation() async {
    if (_isUpdatingLocation) return; // منع الطلبات المتكررة أثناء التحديث
    setState(() => _isUpdatingLocation = true);
    try {
      final LocationModel location = await widget.locationService
          .getCurrentLocation();
      if (!mounted) return;
      setState(() => _location = location);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Couldn't update your location.")),
      );
    } finally {
      if (mounted) setState(() => _isUpdatingLocation = false);
    }
  }

  void _openRoute(String routeName) => Navigator.pushNamed(context, routeName); // push فوق Home حتى يعود Back إليها

  /// السائق لأول مرة يُعدّ سيارته قبل إنشاء رحلة؛ بعد ذلك ينتقل
  /// "Create a ride" مباشرة إلى شاشة Create Ride.
  Future<void> _onCreateRide() async {
    final bool setupDone;
    try {
      setupDone = await widget.carSetupRepository.isCarSetupCompleted();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(error is ApiException
            ? error.message
            : "Couldn't check your car details. Try again."),
      ));
      return;
    }
    if (!mounted) return;
    _openRoute(
      setupDone ? AppRoutes.createRideRouteName : AppRoutes.yourCarRouteName,
    );
  }

  void _onTabSelected(AppTab tab) {
    switch (tab) {
      case AppTab.home: // نحن بالفعل في Home
        break;
      case AppTab.ride:
        _openRoute(AppRoutes.ridesNearYouRouteName);
      case AppTab.group:
        _openRoute(AppRoutes.rideGroupsRouteName);
      case AppTab.profile:
        // لا توجد شاشة profile بعد.
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.sizeOf(context).width;
    final double horizontalPadding = AppSizes.screenPadding(screenWidth); // هامش أفقي يتناسب مع عرض الشاشة

    return Scaffold(
      backgroundColor: AppColors.beigeBackGroundColor,
      bottomNavigationBar: AppBottomNavBar(
        currentTab: AppTab.home,
        onTabSelected: _onTabSelected,
      ),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            horizontalPadding,
            AppSizes.spaceL,
            horizontalPadding,
            AppSizes.spaceXL,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSizes.maxContentWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  HomeHeader(
                    hasUnreadNotifications: widget.hasUnreadNotifications,
                    onNotificationsTap:
                        widget.onNotificationsTap ??
                        () => _openRoute(AppRoutes.notificationScreenRouteName),
                  ),
                  const SizedBox(height: AppSizes.spaceXL),
                  const Text('Welcome back', style: AppStyles.greeting),
                  const SizedBox(height: AppSizes.spaceXS),
                  Text(
                    'How are you riding today?',
                    style: AppStyles.headline.copyWith(
                      fontSize: AppSizes.scaled(screenWidth, 26),
                    ),
                  ),
                  const SizedBox(height: AppSizes.spaceL + 4),
                  MapPreviewCard(
                    location: _location,
                    isUpdating: _isUpdatingLocation,
                    onUpdate: _updateLocation,
                  ),
                  const SizedBox(height: AppSizes.spaceL),
                  // IntrinsicHeight يُبقي البطاقتين بنفس الارتفاع حتى لو
                  // التفّ النص الفرعي لإحداهما على أسطر أكثر.
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: RoleActionCard(
                            iconAsset: AppAssets.student_icon,
                            title: 'Join a ride',
                            subtitle: "I'm a student. Find a seat near me",
                            onTap:
                                widget.onJoinRide ??
                                () =>
                                    _openRoute(AppRoutes.studentHomeRouteName),
                          ),
                        ),
                        const SizedBox(width: AppSizes.spaceM),
                        Expanded(
                          child: RoleActionCard(
                            iconAsset: AppAssets.driver_icon,
                            title: 'Create a ride',
                            subtitle: "I'm a driver. Offer my seats",
                            highlighted: true,
                            onTap: widget.onCreateRide ?? _onCreateRide,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
