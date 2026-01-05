import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/core/localization/app_localizations.dart';
import 'package:swapskill/features/chat/presentation/views/widgets/MessageBubble.dart';
import 'package:swapskill/features/chat/presentation/views/widgets/MessageInputWidget.dart';
import 'package:swapskill/features/chat/presentation/views/widgets/LoadingWidgets.dart';
import 'package:swapskill/features/chat/presentation/views/widgets/UserProfileDialog.dart';
import '../../../../core/providers/theme_provider.dart';
import '../../data/models/ChatRoom.dart';
import '../../data/models/ChatUser.dart';
import '../../data/models/Message.dart';
import '../../data/repositories/ChatRepositoryImp.dart';
import '../cubit/chat_cubit.dart';
import '../cubit/chat_state.dart';

class ChatScreen extends StatelessWidget {
  final ChatRoom chatRoom;

  const ChatScreen({Key? key, required this.chatRoom}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;

    return BlocProvider.value(
      value: BlocProvider.of<ChatCubit>(context),
      child: _ChatScreenContent(
        chatRoom: chatRoom,
        isDarkMode: isDarkMode,
      ),
    );
  }
}

class _ChatScreenContent extends StatefulWidget {
  final ChatRoom chatRoom;
  final bool isDarkMode;

  const _ChatScreenContent({
    required this.chatRoom,
    required this.isDarkMode,
  });

  @override
  _ChatScreenContentState createState() => _ChatScreenContentState();
}

