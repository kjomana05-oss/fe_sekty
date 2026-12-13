import 'package:fe_sekty/ui/reusable_widget/custom_elevated_botton.dart';
import 'package:fe_sekty/ui/screens/onboarding&sign_in/onboarding/onboarding_model.dart';
import 'package:fe_sekty/ui/screens/onboarding&sign_in/onboarding/widgets/arriving_chip.dart';
import 'package:fe_sekty/ui/screens/onboarding&sign_in/onboarding/widgets/onboarding_header.dart';
import 'package:fe_sekty/ui/screens/onboarding&sign_in/onboarding/widgets/onboarding_page_indicator.dart';
import 'package:fe_sekty/utils/resources/app_colors.dart';
import 'package:fe_sekty/utils/resources/app_routes.dart';
import 'package:fe_sekty/utils/resources/app_sizes.dart';
import 'package:fe_sekty/utils/resources/app_styles.dart';
import 'package:flutter/material.dart';

/// نسبة ارتفاع الشاشة التي تبدأ عندها البطاقة السفلية. في الشاشات القصيرة
/// تبدأ البطاقة أعلى حتى يبقى للعنوان والنص مساحة كافية.
const double _cardTopFraction = 0.53;
const double _compactCardTopFraction = 0.46;
const double _compactHeightBreakpoint = 700;
const double _cardRadius = 28;
const double _horizontalPadding = 24;

/// ارتفاع أزرار التحكم السفلية (زر Next) مع الـ padding السفلي لها.
/// يُضاف هذا المقدار كـ padding لمحتوى البطاقة حتى لا ينزلق النص تحتها.
const double _controlsHeight = 56 + 24;

/// المساحة المحجوزة تحت شريط الحالة لـ [OnboardingHeader]
/// (16 padding علوي + ارتفاع الكبسولة + فراغ صغير).
const double _headerInset = 56;

const List<OnboardingModel> _pages = OnboardingModel.pages;

