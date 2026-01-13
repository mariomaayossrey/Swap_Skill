import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:swapskill/BottomNavigation.dart';
import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/core/localization/app_localizations.dart';
import 'package:swapskill/features/auth/cubit/auth_cubit.dart';
import 'package:swapskill/features/chat/presentation/views/widgets/ChatListItem.dart';
import 'package:swapskill/features/chat/presentation/views/widgets/LoadingWidgets.dart';
import 'package:swapskill/features/chat/presentation/views/widgets/ErrorWidgets.dart';
import 'package:swapskill/features/chat/presentation/views/widgets/EmptyStateWidgets.dart';
import 'package:swapskill/features/chat/presentation/views/widgets/HeaderWidgets.dart';
import 'package:swapskill/features/chat/presentation/views/widgets/UserProfileDialog.dart';
import 'package:swapskill/features/chat/presentation/views/widgets/DeleteConfirmationDialog.dart';
import '../../../../core/providers/theme_provider.dart';
import '../../../auth/cubit/auth_state.dart';
import '../../../auth/screens/login_screen.dart';
import '../../data/models/ChatRoom.dart';
import '../../data/models/ChatUser.dart';
import '../cubit/chat_cubit.dart';
import '../cubit/chat_state.dart';
import 'ChatScreen.dart';

class ChatListScreen extends StatelessWidget {
  const ChatListScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final isDarkMode = themeProvider.isDarkMode;

