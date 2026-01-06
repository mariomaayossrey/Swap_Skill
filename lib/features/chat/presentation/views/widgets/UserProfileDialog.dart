import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/core/localization/app_localizations.dart';
import 'package:swapskill/core/providers/locale_provider.dart';
import 'package:swapskill/core/providers/theme_provider.dart';
import 'package:swapskill/features/chat/data/models/ChatUser.dart';

class UserProfileDialog extends StatelessWidget {
  final ChatUser user;
  final Function(ChatUser) onMessage;
  final ImageProvider? profileImage;

  const UserProfileDialog({
    super.key,
    required this.user,
    required this.onMessage,
    this.profileImage,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final appLocalizations = AppLocalizations.of(context);
    final localeProvider = Provider.of<LocaleProvider>(context);
    final isRTL = localeProvider.locale.languageCode == 'ar';

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: Directionality(
        textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
        child: Container(
          decoration: BoxDecoration(
            color: themeProvider.isDarkMode ? AppColors.darkCard : Colors.white,
            borderRadius: BorderRadius.circular(30),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 30,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildHeader(context, themeProvider),
              _buildUserInfo(context, themeProvider, appLocalizations!, isRTL),
            ],
          ),
        ).animate().scale(
          duration: 400.ms,
          curve: Curves.easeOutBack,
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AppThemeProvider themeProvider) {
    return Container(
      height: 140,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primaryColor, AppColors.secondaryColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(30),
        ),
      ),
      child: Center(
        child: Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: themeProvider.isDarkMode ? AppColors.darkCard : Colors.white,
            border: Border.all(
              color: themeProvider.isDarkMode ? AppColors.darkCard : Colors.white,
              width: 4,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 15,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: ClipOval(
            child: profileImage != null
                ? Image(
              image: profileImage!,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return _buildDefaultAvatar(themeProvider);
              },
            )
                : _buildDefaultAvatar(themeProvider),
          ),
        ),
      ),
    );
  }

  Widget _buildUserInfo(BuildContext context, AppThemeProvider themeProvider, AppLocalizations appLocalizations, bool isRTL) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Text(
            user.name,
            style: TextStyle(
              color: themeProvider.isDarkMode ? AppColors.darkText : AppColors.darkBlue,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: user.isOnline ? Colors.green : Colors.grey,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                user.statusText,
                style: TextStyle(
                  color: themeProvider.isDarkMode
                      ? AppColors.darkText.withOpacity(0.6)
                      : Colors.grey.shade600,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          if (user.skillsToTeach.isNotEmpty) ...[
            _buildSkillSection(
              context,
              appLocalizations.translate('skills_to_teach'),
              user.skillsToTeach,
              themeProvider,
              isRTL,
            ),
            const SizedBox(height: 20),
          ],

          if (user.skillsToLearn.isNotEmpty) ...[
            _buildSkillSection(
              context,
              appLocalizations.translate('skills_to_learn'),
              user.skillsToLearn,
              themeProvider,
              isRTL,
            ),
            const SizedBox(height: 24),
          ],

          _buildActionButtons(context, appLocalizations, isRTL),
        ],
      ),
    );
  }

  Widget _buildSkillSection(
      BuildContext context,
      String title,
      List<String> skills,
      AppThemeProvider themeProvider,
      bool isRTL,
      ) {
    return Column(
      crossAxisAlignment: isRTL ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: themeProvider.isDarkMode ? AppColors.darkText : AppColors.darkBlue,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          alignment: isRTL ? WrapAlignment.end : WrapAlignment.start,
          spacing: 10,
          runSpacing: 8,
          children: skills.take(6).map((skill) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primaryColor, AppColors.secondaryColor],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                skill,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context, AppLocalizations appLocalizations, bool isRTL) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => Navigator.pop(context),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primaryColor,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              side: const BorderSide(color: AppColors.primaryColor),
            ),
            child: Text(
              appLocalizations.translate('close'),
              style: TextStyle(fontSize: 16, color: AppColors.primaryColor),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              onMessage(user);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              elevation: 2,
            ),
            child: Text(
              appLocalizations.translate('message'),
              style: const TextStyle(fontSize: 16),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDefaultAvatar(AppThemeProvider themeProvider) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primaryColor, AppColors.secondaryColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        shape: BoxShape.circle,
      ),
      child: const Icon(
        Icons.person,
        color: Colors.white,
        size: 50,
      ),
    );
  }
}