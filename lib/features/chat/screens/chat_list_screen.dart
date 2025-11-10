import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/core/constants/styles.dart';
import 'package:swapskill/features/auth/cubit/auth_cubit.dart';
import '../../../core/providers/theme_provider.dart';
import '../../auth/cubit/auth_state.dart';
import '../cubit/chat_cubit.dart';
import '../models/chat_room.dart';
import '../models/chat_user.dart';
import '../repository/chat_repository.dart';
import 'chat_screen.dart';

class ChatListScreen extends StatefulWidget {
  const ChatListScreen({Key? key}) : super(key: key);

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  String? currentUserId;
  final ScrollController _scrollController = ScrollController();
  double _scrollOffset = 0.0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _initializeUser();
  }

  void _onScroll() {
    setState(() {
      _scrollOffset = _scrollController.offset;
    });
  }

  void _initializeUser() {
    final authState = context.read<AuthCubit>().state;
    if (authState is AuthAuthenticated) {
      currentUserId = authState.user.id;
      context.read<ChatCubit>().loadChatRooms(currentUserId!);
    }
  }

  Widget _buildEnhancedLoadingState() {
    final themeProvider = Provider.of<AppThemeProvider>(context);

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: themeProvider.isDarkMode
              ? LinearGradient(
            colors: [AppColors.darkSurface, AppColors.darkBackground],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          )
              : const LinearGradient(
            colors: [AppColors.primaryColor, AppColors.secondaryColor],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  gradient: themeProvider.isDarkMode
                      ? const LinearGradient(
                    colors: [AppColors.darkCard, AppColors.darkSurface],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                      : const LinearGradient(
                    colors: [Colors.white, Color(0xFFE3F2FD)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: (themeProvider.isDarkMode ? Colors.white.withOpacity(0.1) : Colors.white.withOpacity(0.3)),
                      blurRadius: 15,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Icon(
                  Icons.chat_rounded,
                  color: themeProvider.isDarkMode ? AppColors.darkText : AppColors.primaryColor,
                  size: 40,
                ),
              ).animate(
                onPlay: (controller) => controller.repeat(reverse: true),
              ).scale(duration: 1500.ms, curve: Curves.elasticOut),
              const SizedBox(height: 30),
              Text(
                'Loading Your Conversations',
                style: TextStyle(
                  color: themeProvider.isDarkMode ? AppColors.darkText : Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 15),
              SizedBox(
                width: 200,
                child: LinearProgressIndicator(
                  backgroundColor: (themeProvider.isDarkMode ? AppColors.darkText.withOpacity(0.2) : Colors.white.withOpacity(0.2)),
                  valueColor: AlwaysStoppedAnimation<Color>(
                      themeProvider.isDarkMode ? AppColors.darkText.withOpacity(0.8) : Colors.white.withOpacity(0.8)
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEnhancedErrorState(String message) {
    final themeProvider = Provider.of<AppThemeProvider>(context);

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: themeProvider.isDarkMode
              ? LinearGradient(
            colors: [AppColors.darkSurface, AppColors.darkBackground],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          )
              : const LinearGradient(
            colors: [AppColors.primaryColor, AppColors.secondaryColor],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: (themeProvider.isDarkMode ? AppColors.darkText.withOpacity(0.1) : Colors.white.withOpacity(0.1)),
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: (themeProvider.isDarkMode ? AppColors.darkText.withOpacity(0.2) : Colors.white.withOpacity(0.2)),
                        width: 2
                    ),
                  ),
                  child: Icon(
                    Icons.error_outline_rounded,
                    color: themeProvider.isDarkMode ? AppColors.darkText : Colors.white,
                    size: 50,
                  ),
                ).animate().shake(duration: 600.ms),
                const SizedBox(height: 30),
                Text(
                  'Connection Issue',
                  style: TextStyle(
                    color: themeProvider.isDarkMode ? AppColors.darkText : Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 15),
                Text(
                  message,
                  style: TextStyle(
                    color: themeProvider.isDarkMode ? AppColors.darkText.withOpacity(0.7) : Colors.white70,
                    fontSize: 16,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 30),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton(
                      onPressed: () {
                        if (currentUserId != null) {
                          context.read<ChatCubit>().loadChatRooms(currentUserId!);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: themeProvider.isDarkMode ? AppColors.darkCard : Colors.white,
                        foregroundColor: themeProvider.isDarkMode ? AppColors.darkText : AppColors.primaryColor,
                        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        elevation: 5,
                      ),
                      child: const Text(
                        'Try Again',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEnhancedHeader() {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final parallaxOffset = _scrollOffset * 0.5;

    return Transform.translate(
      offset: Offset(0, parallaxOffset * 0.3),
      child: Container(
        decoration: BoxDecoration(
          gradient: themeProvider.isDarkMode
              ? LinearGradient(
            colors: [AppColors.darkSurface.withOpacity(0.9), AppColors.darkBackground.withOpacity(0.7)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          )
              : LinearGradient(
            colors: [AppColors.primaryColor.withOpacity(0.9), AppColors.secondaryColor.withOpacity(0.7)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: const BorderRadius.vertical(
            bottom: Radius.circular(30),
          ),
          boxShadow: [
            BoxShadow(
              color: (themeProvider.isDarkMode ? AppColors.darkSurface.withOpacity(0.3) : AppColors.primaryColor.withOpacity(0.3)),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Messages',
                      style: TextStyle(
                        color: themeProvider.isDarkMode ? AppColors.darkText : Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        shadows: [
                          Shadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                    ).animate().fadeIn(duration: 500.ms),
                    Container(
                      decoration: BoxDecoration(
                        color: (themeProvider.isDarkMode ? AppColors.darkText.withOpacity(0.2) : Colors.white.withOpacity(0.2)),
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(
                            color: (themeProvider.isDarkMode ? AppColors.darkText.withOpacity(0.3) : Colors.white.withOpacity(0.3))
                        ),
                      ),
                      child: IconButton(
                        icon: Icon(Icons.search_rounded, color: themeProvider.isDarkMode ? AppColors.darkText : Colors.white),
                        tooltip: 'Search messages',
                        onPressed: _searchChats,
                      ),
                    ).animate().scale(duration: 600.ms),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  'Your Conversations',
                  style: TextStyle(
                    color: themeProvider.isDarkMode ? AppColors.darkText.withOpacity(0.9) : Colors.white.withOpacity(0.9),
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ).animate().slideX(begin: -0.5, duration: 400.ms).fadeIn(),
                const SizedBox(height: 8),
                Text(
                  'Connect and collaborate with your network',
                  style: TextStyle(
                    color: themeProvider.isDarkMode ? AppColors.darkText.withOpacity(0.7) : Colors.white.withOpacity(0.7),
                    fontSize: 14,
                  ),
                ).animate().slideX(begin: -0.5, duration: 500.ms).fadeIn(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEnhancedEmptyState() {
    final themeProvider = Provider.of<AppThemeProvider>(context);

    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: themeProvider.isDarkMode
            ? LinearGradient(
          colors: [AppColors.darkSurface, AppColors.darkBackground],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        )
            : const LinearGradient(
          colors: [AppColors.primaryColor, AppColors.secondaryColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  color: (themeProvider.isDarkMode ? AppColors.darkText.withOpacity(0.1) : Colors.white.withOpacity(0.1)),
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: (themeProvider.isDarkMode ? AppColors.darkText.withOpacity(0.2) : Colors.white.withOpacity(0.2)),
                      width: 2
                  ),
                ),
                child: Icon(
                  Icons.forum_outlined,
                  color: themeProvider.isDarkMode ? AppColors.darkText : Colors.white,
                  size: 60,
                ),
              ).animate().scale(duration: 800.ms),
              const SizedBox(height: 30),
              Text(
                'No Messages Yet',
                style: TextStyle(
                  color: themeProvider.isDarkMode ? AppColors.darkText : Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 15),
              Text(
                'Start meaningful conversations with people\nyou connect with! Your chat history will appear here.',
                style: TextStyle(
                  color: themeProvider.isDarkMode ? AppColors.darkText.withOpacity(0.7) : Colors.white70,
                  fontSize: 16,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: _findMatches,
                style: ElevatedButton.styleFrom(
                  backgroundColor: themeProvider.isDarkMode ? AppColors.darkCard : Colors.white,
                  foregroundColor: themeProvider.isDarkMode ? AppColors.darkText : AppColors.primaryColor,
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  elevation: 5,
                ),
                child: const Text(
                  'Explore People',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);

    return Scaffold(
      backgroundColor: themeProvider.isDarkMode ? AppColors.darkBackground : Colors.white,
      body: Container(
        decoration: BoxDecoration(
          gradient: themeProvider.isDarkMode
              ? LinearGradient(
            colors: [AppColors.darkSurface, AppColors.darkBackground],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: const [0.0, 0.8],
          )
              : const LinearGradient(
            colors: [AppColors.primaryColor, AppColors.secondaryColor],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: [0.0, 0.8],
          ),
        ),
        child: BlocConsumer<ChatCubit, ChatState>(
          listener: (context, state) {
            if (state is ChatError) {
              _showEnhancedErrorSnackBar(context, state.message);
            }
          },
          builder: (context, state) {
            if (state is ChatLoading) {
              return _buildEnhancedLoadingState();
            }

            if (state is ChatError) {
              return _buildEnhancedErrorState(state.message);
            }

            return CustomScrollView(
              controller: _scrollController,
              slivers: [
                // Enhanced Header with Parallax
                SliverAppBar(
                  expandedHeight: 180,
                  floating: false,
                  pinned: true,
                  flexibleSpace: FlexibleSpaceBar(
                    collapseMode: CollapseMode.pin,
                    background: _buildEnhancedHeader(),
                  ),
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                ),

                // Chat List
                if (state is ChatRoomsLoaded)
                  _buildEnhancedChatList(state.chatRooms)
                else
                  const SliverToBoxAdapter(child: SizedBox.shrink()),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildEnhancedChatList(List<ChatRoom> chatRooms) {
    if (chatRooms.isEmpty) {
      return SliverFillRemaining(
        child: _buildEnhancedEmptyState(),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
              (context, index) {
            final chatRoom = chatRooms[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: _buildEnhancedChatListItem(context, chatRoom, currentUserId ?? ''),
            ).animate().scale(
              delay: (index * 100).ms,
              duration: 500.ms,
            );
          },
          childCount: chatRooms.length,
        ),
      ),
    );
  }

  Widget _buildEnhancedChatListItem(BuildContext context, ChatRoom chatRoom, String currentUserId) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final otherUser = _getOtherUser(chatRoom, currentUserId);
    final lastMessage = chatRoom.lastMessage?['text'] ?? 'Start a conversation';
    final isFromMe = chatRoom.lastMessage?['senderId'] == currentUserId;

    final unreadCount = chatRoom.unreadCount?[currentUserId] ?? 0;
    final hasUnread = unreadCount > 0;

    return Container(
      decoration: BoxDecoration(
        color: themeProvider.isDarkMode ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(25),
          onTap: () => _navigateToChatScreen(context, chatRoom),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                _buildEnhancedUserAvatar(otherUser),
                const SizedBox(width: 16),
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
                                color: themeProvider.isDarkMode ? AppColors.darkText : AppColors.darkBlue,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (hasUnread) ...[
                            _buildEnhancedUnreadCounter(unreadCount),
                            const SizedBox(width: 8),
                          ],
                          Text(
                            _formatTime(chatRoom.updatedAt),
                            style: TextStyle(
                              color: themeProvider.isDarkMode ? AppColors.darkText.withOpacity(0.6) : Colors.grey.shade600,
                              fontSize: 12,
                              fontWeight: hasUnread ? FontWeight.w600 : FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              isFromMe ? 'You: $lastMessage' : lastMessage,
                              style: TextStyle(
                                color: hasUnread
                                    ? (themeProvider.isDarkMode ? AppColors.darkText : AppColors.darkBlue)
                                    : (themeProvider.isDarkMode ? AppColors.darkText.withOpacity(0.6) : Colors.grey.shade600),
                                fontSize: 14,
                                fontWeight: hasUnread ? FontWeight.w600 : FontWeight.normal,
                              ),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ),
                        ],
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

  Widget _buildEnhancedUnreadCounter(int count) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primaryColor, AppColors.secondaryColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryColor.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Text(
        count > 99 ? '99+' : count.toString(),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildEnhancedUserAvatar(ChatUser otherUser) {
    final themeProvider = Provider.of<AppThemeProvider>(context);

    return Stack(
      children: [
        Container(
          width: 65,
          height: 65,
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
            child: otherUser.photoUrl != null
                ? Image.network(
              otherUser.photoUrl!,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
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
                    size: 28,
                  ),
                );
              },
            )
                : Container(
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
                size: 28,
              ),
            ),
          ),
        ),
        if (otherUser.isOnline)
          Positioned(
            bottom: 2,
            right: 2,
            child: Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: Colors.green,
                shape: BoxShape.circle,
                border: Border.all(
                  color: themeProvider.isDarkMode ? AppColors.darkCard : Colors.white,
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
    );
  }

  void _navigateToChatScreen(BuildContext context, ChatRoom chatRoom) {
    // Mark messages as read before navigating
    if (currentUserId != null) {
      context.read<ChatCubit>().markMessagesAsRead(chatRoom.id, currentUserId!);
    }

    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            BlocProvider(
              create: (context) => ChatCubit(ChatRepository()),
              child: ChatScreen(chatRoom: chatRoom),
            ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          const begin = Offset(1.0, 0.0);
          const end = Offset.zero;
          const curve = Curves.easeInOutCubic;
          var tween = Tween(begin: begin, end: end).chain(
            CurveTween(curve: curve),
          );
          return SlideTransition(
            position: animation.drive(tween),
            child: child,
          );
        },
      ),
    ).then((_) {
      // Refresh chat list when returning from chat screen
      if (currentUserId != null) {
        context.read<ChatCubit>().loadChatRooms(currentUserId!);
      }
    });
  }

  void _searchChats() {
    showSearch(
      context: context,
      delegate: _ChatSearchDelegate(),
    );
  }

  void _findMatches() {
    // Navigate to explore screen or matches screen
    // This could be implemented based on your app structure
    print('Navigate to explore people');
  }

  void _showEnhancedErrorSnackBar(BuildContext context, String message) {
    final themeProvider = Provider.of<AppThemeProvider>(context);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: themeProvider.isDarkMode ? AppColors.darkCard : Colors.white,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.error_outline_rounded,
                color: Colors.red,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  color: themeProvider.isDarkMode ? AppColors.darkText : Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        margin: const EdgeInsets.all(16),
        elevation: 5,
      ),
    );
  }

  ChatUser _getOtherUser(ChatRoom chatRoom, String currentUserId) {
    final otherUserId = chatRoom.getOtherUserId(currentUserId);
    final userData = chatRoom.participantData[otherUserId] ?? {};
    return ChatUser.fromFirestore(userData, otherUserId);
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

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }
}

class _ChatSearchDelegate extends SearchDelegate<String> {
  @override
  List<Widget> buildActions(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);

    return [
      IconButton(
        icon: Icon(Icons.clear, color: themeProvider.isDarkMode ? AppColors.darkText : Colors.white),
        onPressed: () {
          query = '';
        },
      ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);

    return IconButton(
      icon: Icon(Icons.arrow_back, color: themeProvider.isDarkMode ? AppColors.darkText : Colors.white),
      onPressed: () {
        close(context, '');
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);

    return Container(
      decoration: BoxDecoration(
        gradient: themeProvider.isDarkMode
            ? LinearGradient(
          colors: [AppColors.darkSurface, AppColors.darkBackground],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        )
            : const LinearGradient(
          colors: [AppColors.primaryColor, AppColors.secondaryColor],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Center(
        child: Text(
          'Search results will appear here',
          style: TextStyle(color: themeProvider.isDarkMode ? AppColors.darkText : Colors.white),
        ),
      ),
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);

    return Container(
      decoration: BoxDecoration(
        gradient: themeProvider.isDarkMode
            ? LinearGradient(
          colors: [AppColors.darkSurface, AppColors.darkBackground],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        )
            : const LinearGradient(
          colors: [AppColors.primaryColor, AppColors.secondaryColor],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Center(
        child: Text(
          'Start typing to search messages',
          style: TextStyle(color: themeProvider.isDarkMode ? AppColors.darkText : Colors.white),
        ),
      ),
    );
  }

  @override
  ThemeData appBarTheme(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);

    return ThemeData(
      scaffoldBackgroundColor: themeProvider.isDarkMode ? AppColors.darkSurface : AppColors.primaryColor,
      appBarTheme: AppBarTheme(
        backgroundColor: themeProvider.isDarkMode ? AppColors.darkSurface : AppColors.primaryColor,
        elevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        hintStyle: TextStyle(color: themeProvider.isDarkMode ? AppColors.darkText.withOpacity(0.7) : Colors.white70),
        border: InputBorder.none,
      ),
      textTheme: TextTheme(
        titleLarge: TextStyle(color: themeProvider.isDarkMode ? AppColors.darkText : Colors.white),
      ),
    );
  }
}