    return BlocBuilder<AuthCubit, AuthState>(
      builder: (context, authState) {
        if (authState is AuthAuthenticated) {
          return BlocProvider.value(
            value: BlocProvider.of<ChatCubit>(context),
            child: ChatListScreenContent(
              userId: authState.user.id,
              isDarkMode: isDarkMode,
            ),
          );
        } else if (authState is AuthUnauthenticated) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const LoginScreen()),
            );
          });
          return _buildLoadingState(context, isDarkMode);
        }
        return _buildLoadingState(context, isDarkMode);
      },
    );
  }

  static Widget _buildLoadingState(BuildContext context, bool isDarkMode) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: isDarkMode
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
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(
                isDarkMode ? AppColors.darkText : Colors.white,
              ),
            ),
            SizedBox(height: 16.h),
            Text(
              _getLocalizedStringSafe(context, 'loading_conversations') ??
                  'Loading Your Conversations',
              style: TextStyle(
                color: isDarkMode ? AppColors.darkText : Colors.white,
                fontSize: 16.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // FIX: Safe localization helper
  static String? _getLocalizedStringSafe(BuildContext context, String key) {
    final appLocalizations = AppLocalizations.of(context);
    return appLocalizations?.translate(key);
  }
}

class ChatListScreenContent extends StatefulWidget {
  final String userId;
  final bool isDarkMode;

  const ChatListScreenContent({
    required this.userId,
    required this.isDarkMode,
  });

  @override
  State<ChatListScreenContent> createState() => _ChatListScreenContentState();
}

class _ChatListScreenContentState extends State<ChatListScreenContent> {
  final ScrollController _scrollController = ScrollController();
  double _scrollOffset = 0.0;
  bool _isLoadingChat = false;
  String? _loadingPersonId;

  // Robustness helpers
  Timer? _emptyRetryTimer;
  bool _emptyRetryAttempted = false;
  List<ChatRoom> _lastNonEmptyRooms = []; // cache to prevent transient empty UI
  // Track rooms currently being deleted so we can show inline feedback per room
  final Set<String> _deletingRooms = {};

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _initializeUser();
  }

  @override
  void didUpdateWidget(covariant ChatListScreenContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    // If the userId changed, reload chat rooms
    if (oldWidget.userId != widget.userId) {
      try {
        context.read<ChatCubit>().loadChatRooms();
      } catch (e) {
        print('⚠️ Error reloading chat rooms after user change: $e');
      }
    }
  }

  void _onScroll() {
    setState(() {
      _scrollOffset = _scrollController.offset;
    });
  }

  void _initializeUser() {
    try {
      context.read<ChatCubit>().loadChatRooms();
    } catch (e) {
      print('⚠️ Error initializing chat rooms: $e');
    }
  }

  // FIX: Safe localization method
  String _getLocalizedString(String key) {
    final appLocalizations = AppLocalizations.of(context);
    return appLocalizations?.translate(key) ?? key;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
      widget.isDarkMode ? AppColors.darkBackground : Colors.white,
      body: Container(
        decoration: BoxDecoration(
          gradient: widget.isDarkMode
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
            return _buildChatListUI(state);
          },
        ),
      ),
    );
  }

  Widget _buildChatListUI(ChatState state) {
    // Determine what rooms to show
    List<ChatRoom> roomsToShow = _getRoomsToShow(state);

    // Build the UI based on what we have
    return _buildMainUI(roomsToShow, state);
  }

  List<ChatRoom> _getRoomsToShow(ChatState state) {
    if (state is ChatRoomsLoaded) {
      if (state.chatRooms.isNotEmpty) {
        _lastNonEmptyRooms = state.chatRooms;
        _emptyRetryTimer?.cancel();
        _emptyRetryAttempted = false;
        return state.chatRooms;
      } else {
        // If server returns empty but we have cached rooms, use them
        // This prevents flashing empty UI during deletions
        return _lastNonEmptyRooms.isNotEmpty
            ? _lastNonEmptyRooms
            : state.chatRooms;
      }
    } else if (state is ChatLoading || state is ChatInitial) {
      // While loading, show cached rooms if available
      return _lastNonEmptyRooms;
    } else if (state is ChatError) {
      // On error, still show cached rooms if available
      return _lastNonEmptyRooms;
    }

    return [];
  }

  Widget _buildMainUI(List<ChatRoom> roomsToShow, ChatState state) {
    // Only show loading/error states if we have NO cached rooms
    if (roomsToShow.isEmpty) {
      if (state is ChatLoading) {
        return const ChatListLoadingState();
      }

      if (state is ChatError) {
        return ChatErrorState(
          message: state.message,
          onRetry: () => context.read<ChatCubit>().loadChatRooms(),
        );
      }

      // Only show empty state if we truly have no chats
      return WillPopScope(
        onWillPop: () async => false,
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 100.h,
              automaticallyImplyLeading: false,
              floating: false,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                collapseMode: CollapseMode.pin,
                background: ChatListHeader(
                  scrollOffset: _scrollOffset,
                  onShowConnectedPeople: _showAllConnectedPeople,
                ),
              ),
              backgroundColor: Colors.transparent,
              elevation: 0,
            ),
            SliverFillRemaining(
              child: ChatListEmptyState(
                onExplorePeople: _findMatches,
              ),
            ),
          ],
        ),
      );
    }

    // We have chats to show - build the normal UI
    return WillPopScope(
      onWillPop: () async => false,
      child: CustomScrollView(
        controller: _scrollController,
        slivers: [
          SliverAppBar(
            expandedHeight: 100.h,
            automaticallyImplyLeading: false,
            floating: false,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              collapseMode: CollapseMode.pin,
              background: ChatListHeader(
                scrollOffset: _scrollOffset,
                onShowConnectedPeople: _showAllConnectedPeople,
              ),
            ),
            backgroundColor: Colors.transparent,
            elevation: 0,
          ),
          _buildEnhancedChatList(roomsToShow),
        ],
      ),
    );
  }

  Widget _buildEnhancedChatList(List<ChatRoom> chatRooms) {
    // Filter out deleted chats for current user
    final visibleChats = chatRooms.where((chatRoom) {
      return chatRoom.deletedFor == null ||
          chatRoom.deletedFor![widget.userId] != true;
    }).toList();

    if (visibleChats.isEmpty) {
      return SliverFillRemaining(
        child: ChatListEmptyState(
          onExplorePeople: _findMatches,
        ),
      );
    }

    return SliverPadding(
      padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 100.h),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
              (context, index) {
            final chatRoom = visibleChats[index];
            final isDeleting = _deletingRooms.contains(chatRoom.id);

            // If chat is marked as deletedFor current user, skip it
            if (chatRoom.deletedFor != null &&
                chatRoom.deletedFor![widget.userId] == true) {
              return const SizedBox.shrink();
            }

            return Padding(
              padding: EdgeInsets.only(bottom: 16.h),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Chat list item with reduced opacity when deleting
                  Opacity(
                    opacity: isDeleting ? 0.6 : 1.0,
                    child: ChatListItem(
                      chatRoom: chatRoom,
                      currentUserId: widget.userId,
                      onTap: () => _navigateToChatScreen(context, chatRoom),
                      onDelete: () => _deleteChat(chatRoom),
                      onProfileTap: (user) =>
                          _showEnhancedUserProfile(context, user, chatRoom),
                    ),
                  ),

                  // Inline deleting indicator
                  if (isDeleting)
                    Positioned.fill(
                      child: Container(
                        color: const Color.fromRGBO(0, 0, 0, 0.03),
                        child: Center(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: 22.r,
                                height: 22.r,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.r,
                                  color: AppColors.primaryColor,
                                ),
                              ),
                              SizedBox(width: 10.w),
                              Text(
                                _getLocalizedString('deleting'),
                                style: TextStyle(
                                  color: AppColors.darkBlue,
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ).animate().scale(
                delay: (index * 100).ms,
                duration: 500.ms,
              ),
            );
          },
          childCount: visibleChats.length,
        ),
      ),
    );
  }

  void _showAllConnectedPeople() {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: EdgeInsets.all(20.w),
        child: Container(
          height: MediaQuery.of(context).size.height * 0.8,
          decoration: BoxDecoration(
            color: widget.isDarkMode ? AppColors.darkCard : Colors.white,
            borderRadius: BorderRadius.circular(30.r),
            boxShadow: [
              BoxShadow(
                color: const Color.fromRGBO(0, 0, 0, 0.3),
                blurRadius: 30.r,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 80.h,
                decoration: BoxDecoration(
                  gradient: widget.isDarkMode
                      ? LinearGradient(
                    colors: [
                      AppColors.darkSurface,
                      AppColors.darkBackground,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                      : const LinearGradient(
                    colors: [
                      AppColors.primaryColor,
                      AppColors.secondaryColor,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(30),
                  ),
                ),
                child: Center(
                  child: Text(
                    _getLocalizedString('all_connected_people'),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: FutureBuilder<List<ChatUser>>(
                  future: _loadConnectedPeople(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primaryColor,
                        ),
                      );
                    }

                    if (snapshot.hasError) {
                      return Center(
                        child: Text(
                          _getLocalizedString('error_loading_people'),
                          style: TextStyle(
                            color: widget.isDarkMode
                                ? AppColors.darkText
                                : Colors.black,
                          ),
                        ),
                      );
                    }

                    final connectedPeople = snapshot.data ?? [];

                    return ListView.builder(
                      padding: EdgeInsets.all(20.w),
                      itemCount: connectedPeople.length,
                      itemBuilder: (context, index) {
                        final person = connectedPeople[index];
                        return _buildPersonListItem(context, person);
                      },
                    );
                  },
                ),
              ),
              Padding(
                padding: EdgeInsets.all(20.w),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryColor,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 16.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15.r),
                      ),
                      elevation: 2,
                    ),
                    child: Text(
                      _getLocalizedString('close'),
                      style: TextStyle(fontSize: 16.sp),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ).animate().scale(
        duration: 400.ms,
        curve: Curves.easeOutBack,
      ),
    );
  }

  Widget _buildPersonListItem(BuildContext context, ChatUser person) {
    final imageProvider = _getProfileImage(person);

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: BoxDecoration(
        color:
        widget.isDarkMode ? AppColors.darkSurface : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(
            color: const Color.fromRGBO(0, 0, 0, 0.1),
            blurRadius: 8.r,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        leading: Container(
          width: 50.r,
          height: 50.r,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.primaryColor.withAlpha((0.3 * 255).round()),
              width: 2.w,
            ),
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
        title: Text(
          person.name,
          style: TextStyle(
            color:
            widget.isDarkMode ? AppColors.darkText : AppColors.darkBlue,
            fontWeight: FontWeight.w600,
            fontSize: 16.sp,
          ),
        ),
        subtitle: Text(
          _getUserStatusText(person),
          style: TextStyle(
            color: widget.isDarkMode
                ? AppColors.darkText.withAlpha((0.6 * 255).round())
                : Colors.grey.shade600,
            fontSize: 12.sp,
          ),
        ),
        trailing: _isLoadingChat && person.id == _loadingPersonId
            ? SizedBox(
          width: 20.r,
          height: 20.r,
          child: CircularProgressIndicator(
            strokeWidth: 2.r,
            color: AppColors.primaryColor,
          ),
        )
            : Container(
          width: 10.r,
          height: 10.r,
          decoration: BoxDecoration(
            color: person.isOnline ? Colors.green : Colors.grey,
            shape: BoxShape.circle,
          ),
        ),
        onTap: () {
          _loadingPersonId = person.id;
          Navigator.pop(context);
          _startChatWithPerson(person);
        },
      ),
    );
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
        size: 24.sp,
      ),
    );
  }

  String _getUserStatusText(ChatUser user) {
    if (user.isOnline) return _getLocalizedString('online');
    if (user.lastSeen != null) {
      final now = DateTime.now();
      final difference = now.difference(user.lastSeen!);

      if (difference.inSeconds < 60) return _getLocalizedString('just_now');
      if (difference.inMinutes < 60)
        return '${difference.inMinutes}m ${_getLocalizedString('ago')}';
      if (difference.inHours < 24)
        return '${difference.inHours}h ${_getLocalizedString('ago')}';
      if (difference.inDays < 7)
        return '${difference.inDays}d ${_getLocalizedString('ago')}';
      return '${(difference.inDays / 30).floor()}mo ${_getLocalizedString('ago')}';
    }
    return _getLocalizedString('offline');
  }

  Future<void> _startChatWithPerson(ChatUser person) async {
    try {
      if (_isLoadingChat) return;

      setState(() {
        _isLoadingChat = true;
        _loadingPersonId = person.id;
      });

      final chatCubit = context.read<ChatCubit>();
      final chatRoom = await chatCubit.getOrCreateChatRoom(person.id);

      if (chatRoom == null) {
        throw Exception('Failed to get or create chat room');
      }

      setState(() {
        _isLoadingChat = false;
        _loadingPersonId = null;
      });

      chatCubit.loadChatRooms();
    } catch (e, stackTrace) {
      print('❌ Error getting/creating chat room: $e');
      print('Stack trace: $stackTrace');

      setState(() {
        _isLoadingChat = false;
        _loadingPersonId = null;
      });

      _showErrorSnackBar(context, _getLocalizedString('failed_start_chat'));
    }
  }

  Future<List<ChatUser>> _loadConnectedPeople() async {
    try {
      final chatCubit = context.read<ChatCubit>();
      final connectedPeople = await chatCubit.getConnectedPeople();
      return connectedPeople;
    } catch (e) {
      print('❌ Error loading connected people: $e');
      return [];
    }
  }

  ImageProvider? _getProfileImage(dynamic user) {
    if (user.profileImageBase64 != null &&
        user.profileImageBase64!.isNotEmpty) {
      try {
        final bytes = base64Decode(user.profileImageBase64!);
        return MemoryImage(bytes);
      } catch (e) {
        print('❌ Error decoding base64 image: $e');
      }
    }
    return null;
  }

  void _showEnhancedUserProfile(BuildContext context, ChatUser user,
      [ChatRoom? chatRoom]) {
    showDialog(
      context: context,
      builder: (context) => UserProfileDialog(
        user: user,
        onMessage: (user) {
          Navigator.pop(context);
          _startChatWithPerson(user);
        },
        profileImage: _getProfileImage(user),
      ),
    );
  }

  void _navigateToChatScreen(BuildContext context, ChatRoom chatRoom) {
    final chatCubit = context.read<ChatCubit>();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BlocProvider.value(
          value: chatCubit,
          child: ChatScreen(chatRoom: chatRoom),
        ),
      ),
    ).then((_) {
      if (mounted) {
        chatCubit.loadChatRooms();
      }
    });
  }

  void _deleteChat(ChatRoom chatRoom) {
    final otherUser = _getOtherUser(chatRoom, widget.userId);
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return DeleteConfirmationDialog(
          otherUserName: otherUser.name,
          onDelete: () => _performDeleteChat(chatRoom),
        );
      },
    );
  }

  void _performDeleteChat(ChatRoom chatRoom) {
    // Short-circuit if already deleting this room
    if (_deletingRooms.contains(chatRoom.id)) return;

    _emptyRetryTimer?.cancel();
    _emptyRetryAttempted = false;

    // Store current rooms before deletion for immediate UI update
    final currentState = context.read<ChatCubit>().state;
    List<ChatRoom> currentRooms = _getRoomsToShow(currentState);

    if (currentRooms.isEmpty) {
      // If we have no rooms to show, just proceed with deletion
      _executeDelete(chatRoom);
      return;
    }

    // Create filtered list WITHOUT the deleted chat
    final filteredRooms =
    currentRooms.where((r) => r.id != chatRoom.id).toList();

    // Update local cache immediately
    setState(() {
      _isLoadingChat = true;
      _loadingPersonId = chatRoom.getOtherUserId(widget.userId);
      _deletingRooms.add(chatRoom.id);

      // Update cached list to show immediate UI change
      _lastNonEmptyRooms = filteredRooms;
    });

    // Execute the actual deletion
    _executeDelete(chatRoom);
  }

  void _executeDelete(ChatRoom chatRoom) {
    final chatCubit = context.read<ChatCubit>();

    chatCubit.deleteChatForMe(chatRoom.id).then((success) {
      // Clean up UI state
      setState(() {
        _isLoadingChat = false;
        _loadingPersonId = null;
        _deletingRooms.remove(chatRoom.id);
      });

      if (success == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.delete_rounded, color: Colors.white, size: 20.sp),
                SizedBox(width: 8.w),
                Text(
                  _getLocalizedString('chat_deleted_success'),
                  style: TextStyle(color: Colors.white, fontSize: 14.sp),
                ),
              ],
            ),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15.r),
            ),
            margin: EdgeInsets.all(16.w),
            duration: const Duration(seconds: 2),
          ),
        );
      } else {
        // If deletion failed, we need to reload to get correct state
        chatCubit.loadChatRooms();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.error_rounded, color: Colors.white, size: 20.sp),
                SizedBox(width: 8.w),
                Text(
                  _getLocalizedString('failed_delete_chat'),
                  style: TextStyle(color: Colors.white, fontSize: 14.sp),
                ),
              ],
            ),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15.r),
            ),
            margin: EdgeInsets.all(16.w),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }).catchError((e) {
      // Restore on error
      setState(() {
        _isLoadingChat = false;
        _loadingPersonId = null;
        _deletingRooms.remove(chatRoom.id);
      });

      // Reload to restore proper state
      chatCubit.loadChatRooms();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.error_rounded, color: Colors.white, size: 20.sp),
              SizedBox(width: 8.w),
              Text(
                _getLocalizedString('failed_delete_chat'),
                style: TextStyle(color: Colors.white, fontSize: 14.sp),
              ),
            ],
          ),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15.r),
          ),
          margin: EdgeInsets.all(16.w),
          duration: const Duration(seconds: 3),
        ),
      );
    });
  }

  ChatUser _getOtherUser(ChatRoom chatRoom, String currentUserId) {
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
        name: _getLocalizedString('unknown_user'),
        email: '',
      );
    }
  }

  void _showErrorSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.error_outline_rounded, color: Colors.red, size: 20.sp),
            SizedBox(width: 8.w),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  color:
                  widget.isDarkMode ? AppColors.darkText : Colors.white,
                  fontSize: 14.sp,
                ),
              ),
            ),
          ],
        ),
        backgroundColor:
        widget.isDarkMode ? AppColors.darkCard : Colors.red.shade100,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15.r),
        ),
        margin: EdgeInsets.all(16.w),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _findMatches() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => const BottomNavigation(initialIndex: 2),
      ),
          (route) => false,
    );
  }

  void _showEnhancedErrorSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Container(
              width: 30.r,
              height: 30.r,
              decoration: BoxDecoration(
                color:
                widget.isDarkMode ? AppColors.darkCard : Colors.white,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.error_outline_rounded,
                color: Colors.red,
                size: 20.sp,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  color:
                  widget.isDarkMode ? AppColors.darkText : Colors.white,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15.r),
        ),
        margin: EdgeInsets.all(16.w),
        elevation: 5,
      ),
    );
  }

  @override
  void dispose() {
    _emptyRetryTimer?.cancel();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }
}