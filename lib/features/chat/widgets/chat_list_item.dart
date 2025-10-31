import 'package:flutter/material.dart';
import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/core/constants/styles.dart';
import '../models/chat_room.dart';
import '../models/chat_user.dart';

class ChatListItem extends StatelessWidget {
  final ChatRoom chatRoom;
  final VoidCallback onTap;

  const ChatListItem({
    Key? key,
    required this.chatRoom,
    required this.onTap,
  }) : super(key: key);

  ChatUser _getOtherUser() {
    final currentUserId = ChatUser.getCurrentUserId();
    final otherUserId = chatRoom.getOtherUserId(currentUserId);

    if (otherUserId.isEmpty) {
      // Return a default user if other user ID is not found
      return ChatUser(
        id: 'unknown',
        name: 'Unknown User',
        email: '',
        photoUrl: null,
        skillsToTeach: [],
        skillsToLearn: [],
        city: null,
        lastSeen: null,
        isOnline: false,
      );
    }

    final userData = chatRoom.participantData[otherUserId] ?? {};
    return ChatUser.fromFirestore(userData, otherUserId);
  }

  String _getLastMessageText() {
    final lastMessage = chatRoom.lastMessage;
    if (lastMessage == null) return 'Start a conversation';

    final currentUserId = ChatUser.getCurrentUserId();
    final isFromMe = lastMessage['senderId'] == currentUserId;
    final prefix = isFromMe ? 'You: ' : '';
    return '$prefix${lastMessage['text'] ?? ''}';
  }

  bool _hasUnreadMessages() {
    // You can implement unread message logic here
    // For now, we'll assume no unread messages
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final otherUser = _getOtherUser();
    final hasUnread = _hasUnreadMessages();

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.all(16),
          leading: Stack(
            children: [
              // User Avatar
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.primaryColor,
                  image: otherUser.photoUrl != null
                      ? DecorationImage(
                    image: NetworkImage(otherUser.photoUrl!),
                    fit: BoxFit.cover,
                  )
                      : null,
                ),
                child: otherUser.photoUrl == null
                    ? Icon(
                  Icons.person,
                  color: AppColors.white,
                  size: 24,
                )
                    : null,
              ),
              // Online status indicator
              if (otherUser.isOnline)
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: Colors.green,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.white,
                        width: 2,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          title: Row(
            children: [
              Expanded(
                child: Text(
                  otherUser.name,
                  style: AppStyles.bodyMedium.copyWith(
                    color: AppColors.darkBlue,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (hasUnread)
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.primaryColor,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 4),
              Text(
                _getLastMessageText(),
                style: AppStyles.bodySmall.copyWith(
                  color: AppColors.grey,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
              if (otherUser.city != null && otherUser.city!.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  '📍 ${otherUser.city!}',
                  style: AppStyles.caption.copyWith(
                    color: AppColors.grey,
                  ),
                ),
              ],
            ],
          ),
          trailing: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _formatTime(chatRoom.updatedAt),
                style: AppStyles.caption.copyWith(
                  color: AppColors.grey,
                ),
              ),
              if (otherUser.skillsToTeach.isNotEmpty) ...[
                const SizedBox(height: 2),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColors.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    otherUser.skillsToTeach.first,
                    style: AppStyles.caption.copyWith(
                      color: AppColors.primaryColor,
                    ),
                  ),
                ),
              ],
            ],
          ),
          onTap: onTap,
        ),
      ),
    );
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 0) {
      return '${difference.inDays}d';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m';
    } else {
      return 'now';
    }
  }
}