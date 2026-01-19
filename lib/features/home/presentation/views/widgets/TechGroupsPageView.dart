import 'dart:async';
import 'dart:math';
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
  final PageController _pageController = PageController(viewportFraction: 0.85);
  int _currentIndex = 0;
  Timer? _timer;
  late double _pageOffset = 0;
  List<TechGroup>? _techGroups;
  late final Future<List<TechGroup>> _future =
  TechGroupService.loadTechGroups().then((groups) {
    if (mounted) {
      _startAutoScroll(groups.length);
      setState(() => _techGroups = groups);
    }
    return groups;
  });

  @override
  void initState() {
    super.initState();
    _pageController.addListener(() {
      setState(() {
        _pageOffset = _pageController.page ?? 0;
      });
    });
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



  void _navigateToDetails(BuildContext context, TechGroup group) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TechGroupDetailsPage(
          techGroup: group,
          isDarkMode: widget.isDarkMode,
        ),
      ),
    );
  }


  Widget _buildTechGroupCard(TechGroup group, int index) {
    final langCode = Localizations.localeOf(context).languageCode;
    final isArabic = langCode == 'ar';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: PhysicalModel(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(24.r),
        clipBehavior: Clip.antiAlias,
        elevation: 0,
        shadowColor: (widget.isDarkMode
            ? AppColors.darkPrimaryColor
            : AppColors.primaryColor)
            .withOpacity(0.3),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: widget.isDarkMode
                  ? [
                AppColors.darkPrimaryColor,
                AppColors.darkSecondaryColor,
              ]
                  : [
                AppColors.primaryColor,
                AppColors.secondaryColor,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Stack(
            children: [
              // Decorative shapes
              Positioned(
                right: -20.w,
                top: -20.w,
                child: Container(
                  width: 100.w,
                  height: 100.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.1),
                  ),
                ),
              ),
              Positioned(
                left: -10.w,
                bottom: -10.w,
                child: Container(
                  width: 60.w,
                  height: 60.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.1),
                  ),
                ),
              ),
              // Content
              Padding(
                padding: EdgeInsets.all(24.w),
                child: Column(
                  crossAxisAlignment:
                  isArabic ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      group.getHeader(langCode),
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      group.getDescription(langCode),
                      style: TextStyle(
                        fontSize: 12.sp,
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
        ),
      ),
    ).animate().fadeIn(duration: 400.ms).slideX(
      begin: isArabic ? -0.1 : 0.1,
      end: 0,
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<TechGroup>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return SizedBox(
            height: 200.h,
            child: Center(
              child: CircularProgressIndicator(
                color: widget.isDarkMode ? Colors.white : AppColors.primaryColor,
              ),
            ),
          );
        }

        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return SizedBox(
            height: 100.h,
            child: Center(
              child: Text(
                AppLocalizations.of(context)!.translate('no_groups_available'),
                style: TextStyle(
                  color: widget.isDarkMode ? AppColors.darkText : Colors.white,
                ),
              ),
            ),
          );
        }

        final techGroups = snapshot.data!;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppLocalizations.of(context)!.translate('about_the_technology_group'),
                    style: TextStyle(
                      color: widget.isDarkMode ? AppColors.darkText : Colors.white,
                      fontSize: 18.sp,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.3,
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
                    decoration: BoxDecoration(
                      color: widget.isDarkMode
                          ? Colors.white.withOpacity(0.1)
                          : Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Text(
                      '${_currentIndex + 1}/${techGroups.length}',
                      style: TextStyle(
                        color: widget.isDarkMode ? Colors.white : Colors.white,
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 20.h),

            // PageView with interactive cards
            SizedBox(
              height: 200.h,
              child: PageView.builder(
                controller: _pageController,
                itemCount: techGroups.length,
                onPageChanged: (index) {
                  setState(() => _currentIndex = index);
                },
                padEnds: false,
                itemBuilder: (context, index) {
                  final group = techGroups[index];
                  final pageDiff = index - _pageOffset;
                  final scale = 1 - (pageDiff.abs() * 0.15);
                  final opacity = 1 - (pageDiff.abs() * 0.5);

                  return GestureDetector(
                    onTap: () {
                      _navigateToDetails(context, group);
                    },
                    child: Transform.scale(
                      scale: scale,
                      child: Opacity(
                        opacity: opacity.clamp(0.5, 1.0),
                        child: _buildTechGroupCard(group, index),
                      ),
                    ),
                  );
                },
              ),
            ),

            SizedBox(height: 16.h),

            // Enhanced indicators
            Center(
              child: Wrap(
                spacing: 8.w,
                runSpacing: 4.h,
                alignment: WrapAlignment.center,
                children: List.generate(techGroups.length, (index) {
                  return GestureDetector(
                    onTap: () {
                      _pageController.animateToPage(
                        index,
                        duration: 300.ms,
                        curve: Curves.easeInOut,
                      );
                    },
                    child: AnimatedContainer(
                      duration: 300.ms,
                      width: _currentIndex == index ? 32.w : 8.w,
                      height: 8.h,
                      decoration: BoxDecoration(
                        gradient: _currentIndex == index
                            ? LinearGradient(
                          colors: [
                            AppColors.primaryColor,
                            AppColors.secondaryColor,
                          ],
                        )
                            : null,
                        color: _currentIndex == index
                            ? null
                            : widget.isDarkMode
                            ? Colors.white.withOpacity(0.2)
                            : Colors.white.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(12.r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12.r),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          decoration: BoxDecoration(
            color: widget.isDarkMode
                ? Colors.white.withOpacity(0.1)
                : Colors.white.withOpacity(0.15),
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(
              color: widget.isDarkMode
                  ? Colors.white.withOpacity(0.2)
                  : Colors.white.withOpacity(0.3),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 16.w,
                color: widget.isDarkMode ? Colors.white : Colors.white,
              ),
              SizedBox(width: 6.w),
              Text(
                label,
                style: TextStyle(
                  color: widget.isDarkMode ? Colors.white : Colors.white,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}