class _ChatScreenContentState extends State<_ChatScreenContent> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FocusNode _focusNode = FocusNode();
  bool _isTyping = false;
  bool _showScrollToBottom = false;
  bool _userScrolled = false;
  double _lastScrollPosition = 0;
  List<Message> _messagesCache = [];

  @override
  void initState() {
    super.initState();

    context.read<ChatCubit>().loadMessages(widget.chatRoom.id);

    _scrollController.addListener(() {
      if (!mounted) return; // avoid setState after dispose

      final maxScroll = _scrollController.position.maxScrollExtent;
      final currentScroll = _scrollController.position.pixels;
      final threshold = 100.0;

      final shouldShow = (maxScroll - currentScroll) > threshold;

      if (shouldShow != _showScrollToBottom) {
        setState(() => _showScrollToBottom = shouldShow);
      }

      if ((currentScroll - _lastScrollPosition).abs() > 10) {
        _userScrolled = true;
      }
      _lastScrollPosition = currentScroll;
      // Removed marking messages as read from scroll listener.
    });

    _messageController.addListener(() {
      final isTyping = _messageController.text.isNotEmpty;
      if (isTyping != _isTyping) {
        if (!mounted) return;
        setState(() {
          _isTyping = isTyping;
        });
      }
    });
  }

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isNotEmpty) {
      context.read<ChatCubit>().sendMessage(widget.chatRoom.id, text);
      _messageController.clear();

      if (!_userScrolled) {
        _scrollToBottom();
      }
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return; // ensure widget still mounted
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        ).then((_) {
          _userScrolled = false;
        });
      }
    });
  }

  ChatUser _getOtherUser() {
    final currentUserId = ChatUser.getCurrentUserId();
    final otherUserId = widget.chatRoom.getOtherUserId(currentUserId);

    if (otherUserId.isEmpty) {
      return ChatUser(
        id: 'unknown',
        name: AppLocalizations.of(context)?.translate('unknown_user') ?? 'Unknown User',
        email: '',
        profileImageBase64: null,
        skillsToTeach: [],
        skillsToLearn: [],
        lastSeen: null,
        isOnline: false,
      );
    }

    final rawUserData = widget.chatRoom.participantData[otherUserId];
    final userData = rawUserData != null
        ? Map<String, dynamic>.from(rawUserData as Map)
        : <String, dynamic>{};

    return ChatUser.fromFirestore(userData, otherUserId);
  }

  ImageProvider? _getProfileImage(dynamic user) {
    if (user.profileImageBase64 != null && user.profileImageBase64!.isNotEmpty) {
      try {
        final bytes = base64Decode(user.profileImageBase64!);
        return MemoryImage(bytes);
      } catch (e) {
        print('❌ [ChatScreen] Error decoding base64 image: $e');
      }
    }
    return null;
  }

  Widget _buildDefaultAvatar() {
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
        color: widget.isDarkMode ? AppColors.darkText : Colors.white,
        size: 28,
      ),
    );
  }

  String _getLocalizedString(String key) {
    final appLocalizations = AppLocalizations.of(context);
    return appLocalizations?.translate(key) ?? key;
  }

  String _getLocalizedStringWithParams(String key, Map<String, String> params) {
    final appLocalizations = AppLocalizations.of(context);
    return appLocalizations?.translateWithParams(key, params) ?? key;
  }

  @override
  Widget build(BuildContext context) {
    final otherUser = _getOtherUser();
    final isRTL = AppLocalizations.of(context)?.isRTL() ?? false;

    return Directionality(
      textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: widget.isDarkMode ? AppColors.darkBackground : Colors.white,
        body: Container(
          decoration: BoxDecoration(
            gradient: widget.isDarkMode
                ? LinearGradient(
              colors: [AppColors.darkSurface, AppColors.darkBackground],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            )
                : LinearGradient(
              colors: [AppColors.primaryColor, AppColors.secondaryColor],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Column(
            children: [
              _buildEnhancedAppBar(otherUser, isRTL),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: widget.isDarkMode ? AppColors.darkCard : Colors.white,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(30),
                    ),
                  ),
                  child: BlocConsumer<ChatCubit, ChatState>(
                    listener: (context, state) {
                      if (state is MessagesLoaded && state.roomId == widget.chatRoom.id) {
                        if (!mounted) return;
                        setState(() {
                          _messagesCache = state.messages;
                        });

                        // Mark messages as read when messages are loaded and the chat screen is active
                        ChatRepository().markMessagesAsRead(widget.chatRoom.id);

                        if (!_userScrolled) {
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            if (!mounted) return;
                            _scrollToBottom();
                          });
                        }
                      }
                    },
                    builder: (context, state) {
                      if (state is ChatLoading && _messagesCache.isEmpty) {
                        return ChatScreenLoadingState();
                      }

                      return _buildMessageContent(_messagesCache, otherUser, isRTL);
                    },
                  ),
                ),
              ),
              MessageInputWidget(
                roomId: widget.chatRoom.id,
                controller: _messageController,
                focusNode: _focusNode,
                isTyping: _isTyping,
                userScrolled: _userScrolled,
                onSend: _sendMessage,
                onScrollToBottom: _scrollToBottom,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMessageContent(List<Message> messages, ChatUser otherUser, bool isRTL) {
    return Stack(
      children: [
        Positioned.fill(
          child: _buildEnhancedMessageList(messages, otherUser, isRTL),
        ),
        if (_showScrollToBottom && messages.isNotEmpty)
          Positioned(
            bottom: 20,
            right: isRTL ? null : 20,
            left: isRTL ? 20 : null,
            child: _buildScrollToBottomButton(),
          ),
      ],
    );
  }

  Widget _buildEnhancedAppBar(ChatUser otherUser, bool isRTL) {
    final imageProvider = _getProfileImage(otherUser);

    return Container(
      decoration: BoxDecoration(
        gradient: widget.isDarkMode
            ? LinearGradient(
          colors: [AppColors.darkSurface, AppColors.darkBackground],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        )
            : LinearGradient(
          colors: [AppColors.primaryColor, AppColors.secondaryColor],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(30),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Row(
            children: [
              if (!isRTL) ...[
                _buildBackButton(),
                const SizedBox(width: 12),
              ],
              GestureDetector(
                onTap: () => _showEnhancedUserProfile(otherUser),
                child: Stack(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.primaryColor.withOpacity(0.3),
                          width: 3,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.2),
                            blurRadius: 10,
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
                            return _buildDefaultAvatar();
                          },
                        )
                            : _buildDefaultAvatar(),
                      ),
                    ),
                    if (otherUser.isOnline)
                      Positioned(
                        bottom: 2,
                        right: 2,
                        child: Container(
                          width: 14,
                          height: 14,
                          decoration: BoxDecoration(
                            color: Colors.green,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: widget.isDarkMode ? AppColors.darkCard : Colors.white,
                              width: 2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.green.withOpacity(0.5),
                                blurRadius: 4,
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 12),

              Expanded(
                child: GestureDetector(
                  onTap: () => _showEnhancedUserProfile(otherUser),
                  child: Column(
                    crossAxisAlignment: isRTL ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                    children: [
                      Text(
                        otherUser.name,
                        style: TextStyle(
                          color: widget.isDarkMode ? AppColors.darkText : Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _getUserStatusText(otherUser),
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              if (isRTL) ...[
                _buildVoiceCallButton(),
                const SizedBox(width: 12),
                _buildBackButton(),
              ] else ...[
                _buildVoiceCallButton(),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBackButton() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white.withOpacity(0.3)),
      ),
      child: IconButton(
        icon: Icon(
          Icons.arrow_back_rounded,
          color: widget.isDarkMode ? AppColors.darkText : Colors.white,
        ),
        onPressed: () => Navigator.pop(context),
      ),
    );
  }

  Widget _buildVoiceCallButton() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white.withOpacity(0.3)),
      ),
      child: IconButton(
        icon: Icon(
          Icons.phone_rounded,
          color: widget.isDarkMode ? AppColors.darkText : Colors.white,
          size: 20,
        ),
        onPressed: () => _startVoiceCall(_getOtherUser()),
      ),
    );
  }

  String _getUserStatusText(ChatUser user) {
    if (user.isOnline) return _getLocalizedString('online');
    if (user.lastSeen != null) {
      final now = DateTime.now();
      final difference = now.difference(user.lastSeen!);

      if (difference.inSeconds < 60) return _getLocalizedString('just_now');
      if (difference.inMinutes < 60) return '${difference.inMinutes}m ${_getLocalizedString('ago')}';
      if (difference.inHours < 24) return '${difference.inHours}h ${_getLocalizedString('ago')}';
      if (difference.inDays < 7) return '${difference.inDays}d ${_getLocalizedString('ago')}';
      return '${(difference.inDays / 30).floor()}mo ${_getLocalizedString('ago')}';
    }
    return _getLocalizedString('offline');
  }

  Widget _buildEnhancedMessageList(List<Message> messages, ChatUser otherUser, bool isRTL) {
    if (messages.isEmpty) {
      return _buildEnhancedEmptyState(otherUser, isRTL);
    }

    return ListView.builder(
      controller: _scrollController,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        final message = messages[index];

        final showDateSeparator = index == 0 ||
            _isDifferentDay(
              messages[index].timestamp,
              messages[index - 1].timestamp,
            );

        return Column(
          children: [
            if (showDateSeparator)
              Container(
                margin: const EdgeInsets.symmetric(vertical: 20),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Text(
                  _formatDate(message.timestamp),
                  style: const TextStyle(
                    color: AppColors.primaryColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

            MessageBubble(
              message: message,
              currentUserId: ChatUser.getCurrentUserId(),
            )
                .animate()
                .fadeIn(duration: 300.ms)
                .slideX(
              begin: message.senderId == ChatUser.getCurrentUserId() ? 0.1 : -0.1,
              curve: Curves.easeOutCubic,
            ),
          ],
        );
      },
    );
  }

  Widget _buildEnhancedEmptyState(ChatUser otherUser, bool isRTL) {
    return SingleChildScrollView(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: isRTL ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: AppColors.primaryColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.primaryColor.withOpacity(0.2), width: 2),
                ),
                child: Icon(
                  Icons.chat_bubble_outline_rounded,
                  color: AppColors.primaryColor,
                  size: 50,
                ),
              ).animate().scale(duration: 800.ms),
              const SizedBox(height: 30),
              Text(
                _getLocalizedString('start_conversation'),
                style: TextStyle(
                  color: widget.isDarkMode ? AppColors.darkText : AppColors.darkBlue,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
                textAlign: isRTL ? TextAlign.right : TextAlign.left,
              ),
              const SizedBox(height: 12),
              Text(
                _getLocalizedStringWithParams('send_first_message', {'name': otherUser.name}),
                style: TextStyle(
                  color: widget.isDarkMode ? AppColors.darkText.withOpacity(0.6) : Colors.grey.shade600,
                  fontSize: 16,
                  height: 1.5,
                ),
                textAlign: isRTL ? TextAlign.right : TextAlign.left,
              ),
              const SizedBox(height: 30),
              if (otherUser.skillsToTeach.isNotEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: widget.isDarkMode ? AppColors.darkSurface : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: isRTL ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                    children: [
                      Text(
                        _getLocalizedStringWithParams('can_teach', {'name': otherUser.name}),
                        style: TextStyle(
                          color: widget.isDarkMode ? AppColors.darkText : AppColors.darkBlue,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        alignment: isRTL ? WrapAlignment.end : WrapAlignment.start,
                        spacing: 10,
                        runSpacing: 8,
                        children: otherUser.skillsToTeach.take(4).map((skill) {
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [AppColors.primaryColor, AppColors.secondaryColor],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(15),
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
                  ),
                ).animate().slideY(
                  begin: 0.5,
                  duration: 500.ms,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildScrollToBottomButton() {
    return FloatingActionButton(
      mini: true,
      backgroundColor: AppColors.primaryColor,
      onPressed: _scrollToBottom,
      child: const Icon(Icons.arrow_downward, color: Colors.white),
    );
  }

  void _showEnhancedUserProfile(ChatUser user) {
    showDialog(
      context: context,
      builder: (context) => UserProfileDialog(
        user: user,
        onMessage: (user) {
          Navigator.pop(context);
          // Handle message action
        },
        profileImage: _getProfileImage(user),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    final messageDate = DateTime(date.year, date.month, date.day);

    if (messageDate == today) return _getLocalizedString('today');
    if (messageDate == yesterday) return _getLocalizedString('yesterday');

    return '${date.day}/${date.month}/${date.year}';
  }

  bool _isDifferentDay(DateTime date1, DateTime date2) {
    return date1.year != date2.year || date1.month != date2.month || date1.day != date2.day;
  }

  void _startVoiceCall(ChatUser user) {
    print('Starting voice call with ${user.name}');
  }

  @override
  void dispose() {
    // Ensure messages are marked as read when leaving the chat screen so counters get cleared
    try {
      ChatRepository().markMessagesAsRead(widget.chatRoom.id);
    } catch (_) {}

    _messageController.dispose();
    _scrollController.dispose();
    _focusNode.dispose();
    super.dispose();
  }
}