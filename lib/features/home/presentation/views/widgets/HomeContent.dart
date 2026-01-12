import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:swapskill/features/home/domain/entities/UserEntity.dart';
import '../../../../../core/constants/colors.dart';
import 'HomeHeader.dart';
import 'TechGroupsPageView.dart';
import 'WelcomeSection.dart';
import 'StatsOverview.dart';
import 'QuickActions.dart';
import 'FeaturedSkills.dart';

class HomeContent extends StatefulWidget {
  final UserEntity user;
  final double scrollOffset;
  final VoidCallback onRefresh;
  final bool isDarkMode;

  const HomeContent({
    super.key,
    required this.user,
    required this.scrollOffset,
    required this.onRefresh,
    required this.isDarkMode,
  });

  @override
  State<HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<HomeContent> {
  final ScrollController _scrollController = ScrollController();
  double _currentScrollOffset = 0.0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    setState(() {
      _currentScrollOffset = _scrollController.offset;
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final safeAreaBottom = MediaQuery.of(context).viewInsets.bottom;
    final bottomPadding = safeAreaBottom > 0 ? safeAreaBottom : 20.h;

    return NotificationListener<ScrollNotification>(
      onNotification: (scrollNotification) => false,
      child: Container(
        decoration: BoxDecoration(
          gradient: widget.isDarkMode
              ? LinearGradient(
            colors: [AppColors.darkBackground, AppColors.darkSurface],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: const [0.0, 0.8],
          )
              : LinearGradient(
            colors: [AppColors.primaryColor, AppColors.secondaryColor],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: const [0.0, 0.8],
          ),
        ),
        child: CustomScrollView(
          controller: _scrollController,
          physics: const BouncingScrollPhysics(),
          slivers: [

            SliverAppBar(
              expandedHeight: 100.h,
              floating: false,
              automaticallyImplyLeading: false,
              pinned: true,
              snap: false,
              stretch: true,
              flexibleSpace: FlexibleSpaceBar(
                collapseMode: CollapseMode.pin,
                background: HomeHeader(
                  scrollOffset: _currentScrollOffset,
                  user: widget.user,
                  isDarkMode: widget.isDarkMode,
                ),
              ),
              backgroundColor: Colors.transparent,
              elevation: 0,
            ),


            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.only(
                  left: 20.w,
                  right: 20.w,
                  top: 20.h,
                  bottom: bottomPadding,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    WelcomeSection(
                      user: widget.user,
                      isDarkMode: widget.isDarkMode,
                    ),
                    SizedBox(height: 25.h),
                    TechGroupsPageView(
                      isDarkMode: widget.isDarkMode,
                    ),
                    SizedBox(height: 25.h),

                    StatsOverview(
                      user: widget.user,
                      isDarkMode: widget.isDarkMode,
                    ),
                    SizedBox(height: 25.h),
                    QuickActions(
                      isDarkMode: widget.isDarkMode,
                    ),
                    SizedBox(height: 25.h),
                    FeaturedSkills(
                      isDarkMode: widget.isDarkMode,
                    ),
                    SizedBox(height: 80.h),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}