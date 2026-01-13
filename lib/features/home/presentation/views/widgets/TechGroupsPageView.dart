import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:swapskill/core/constants/colors.dart';
import '../../../../../core/localization/app_localizations.dart';
import '../../../data/mappers/TechGroup.dart';
import '../../../data/repositories/TechGroupService.dart';
import '../../screens/TechGroupDetailsPage.dart';

class TechGroupsPageView extends StatefulWidget {
  final bool isDarkMode;

  const TechGroupsPageView({
    super.key,
    required this.isDarkMode,
  });

  @override
  State<TechGroupsPageView> createState() => _TechGroupsPageViewState();
}

class _TechGroupsPageViewState extends State<TechGroupsPageView> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;
  Timer? _timer;
  List<TechGroup>? _techGroups;

  late final Future<List<TechGroup>> _future =
      TechGroupService.loadTechGroups().then((groups) {
    if (mounted) {
      _startAutoScroll(groups.length);
      setState(() => _techGroups = groups); // Optionally store if needed for other logic
    }
    return groups;
  });

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _startAutoScroll(int count) {
    _timer?.cancel();
    if (count <= 1) return;

    _timer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (_pageController.hasClients) {
        final nextPage = (_currentIndex + 1) % count;
        _pageController.animateToPage(
          nextPage,
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeInOutCubic,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final langCode = Localizations.localeOf(context).languageCode;
    final isArabic = langCode == 'ar';

    return FutureBuilder<List<TechGroup>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(
            height: 180,
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const SizedBox();
        }

        final techGroups = snapshot.data!;
        // Ensure timer is restarted if data length changes (though here it's a one-time load)
        if (_timer == null || !_timer!.isActive) {
           // Safety check, but _future logic handles main start.
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(context)!.translate('about_the_technology_group'),
              style: TextStyle(
                color: widget.isDarkMode ? AppColors.darkText : Colors.white,
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 15.h),
            Directionality(
              textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
              child: Column(
                children: [
                  SizedBox(
                    height: 170.h,
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: techGroups.length,
                      onPageChanged: (index) {
                        setState(() => _currentIndex = index);
                      },
                      itemBuilder: (context, index) {
                        final group = techGroups[index];

                        return GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => TechGroupDetailsPage(
                                  techGroup: group,
                                  isDarkMode: widget.isDarkMode,
                                ),
                              ),
                            );
                          },
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: widget.isDarkMode
                                    ? [
                                        AppColors.darkPrimaryColor,
                                        AppColors.darkSecondaryColor
                                      ]
                                    : [
                                        AppColors.primaryColor,
                                        AppColors.secondaryColor
                                      ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: [
                                BoxShadow(
                                  color: (widget.isDarkMode
                                          ? AppColors.darkPrimaryColor
                                          : AppColors.primaryColor)
                                      .withOpacity(0.3),
                                  blurRadius: 15,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Stack(
                              children: [
                                // Decorative shapes
                                Positioned(
                                  right: -20,
                                  top: -20,
                                  child: CircleAvatar(
                                    radius: 50,
                                    backgroundColor: Colors.white.withOpacity(0.1),
                                  ),
                                ),
                                Positioned(
                                  left: -10,
                                  bottom: -10,
                                  child: CircleAvatar(
                                    radius: 30,
                                    backgroundColor: Colors.white.withOpacity(0.1),
                                  ),
                                ),
                                // Content
                                Padding(
                                  padding: const EdgeInsets.all(24),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        group.getHeader(langCode),
                                        style: const TextStyle(
                                          fontSize: 22,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        group.getDescription(langCode),
                                        style: TextStyle(
                                          fontSize: 14,
                                          height: 1.5,
                                          color: Colors.white.withOpacity(0.9),
                                          fontWeight: FontWeight.w500,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ).animate().fadeIn(duration: 400.ms).slideX(begin: 0.1, end: 0),
                        );
                      },
                    ),
                  ),

                  /// Indicator
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      techGroups.length,
                      (index) => AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: _currentIndex == index ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _currentIndex == index
                              ? (widget.isDarkMode ? AppColors.darkPrimaryColor : AppColors.primaryColor)
                              : (widget.isDarkMode ? Colors.white24 : Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
