import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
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

    return Scaffold(
      appBar: AppBar(
        title: Text(techGroup.getHeader(langCode)),
        backgroundColor: isDarkMode ? Colors.black : Colors.blue,
      ),
      body: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              techGroup.getHeader(langCode),
              style: TextStyle(
                fontSize: 22.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 12.h),
            Text(
              techGroup.getDescription(langCode),
              style: TextStyle(
                fontSize: 16.sp,
                height: 1.6,
              ),
            ),

          ],
        ),
      ),
    );
  }
}