/// شاشات الـ onboarding الثلاث: صورة في الأعلى وبطاقة نص في الأسفل، مع Skip / Next.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0; // رقم الصفحة الظاهرة حاليًا

  bool get _isLastPage => _currentIndex == _pages.length - 1;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // فك ترميز صور كل الصفحات مسبقًا حتى لا يظهر إطار فارغ أثناء السحب.
    for (final page in _pages) {
      precacheImage(AssetImage(page.image), context);
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  // الانتقال للصفحة التالية بحركة سلسة
  void _goToNextPage() {
    _pageController.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _finishOnboarding() {
    // Onboarding ← 05 Create account. تبقى شاشة Onboarding في الأسفل حتى
    // يرجع زر الرجوع في شاشات الدخول إليها؛ وبعد نجاح Register / Sign in
    // يُمسح الـ stack بالكامل وتُفتح Home.
    Navigator.pushNamed(context, AppRoutes.createAccountRouteName);
  }

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.sizeOf(context).height;
    // موضع بداية البطاقة: أعلى قليلًا في الشاشات القصيرة
    final double cardTop = screenHeight *
        (screenHeight < _compactHeightBreakpoint
            ? _compactCardTopFraction
            : _cardTopFraction);

    return Scaffold(
      backgroundColor: AppColors.whiteColor,
      body: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            itemCount: _pages.length,
            onPageChanged: (index) => setState(() => _currentIndex = index), // تحديث الهيدر والمؤشر
            itemBuilder: (context, index) =>
                _OnboardingPage(page: _pages[index], cardTop: cardTop),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                    _horizontalPadding, 16, _horizontalPadding, 0),
                child: OnboardingHeader(
                  currentIndex: _currentIndex,
                  count: _pages.length,
                ),
              ),
            ),
          ),
          Positioned(
            top: cardTop + 24,
            left: _horizontalPadding,
            child: OnboardingPageIndicator(
              count: _pages.length,
              currentIndex: _currentIndex,
            ),
          ),
          Positioned(
            left: _horizontalPadding,
            right: _horizontalPadding,
            bottom: 0,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 24),
                // الصفحة الأخيرة: زر "Get started"؛ غيرها: Skip وسهم Next
                child: _isLastPage
                    ? CustomElevatedButton(
                        text: 'Get started',
                        onPressed: _finishOnboarding,
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          TextButton(
                            onPressed: _finishOnboarding,
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.blackColor,
                              padding: EdgeInsets.zero,
                              minimumSize: const Size(48, 48),
                              alignment: Alignment.centerLeft,
                            ),
                            child: const Text(
                              'Skip',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          SizedBox(
                            width: 56,
                            height: 56,
                            child: ElevatedButton(
                              onPressed: _goToNextPage,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.darkGreenColor,
                                foregroundColor: AppColors.whiteColor,
                                shape: const CircleBorder(),
                                padding: EdgeInsets.zero,
                                elevation: 0,
                              ),
                              child: const Icon(Icons.arrow_forward, size: 22),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// صفحة onboarding واحدة: الصورة، وشريحة الوصول (اختيارية)، وبطاقة النص.
class _OnboardingPage extends StatelessWidget {
  final OnboardingModel page;
  final double cardTop;

  const _OnboardingPage({required this.page, required this.cardTop});

  @override
  Widget build(BuildContext context) {
    final double imageHeight = cardTop + _cardRadius; // الصورة تمتد تحت زوايا البطاقة الدائرية
    final double screenWidth = MediaQuery.sizeOf(context).width;
    final String? arrivingIn = page.arrivingIn;

    return Stack(
      children: [
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: imageHeight,
          child: _buildImage(context),
        ),
        if (arrivingIn != null)
          Positioned(
            left: screenWidth * 0.58,
            top: imageHeight * 0.42,
            child: ArrivingChip(time: arrivingIn),
          ),
        Positioned(
          top: cardTop,
          left: 0,
          right: 0,
          bottom: 0,
          child: Container(
            decoration: const BoxDecoration(
              color: AppColors.whiteColor,
              borderRadius:
                  BorderRadius.vertical(top: Radius.circular(_cardRadius)),
            ),
            // قابلة للتمرير حتى لا يفيض النص خارج البطاقة مع أحجام الخط الكبيرة
            // في النظام أو الترجمات الطويلة؛ والـ padding السفلي يُبعد النص
            // عن أزرار Skip / Next.
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                _horizontalPadding,
                48,
                _horizontalPadding,
                _controlsHeight +
                    MediaQuery.paddingOf(context).bottom +
                    AppSizes.spaceL,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    page.title,
                    style: AppStyles.headline.copyWith(
                      fontSize: AppSizes.scaled(screenWidth, 26),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(page.body, style: AppStyles.body),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildImage(BuildContext context) {
    final Color? backdropColor = page.backdropColor;
    // بدون لون خلفية: الصورة تملأ المساحة العلوية بالكامل
    if (backdropColor == null) {
      return Image.asset(page.image, fit: BoxFit.cover);
    }

    return ColoredBox(
      color: backdropColor,
      child: Padding(
        padding: EdgeInsets.only(
          top: MediaQuery.paddingOf(context).top + _headerInset,
          bottom: _cardRadius,
        ),
        child: Center(
          child: AspectRatio(
            aspectRatio: 1, // الرسمة مربعة
            // ملف PNG خلفيته بيضاء بحافة مائلة قليلًا للأبيض الباهت:
            // الدمج بـ multiply مع لون الخلفية يحوّل الأبيض إلى لون الخلفية،
            // والتكبير البسيط مع القص يُخفي تلك الحافة.
            child: ClipRect(
              child: Transform.scale(
                scale: 1.1,
                child: Image.asset(
                  page.image,
                  fit: BoxFit.contain,
                  color: backdropColor,
                  colorBlendMode: BlendMode.multiply,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
