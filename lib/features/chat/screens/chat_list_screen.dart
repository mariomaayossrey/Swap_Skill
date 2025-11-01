import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/core/constants/styles.dart';
import '../cubit/chat_cubit.dart';
import '../models/chat_room.dart';
import '../models/chat_user.dart';
import '../repository/chat_repository.dart';
import 'chat_screen.dart';

class ChatListScreen extends StatelessWidget {
  const ChatListScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightGrey,
      appBar: AppBar(
        title: Text(
          'Messages',
          style: AppStyles.titleMedium.copyWith(
            color: AppColors.white,
          ),
        ),
        backgroundColor: AppColors.primaryColor,
        foregroundColor: AppColors.white,
        elevation: 0,
        centerTitle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(20),
          ),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.primaryColor, AppColors.secondaryColor],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(30),
          ),
          child: Container(
            color: AppColors.lightGrey,
            child: BlocConsumer<ChatCubit, ChatState>(
              listener: (context, state) {
                if (state is ChatError) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        state.message,
                        style: AppStyles.bodyMedium,
                      ),
                      backgroundColor: Colors.red,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                  );
                }
              },
              builder: (context, state) {
                if (state is ChatLoading) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                              AppColors.primaryColor),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Loading conversations...',
                          style: AppStyles.bodyMedium.copyWith(
                            color: AppColors.darkBlue,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                if (state is ChatRoomsLoaded) {
                  final chatRooms = state.chatRooms;

                  if (chatRooms.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.chat_bubble_outline,
                            size: 80,
                            color: AppColors.grey.withOpacity(0.5),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No messages yet',
                            style: AppStyles.titleMedium.copyWith(
                              color: AppColors.darkBlue,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 40),
                            child: Text(
                              'Start a conversation with someone you match with!',
                              style: AppStyles.bodyMedium.copyWith(
                                color: AppColors.grey,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: chatRooms.length,
                    itemBuilder: (context, index) {
                      final chatRoom = chatRooms[index];
                      return _buildChatListItem(context, chatRoom);
                    },
                  );
                }

                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.chat,
                        size: 64,
                        color: AppColors.primaryColor.withOpacity(0.5),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Your conversations will appear here',
                        style: AppStyles.bodyMedium.copyWith(
                          color: AppColors.darkBlue,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          context.read<ChatCubit>().loadChatRooms();
                        },
                        style: AppStyles.elevatedButtonStyle(AppColors.primaryColor),
                        child: Text(
                          'Load Conversations',
                          style: AppStyles.bodyMedium.copyWith(
                            color: AppColors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildChatListItem(BuildContext context, ChatRoom chatRoom) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.all(16),
          leading: _buildUserAvatar(chatRoom),
          title: _buildUserName(chatRoom),
          subtitle: _buildLastMessage(chatRoom),
          trailing: _buildTrailingInfo(chatRoom),
          onTap: () {
            _navigateToChatScreen(context, chatRoom);
          },
        ),
      ),
    ).animate().fadeIn(duration: 200.ms).slideY(begin: 0.1, duration: 300.ms);
  }

  Widget _buildUserAvatar(ChatRoom chatRoom) {
    final otherUser = _getOtherUser(chatRoom);
    return Stack(
      children: [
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
    );
  }

  Widget _buildUserName(ChatRoom chatRoom) {
    final otherUser = _getOtherUser(chatRoom);
    return Row(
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
        if (_hasUnreadMessages(chatRoom))
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: AppColors.primaryColor,
              shape: BoxShape.circle,
            ),
          ),
      ],
    );
  }

  Widget _buildLastMessage(ChatRoom chatRoom) {
    final otherUser = _getOtherUser(chatRoom);
    final lastMessage = _getLastMessageText(chatRoom);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 4),
        Text(
          lastMessage,
          style: AppStyles.bodySmall.copyWith(
            color: AppColors.grey,
          ),
          overflow: TextOverflow.ellipsis,
          maxLines: 1,
        ),
        if (otherUser.city != null) ...[
          const SizedBox(height: 2),
          Text(
            '📍 ${otherUser.city!}',
            style: AppStyles.caption.copyWith(
              color: AppColors.grey,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildTrailingInfo(ChatRoom chatRoom) {
    final otherUser = _getOtherUser(chatRoom);
    return Column(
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
    );
  }

  void _navigateToChatScreen(BuildContext context, ChatRoom chatRoom) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BlocProvider<ChatCubit>(
          create: (context) => ChatCubit(ChatRepository()),
          child: ChatScreen(chatRoom: chatRoom),
        ),
      ),
    ).then((_) {
      // Refresh chat list when returning
      context.read<ChatCubit>().loadChatRooms();
    });
  }

  // Helper methods
  ChatUser _getOtherUser(ChatRoom chatRoom) {
    final otherUserId = chatRoom.getOtherUserId(
        'current_user_id' // Replace with actual current user ID
    );
    final userData = chatRoom.participantData[otherUserId] ?? {};
    return ChatUser.fromFirestore(userData, otherUserId);
  }

  String _getLastMessageText(ChatRoom chatRoom) {
    final lastMessage = chatRoom.lastMessage;
    if (lastMessage == null) return 'Start a conversation';

    final isFromMe = lastMessage['senderId'] == 'current_user_id'; // Replace with actual current user ID
    final prefix = isFromMe ? 'You: ' : '';
    return '$prefix${lastMessage['text']}';
  }

  bool _hasUnreadMessages(ChatRoom chatRoom) {
    // You can implement unread message logic here
    // For now, we'll assume no unread messages
    return false;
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