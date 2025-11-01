import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/core/constants/styles.dart';
import '../cubit/chat_cubit.dart';
import '../models/chat_room.dart';
import '../models/message.dart';
import '../models/chat_user.dart';
import '../widgets/message_bubble.dart';

class ChatScreen extends StatefulWidget {
  final ChatRoom chatRoom;

  const ChatScreen({Key? key, required this.chatRoom}) : super(key: key);

  @override
  _ChatScreenState createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    context.read<ChatCubit>().loadMessages(widget.chatRoom.id);

    // Auto-scroll when keyboard appears
    _focusNode.addListener(() {
      if (_focusNode.hasFocus) {
        _scrollToBottom();
      }
    });
  }

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isNotEmpty) {
      context.read<ChatCubit>().sendMessage(widget.chatRoom.id, text);
      _messageController.clear();
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: 300.ms,
          curve: Curves.easeOut,
        );
      }
    });
  }

  ChatUser _getOtherUser() {
    final currentUserId = ChatUser.getCurrentUserId();
    final otherUserId = widget.chatRoom.getOtherUserId(currentUserId);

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

    final userData = widget.chatRoom.participantData[otherUserId] ?? {};
    return ChatUser.fromFirestore(userData, otherUserId);
  }

  @override
  Widget build(BuildContext context) {
    final otherUser = _getOtherUser();

    return Scaffold(
      backgroundColor: AppColors.lightGrey,
      appBar: AppBar(
        title: Row(
          children: [
            // User Avatar
            Container(
              width: 40,
              height: 40,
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
                size: 20,
              )
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    otherUser.name,
                    style: AppStyles.bodyMedium.copyWith(
                      color: AppColors.white,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    otherUser.statusText,
                    style: AppStyles.bodySmall.copyWith(
                      color: AppColors.white.withOpacity(0.8),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.primaryColor,
        foregroundColor: AppColors.white,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(20),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: () {
              // Show user profile or chat options
              _showUserProfile(context, otherUser);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Container(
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
                  child: BlocBuilder<ChatCubit, ChatState>(
                    builder: (context, state) {
                      List<Message> messages = [];

                      if (state is MessagesLoaded &&
                          state.roomId == widget.chatRoom.id) {
                        messages = state.messages;

                        // Scroll to bottom when new messages arrive
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          _scrollToBottom();
                        });
                      }

                      if (messages.isEmpty) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.chat_bubble_outline,
                                size: 64,
                                color: AppColors.grey.withOpacity(0.5),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Start the conversation!',
                                style: AppStyles.titleMedium.copyWith(
                                  color: AppColors.darkBlue,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Send the first message to ${otherUser.name}',
                                style: AppStyles.bodyMedium.copyWith(
                                  color: AppColors.grey,
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      return ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.all(16),
                        itemCount: messages.length,
                        itemBuilder: (context, index) {
                          final message = messages[index];
                          return MessageBubble(
                            message: message,
                            currentUserId: ChatUser.getCurrentUserId(),
                          ).animate().fadeIn(duration: 200.ms);
                        },
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
          _buildMessageInput(),
        ],
      ),
    );
  }

  Widget _buildMessageInput() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        boxShadow: [
          BoxShadow(
            offset: const Offset(0, -2),
            blurRadius: 8,
            color: Colors.black.withOpacity(0.1),
          ),
        ],
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      child: Row(
        children: [
          // Emoji/Attachment button
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primaryColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: IconButton(
              icon: Icon(
                Icons.add,
                color: AppColors.primaryColor,
                size: 20,
              ),
              onPressed: () {
                // Show attachment options
                _showAttachmentOptions();
              },
            ),
          ),
          const SizedBox(width: 12),

          // Message input field
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.lightGrey,
                borderRadius: BorderRadius.circular(25),
              ),
              child: TextField(
                controller: _messageController,
                focusNode: _focusNode,
                decoration: InputDecoration(
                  hintText: 'Type a message...',
                  hintStyle: AppStyles.bodyMedium.copyWith(
                    color: AppColors.grey,
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
                style: AppStyles.bodyMedium.copyWith(
                  color: AppColors.darkBlue,
                ),
                maxLines: null,
                onSubmitted: (_) => _sendMessage(),
              ),
            ),
          ),
          const SizedBox(width: 12),

          // Send button
          BlocBuilder<ChatCubit, ChatState>(
            builder: (context, state) {
              final isSending = state is MessageSending;
              return Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.primaryColor,
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: isSending
                      ? SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                          AppColors.white),
                    ),
                  )
                      : Icon(
                    Icons.send,
                    color: AppColors.white,
                    size: 20,
                  ),
                  onPressed: isSending ? null : _sendMessage,
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  void _showAttachmentOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(20),
            ),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.primaryColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.photo,
                    color: AppColors.primaryColor,
                  ),
                ),
                title: Text(
                  'Photo & Video',
                  style: AppStyles.bodyMedium.copyWith(
                    color: AppColors.darkBlue,
                  ),
                ),
                onTap: () {
                  Navigator.pop(context);
                  // Implement photo/video picker
                },
              ),
              ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.primaryColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.attach_file,
                    color: AppColors.primaryColor,
                  ),
                ),
                title: Text(
                  'Document',
                  style: AppStyles.bodyMedium.copyWith(
                    color: AppColors.darkBlue,
                  ),
                ),
                onTap: () {
                  Navigator.pop(context);
                  // Implement document picker
                },
              ),
              ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.primaryColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.location_on,
                    color: AppColors.primaryColor,
                  ),
                ),
                title: Text(
                  'Location',
                  style: AppStyles.bodyMedium.copyWith(
                    color: AppColors.darkBlue,
                  ),
                ),
                onTap: () {
                  Navigator.pop(context);
                  // Implement location sharing
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _showUserProfile(BuildContext context, ChatUser user) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // User Avatar
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.primaryColor,
                    image: user.photoUrl != null
                        ? DecorationImage(
                      image: NetworkImage(user.photoUrl!),
                      fit: BoxFit.cover,
                    )
                        : null,
                  ),
                  child: user.photoUrl == null
                      ? Icon(
                    Icons.person,
                    color: AppColors.white,
                    size: 40,
                  )
                      : null,
                ),
                const SizedBox(height: 16),

                // User Name
                Text(
                  user.name,
                  style: AppStyles.titleMedium.copyWith(
                    color: AppColors.darkBlue,
                  ),
                ),
                const SizedBox(height: 8),

                // Status
                Text(
                  user.statusText,
                  style: AppStyles.bodySmall.copyWith(
                    color: AppColors.grey,
                  ),
                ),
                const SizedBox(height: 16),

                // Skills
                if (user.skillsToTeach.isNotEmpty || user.skillsToLearn.isNotEmpty)
                  Column(
                    children: [
                      Text(
                        user.displaySkills,
                        style: AppStyles.bodyMedium.copyWith(
                          color: AppColors.darkBlue,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),

                // Close button
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: AppStyles.elevatedButtonStyle(AppColors.primaryColor),
                  child: Text(
                    'Close',
                    style: AppStyles.bodyMedium.copyWith(
                      color: AppColors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }
}