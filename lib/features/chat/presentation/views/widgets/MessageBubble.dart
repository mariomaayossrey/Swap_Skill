import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/core/constants/styles.dart';
import 'package:swapskill/core/localization/app_localizations.dart';
import 'package:swapskill/core/providers/locale_provider.dart';
import '../../../data/models/Message.dart';

class MessageBubble extends StatelessWidget {
  final Message message;
  final String currentUserId;

  const MessageBubble({
    Key? key,
    required this.message,
    required this.currentUserId,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final appLocalizations = AppLocalizations.of(context);
    final localeProvider = Provider.of<LocaleProvider>(context);

    final isMe = message.senderId == currentUserId;
    final isRTL = localeProvider.locale.languageCode == 'ar';

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: isMe
            ? (isRTL ? MainAxisAlignment.start : MainAxisAlignment.end)
            : (isRTL ? MainAxisAlignment.end : MainAxisAlignment.start),
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isMe && !isRTL) ...[
            _buildAvatar(false),
            const SizedBox(width: 8),
          ],
          if (isMe && isRTL) ...[
            _buildAvatar(true),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isMe ? AppColors.primaryColor : AppColors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: isMe
                    ? (isRTL ? CrossAxisAlignment.start : CrossAxisAlignment.end)
                    : (isRTL ? CrossAxisAlignment.end : CrossAxisAlignment.start),
                children: [
                  Text(
                    message.text,
                    style: AppStyles.bodyMedium.copyWith(
                      color: isMe ? AppColors.white : AppColors.darkBlue,
                    ),
                    textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatTime(message.timestamp),
                    style: AppStyles.caption.copyWith(
                      color: isMe ? AppColors.white.withOpacity(0.7) : AppColors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (isMe && !isRTL) ...[
            const SizedBox(width: 8),
            _buildAvatar(true),
          ],
          if (!isMe && isRTL) ...[
            const SizedBox(width: 8),
            _buildAvatar(false),
          ],
        ],
      ),
    );
  }

  Widget _buildAvatar(bool isMe) {
    return Column(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isMe ? AppColors.secondaryColor : AppColors.primaryColor,
          ),
          child: Icon(
            Icons.person,
            size: 16,
            color: AppColors.white,
          ),
        ),
        if (isMe && message.isRead) ...[
          const SizedBox(height: 2),
          Icon(
            Icons.done_all,
            size: 12,
            color: AppColors.primaryColor,
          ),
        ],
      ],
    );
  }

  String _formatTime(DateTime dateTime) {
    int hour = dateTime.hour % 12;
    hour = hour == 0 ? 12 : hour;
    final minute = dateTime.minute.toString().padLeft(2, '0');
    final period = dateTime.hour >= 12 ? 'PM' : 'AM';

    return '$hour:$minute $period';
  }

}

