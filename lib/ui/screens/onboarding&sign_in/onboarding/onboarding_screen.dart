import 'package:fe_sekty/ui/reusable_widget/custom_elevated_botton.dart';
import 'package:fe_sekty/ui/screens/onboarding&sign_in/onboarding/onboarding_model.dart';
import 'package:fe_sekty/ui/screens/onboarding&sign_in/onboarding/widgets/arriving_chip.dart';
import 'package:fe_sekty/ui/screens/onboarding&sign_in/onboarding/widgets/onboarding_header.dart';
import 'package:fe_sekty/ui/screens/onboarding&sign_in/onboarding/widgets/onboarding_page_indicator.dart';
import 'package:fe_sekty/utils/resources/app_colors.dart';
import 'package:fe_sekty/utils/resources/app_routes.dart';
import 'package:flutter/material.dart';

/// Fraction of the screen height where the bottom card starts.
const double _cardTopFraction = 0.53;
const double _cardRadius = 28;
const double _horizontalPadding = 24;

/// Space reserved under the status bar for [OnboardingHeader]
/// (16 top padding + pill height + a small gap).
const double _headerInset = 56;

const List<OnboardingModel> _pages = OnboardingModel.pages;

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  bool get _isLastPage => _currentIndex == _pages.length - 1;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Decode every page image up front so swiping never shows a blank frame.
    for (final page in _pages) {
      precacheImage(AssetImage(page.image), context);
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToNextPage() {
    _pageController.nextPage(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _finishOnboarding() {
    Navigator.pushReplacementNamed(context, AppRoutes.signInRouteName);
  }

  @override
  Widget build(BuildContext context) {
    final double cardTop = MediaQuery.sizeOf(context).height * _cardTopFraction;

    return Scaffold(
      backgroundColor: AppColors.whiteColor,
      body: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            itemCount: _pages.length,
            onPageChanged: (index) => setState(() => _currentIndex = index),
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

class _OnboardingPage extends StatelessWidget {
  final OnboardingModel page;
  final double cardTop;

  const _OnboardingPage({required this.page, required this.cardTop});

  @override
  Widget build(BuildContext context) {
    final double imageHeight = cardTop + _cardRadius;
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
            left: MediaQuery.sizeOf(context).width * 0.58,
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
            padding: const EdgeInsets.fromLTRB(
                _horizontalPadding, 48, _horizontalPadding, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  page.title,
                  style: const TextStyle(
                    color: AppColors.blackColor,
                    fontSize: 26,
                    height: 1.15,
                    fontWeight: FontWeight.w800,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  page.body,
                  style: const TextStyle(
                    color: AppColors.grayColor,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildImage(BuildContext context) {
    final Color? backdropColor = page.backdropColor;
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
            aspectRatio: 1, // the illustration is square
            // The PNG has a white, slightly off-white-bordered background:
            // multiplying with the backdrop turns white into the backdrop
            // colour, and the slight zoom + clip crops the border edge.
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
