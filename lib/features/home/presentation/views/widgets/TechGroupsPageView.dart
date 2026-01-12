import 'package:flutter/material.dart';
import '../../../data/mappers/TechGroup.dart';
import '../../../data/repositories/TechGroupService.dart';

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

  late final Future<List<TechGroup>> _future =
  TechGroupService.loadTechGroups();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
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

        return Directionality(
          textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
          child: Column(
            children: [
              SizedBox(
                height: 150,
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: techGroups.length,
                  onPageChanged: (index) {
                    setState(() => _currentIndex = index);
                  },
                  itemBuilder: (context, index) {
                    final group = techGroups[index];

                    return Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            group.getHeader(langCode),
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: widget.isDarkMode
                                  ? Colors.white
                                  : Colors.black,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            group.getDescription(langCode),
                            style: TextStyle(
                              fontSize: 14,
                              height: 1.5,
                              color: widget.isDarkMode
                                  ? Colors.white70
                                  : Colors.grey.shade700,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),

              /// Indicator
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  techGroups.length,
                      (index) => AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: _currentIndex == index ? 18 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: _currentIndex == index
                          ? (widget.isDarkMode
                          ? Colors.white
                          : Colors.blue)
                          : Colors.grey.shade400,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
