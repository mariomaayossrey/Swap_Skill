import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/core/localization/app_localizations.dart';
import 'package:swapskill/core/providers/locale_provider.dart';
import '../../../../../core/providers/theme_provider.dart';
import '../../../data/models/ChatRoom.dart';
import '../../../data/models/ChatUser.dart';

class ChatListItem extends StatelessWidget {
  final ChatRoom chatRoom;
  final String currentUserId;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final Function(ChatUser) onProfileTap;

  const ChatListItem({
    Key? key,
    required this.chatRoom,
    required this.currentUserId,
    required this.onTap,
    required this.onDelete,
    required this.onProfileTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final appLocalizations = AppLocalizations.of(context)!;
    final localeProvider = Provider.of<LocaleProvider>(context);

    final otherUser = _getOtherUser(chatRoom, currentUserId, context, appLocalizations);
    final lastMessage = chatRoom.lastMessage?['text'] ?? appLocalizations.translate('start_conversation');
    final isFromMe = chatRoom.lastMessage?['senderId'] == currentUserId;
    final unreadCount = chatRoom.unreadCount?[currentUserId] ?? 0;
    final hasUnread = unreadCount > 0;

    // Check if Arabic (RTL)
    final isRTL = localeProvider.locale.languageCode == 'ar';

    return Container(
      decoration: BoxDecoration(
        color: themeProvider.isDarkMode ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(25.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20.r,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(25.r),
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.all(20.w),
            child: Row(
              children: isRTL
                  ? [
                // Arabic layout (RTL)
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            _formatTime(context, chatRoom.updatedAt, appLocalizations),
                            style: TextStyle(
                              color: themeProvider.isDarkMode
                                  ? AppColors.darkText.withOpacity(0.6)
                                  : Colors.grey.shade600,
                              fontSize: 12.sp,
                              fontWeight: hasUnread ? FontWeight.w600 : FontWeight.normal,
                            ),
                          ),
                          SizedBox(width: 8.w),
                          _buildChatItemMenu(context, appLocalizations),
                          if (hasUnread) ...[
                            SizedBox(width: 8.w),
                            _buildUnreadCounter(unreadCount),
                          ],
                        ],
                      ),
                      SizedBox(height: 8.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Text(
                              otherUser.name,
                              style: TextStyle(
                                color: themeProvider.isDarkMode
                                    ? AppColors.darkText
                                    : AppColors.darkBlue,
                                fontSize: 18.sp,
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.right,
                            ),
                          ),
                          SizedBox(width: 16.w),
                          _buildUserAvatar(otherUser, themeProvider, context),
                        ],
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        isFromMe ? '${appLocalizations.translate('you_prefix')} $lastMessage' : lastMessage,
                        style: TextStyle(
                          color: hasUnread
                              ? (themeProvider.isDarkMode ? AppColors.darkText : AppColors.darkBlue)
                              : (themeProvider.isDarkMode ? AppColors.darkText.withOpacity(0.6) : Colors.grey.shade600),
                          fontSize: 14.sp,
                          fontWeight: hasUnread ? FontWeight.w600 : FontWeight.normal,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                        textAlign: TextAlign.right,
                      ),
                    ],
                  ),
                ),
              ]
                  : [
                // English layout (LTR)
                _buildUserAvatar(otherUser, themeProvider, context),
                SizedBox(width: 16.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              otherUser.name,
                              style: TextStyle(
                                color: themeProvider.isDarkMode
                                    ? AppColors.darkText
                                    : AppColors.darkBlue,
                                fontSize: 18.sp,
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (hasUnread) ...[
                            _buildUnreadCounter(unreadCount),
                            SizedBox(width: 8.w),
                          ],
                          _buildChatItemMenu(context, appLocalizations),
                          SizedBox(width: 8.w),
                          Text(
                            _formatTime(context, chatRoom.updatedAt, appLocalizations),
                            style: TextStyle(
                              color: themeProvider.isDarkMode
                                  ? AppColors.darkText.withOpacity(0.6)
                                  : Colors.grey.shade600,
                              fontSize: 12.sp,
                              fontWeight: hasUnread ? FontWeight.w600 : FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        isFromMe ? '${appLocalizations.translate('you_prefix')} $lastMessage' : lastMessage,
                        style: TextStyle(
                          color: hasUnread
                              ? (themeProvider.isDarkMode ? AppColors.darkText : AppColors.darkBlue)
                              : (themeProvider.isDarkMode ? AppColors.darkText.withOpacity(0.6) : Colors.grey.shade600),
                          fontSize: 14.sp,
                          fontWeight: hasUnread ? FontWeight.w600 : FontWeight.normal,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildUserAvatar(ChatUser otherUser, AppThemeProvider themeProvider, BuildContext context) {
    final imageProvider = _getProfileImage(otherUser);

    return GestureDetector(
      onTap: () => onProfileTap(otherUser),
      child: Stack(
        children: [
          Container(
            width: 65.r,
            height: 65.r,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.primaryColor.withOpacity(0.3),
                width: 3.w,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 10.r,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipOval(
              child: imageProvider != null
                  ? Image(
                image: imageProvider,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return _buildDefaultAvatar(themeProvider);
                },
              )
                  : _buildDefaultAvatar(themeProvider),
            ),
          ),
          if (otherUser.isOnline)
            Positioned(
              bottom: 2.h,
              right: 2.w,
              child: Container(
                width: 16.r,
                height: 16.r,
                decoration: BoxDecoration(
                  color: Colors.green,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: themeProvider.isDarkMode ? AppColors.darkCard : Colors.white,
                    width: 2.w,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.green.withOpacity(0.5),
                      blurRadius: 4.r,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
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
      child: Icon(
        Icons.person,
        color: themeProvider.isDarkMode ? AppColors.darkText : Colors.white,
        size: 28.sp,
      ),
    );
  }

  Widget _buildUnreadCounter(int count) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: AppColors.primaryColor,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Text(
        count.toString(),
        style: TextStyle(
          color: Colors.white,
          fontSize: 12.sp,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildChatItemMenu(BuildContext context, AppLocalizations appLocalizations) {
    return PopupMenuButton<String>(
      onSelected: (value) => _handleMenuSelection(value, context, appLocalizations),
      itemBuilder: (BuildContext context) => [
        PopupMenuItem<String>(
          value: 'delete',
          child: Row(
            children: [
              Icon(
                Icons.delete_outline_rounded,
                color: Colors.red.shade400,
                size: 20.sp,
              ),
              SizedBox(width: 8.w),
              Text(
                appLocalizations.translate('delete_chat'),
                style: TextStyle(
                  color: Colors.red.shade400,
                  fontWeight: FontWeight.w500,
                  fontSize: 14.sp,
                ),
              ),
            ],
          ),
        ),
      ],
      icon: Container(
        padding: EdgeInsets.all(4.w),
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Icon(
          Icons.more_vert_rounded,
          color: Colors.grey.shade500,
          size: 18.sp,
        ),
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.r)),
      elevation: 4,
      padding: EdgeInsets.zero,
    );
  }

  void _handleMenuSelection(String value, BuildContext context, AppLocalizations appLocalizations) {
    if (value == 'delete') {
      // Delegate deletion handling to the parent widget. The parent
      // (`ChatListScreen`) shows the centralized `DeleteConfirmationDialog`.
      onDelete();
    }
  }

  ImageProvider? _getProfileImage(dynamic user) {
    if (user.profileImageBase64 != null && user.profileImageBase64!.isNotEmpty) {
      try {
        final bytes = base64Decode(user.profileImageBase64!);
        return MemoryImage(bytes);
      } catch (e) {
        print('❌ Error decoding base64 image: $e');
      }
    }
    return null;
  }

  ChatUser _getOtherUser(ChatRoom chatRoom, String currentUserId, BuildContext context, AppLocalizations appLocalizations) {
    try {
      final otherUserId = chatRoom.getOtherUserId(currentUserId);
      final rawUserData = chatRoom.participantData[otherUserId];

      final userData = rawUserData != null
          ? Map<String, dynamic>.from(rawUserData as Map)
          : <String, dynamic>{};

      return ChatUser.fromFirestore(userData, otherUserId);
    } catch (e) {
      print('❌ Error getting other user: $e');
      return ChatUser(
        id: 'unknown',
        name: appLocalizations.translate('unknown_user'),
        email: '',
      );
    }
  }

  String _formatTime(BuildContext context, DateTime dateTime, AppLocalizations appLocalizations) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 0) {
      return appLocalizations.translateWithParams('time_days', {'count': difference.inDays.toString()});
    } else if (difference.inHours > 0) {
      return appLocalizations.translateWithParams('time_hours', {'count': difference.inHours.toString()});
    } else if (difference.inMinutes > 0) {
      return appLocalizations.translateWithParams('time_minutes', {'count': difference.inMinutes.toString()});
    } else {
      return appLocalizations.translate('time_now');
    }
  }
}