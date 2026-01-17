import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../data/mappers/TechGroup.dart';

class TechGroupDetailsPage extends StatelessWidget {
  final TechGroup techGroup;
  final bool isDarkMode;

  const TechGroupDetailsPage({
    super.key,
    required this.techGroup,
    required this.isDarkMode,
  });

  @override
  Widget build(BuildContext context) {
    final langCode = Localizations.localeOf(context).languageCode;
    final isArabic = langCode == 'ar';

    final bgColor = isDarkMode ? const Color(0xFF0F172A) : Colors.white;
    final cardColor = isDarkMode ? const Color(0xFF1E293B) : Colors.white;

    return Directionality(
      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: bgColor,
        appBar: AppBar(
          elevation: 0,
          backgroundColor: Colors.transparent,
          flexibleSpace: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDarkMode
                    ? [Colors.blueGrey.shade900, Colors.black]
                    : [Colors.blue, Colors.indigo],
              ),
            ),
          ),
          title: Text(
            AppLocalizations.of(context)!.translate('about_the_technology_group'),
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.all(20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// Header Title
              Text(
                techGroup.getHeader(langCode),
                style: TextStyle(
                  fontSize: 30.sp,
                  fontWeight: FontWeight.bold,
                  color: isDarkMode ? Colors.white : Colors.black,
                ),
              ),
              SizedBox(height: 12.h),

              /// Description Card
              Container(
                padding: EdgeInsets.all(18.w),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Text(
                  techGroup.getDescription(langCode),
                  style: TextStyle(
                    fontSize: 17.sp,
                    height: 1.7,
                    color:
                    isDarkMode ? Colors.white70 : Colors.grey.shade800,
                  ),
                ),
              ),

              SizedBox(height: 28.h),

              /// Skills Section
              if (techGroup.skills.isNotEmpty) ...[
                Text(
                  isArabic ? "المهارات والتقنيات" : "Skills & Technologies",
                  style: TextStyle(
                    fontSize: 22.sp,
                    fontWeight: FontWeight.w600,
                    color: isDarkMode ? Colors.white : Colors.black,
                  ),
                ),
                SizedBox(height: 16.h),

                Wrap(
                  spacing: 10.w,
                  runSpacing: 10.h,
                  children: techGroup.skills.map((skill) {
                    return Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 14.w,
                        vertical: 8.h,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: isDarkMode
                              ? [
                            Colors.blueGrey.shade700,
                            Colors.blueGrey.shade900
                          ]
                              : [Colors.blue, Colors.indigo],
                        ),
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.15),
                            blurRadius: 6,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Text(
                        skill,
                        style: TextStyle(
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
