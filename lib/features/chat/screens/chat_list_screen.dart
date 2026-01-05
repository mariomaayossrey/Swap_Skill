// import 'dart:convert';
// import 'dart:io';
//
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:flutter_animate/flutter_animate.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:provider/provider.dart';
// import 'package:swapskill/BottomNavigation.dart';
// import 'package:swapskill/core/constants/colors.dart';
// import 'package:swapskill/features/auth/cubit/auth_cubit.dart';
// import 'package:swapskill/features/explore/screens/explore_screen.dart';
// import '../../../core/providers/theme_provider.dart';
// import '../../auth/cubit/auth_state.dart';
// import '../cubit/chat_cubit.dart';
// import '../models/ChatRoom.dart';
// import '../models/ChatUser.dart';
// import '../repositories/ChatRepositoryImp.dart';
// import 'chat_screen.dart';
//
// class ChatListScreen extends StatefulWidget {
//   const ChatListScreen({Key? key}) : super(key: key);
//
//   @override
//   State<ChatListScreen> createState() => _ChatListScreenState();
// }
//
// class _ChatListScreenState extends State<ChatListScreen> {
//   String? currentUserId;
//   final ScrollController _scrollController = ScrollController();
//   double _scrollOffset = 0.0;
//   bool _isLoadingChat = false;
//
//
//   @override
//   void initState() {
//     super.initState();
//     _scrollController.addListener(_onScroll);
//     _initializeUser();
//   }
//
//   void _onScroll() {
//     setState(() {
//       _scrollOffset = _scrollController.offset;
//     });
//   }
//
//   void _initializeUser() {
//     final authState = context.read<AuthCubit>().state;
//     if (authState is AuthAuthenticated) {
//       currentUserId = authState.user.id;
//       context.read<ChatCubit>().loadChatRooms();
//     }
//   }
//
//   Widget _buildDefaultAvatar(themeProvider) {
//     return Container(
//       decoration: const BoxDecoration(
//         gradient: LinearGradient(
//           colors: [AppColors.primaryColor, AppColors.secondaryColor],
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//         ),
//         shape: BoxShape.circle,
//       ),
//       child: Icon(
//         Icons.person,
//         color: themeProvider.isDarkMode ? AppColors.darkText : Colors.white,
//         size: 28.sp,
//       ),
//     );
//   }
//
//   Widget _buildEnhancedLoadingState() {
//     final themeProvider = Provider.of<AppThemeProvider>(context);
//
//     return Scaffold(
//       body: Container(
//         width: double.infinity,
//         height: double.infinity,
//         decoration: BoxDecoration(
//           gradient: themeProvider.isDarkMode
//               ? LinearGradient(
//             colors: [AppColors.darkSurface, AppColors.darkBackground],
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//           )
//               : const LinearGradient(
//             colors: [AppColors.primaryColor, AppColors.secondaryColor],
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//           ),
//         ),
//         child: Center(
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Container(
//                 width: 80.r,
//                 height: 80.r,
//                 decoration: BoxDecoration(
//                   gradient: themeProvider.isDarkMode
//                       ? const LinearGradient(
//                     colors: [
//                       AppColors.darkCard,
//                       AppColors.darkSurface,
//                     ],
//                     begin: Alignment.topLeft,
//                     end: Alignment.bottomRight,
//                   )
//                       : const LinearGradient(
//                     colors: [Colors.white, Color(0xFFE3F2FD)],
//                     begin: Alignment.topLeft,
//                     end: Alignment.bottomRight,
//                   ),
//                   borderRadius: BorderRadius.circular(20.r),
//                   boxShadow: [
//                     BoxShadow(
//                       color: (themeProvider.isDarkMode
//                           ? Colors.white.withOpacity(0.1)
//                           : Colors.white.withOpacity(0.3)),
//                       blurRadius: 15.r,
//                       spreadRadius: 2.r,
//                     ),
//                   ],
//                 ),
//                 child: Icon(
//                   Icons.chat_rounded,
//                   color: themeProvider.isDarkMode
//                       ? AppColors.darkText
//                       : AppColors.primaryColor,
//                   size: 40.sp,
//                 ),
//               )
//                   .animate(
//                 onPlay: (controller) => controller.repeat(reverse: true),
//               )
//                   .scale(duration: 1500.ms, curve: Curves.elasticOut),
//               SizedBox(height: 30.h),
//               Text(
//                 'Loading Your Conversations',
//                 style: TextStyle(
//                   color: themeProvider.isDarkMode
//                       ? AppColors.darkText
//                       : Colors.white,
//                   fontSize: 20.sp,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//               SizedBox(height: 15.h),
//               SizedBox(
//                 width: 200.w,
//                 child: LinearProgressIndicator(
//                   backgroundColor: (themeProvider.isDarkMode
//                       ? AppColors.darkText.withOpacity(0.2)
//                       : Colors.white.withOpacity(0.2)),
//                   valueColor: AlwaysStoppedAnimation<Color>(
//                     themeProvider.isDarkMode
//                         ? AppColors.darkText.withOpacity(0.8)
//                         : Colors.white.withOpacity(0.8),
//                   ),
//                   borderRadius: BorderRadius.circular(10.r),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildEnhancedErrorState(String message) {
//     final themeProvider = Provider.of<AppThemeProvider>(context);
//
//     return Scaffold(
//       body: Container(
//         width: double.infinity,
//         height: double.infinity,
//         decoration: BoxDecoration(
//           gradient: themeProvider.isDarkMode
//               ? LinearGradient(
//             colors: [AppColors.darkSurface, AppColors.darkBackground],
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//           )
//               : const LinearGradient(
//             colors: [AppColors.primaryColor, AppColors.secondaryColor],
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//           ),
//         ),
//         child: Center(
//           child: Padding(
//             padding: EdgeInsets.all(20.w),
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 Container(
//                   width: 120.r,
//                   height: 120.r,
//                   decoration: BoxDecoration(
//                     color: (themeProvider.isDarkMode
//                         ? AppColors.darkText.withOpacity(0.1)
//                         : Colors.white.withOpacity(0.1)),
//                     shape: BoxShape.circle,
//                     border: Border.all(
//                       color: (themeProvider.isDarkMode
//                           ? AppColors.darkText.withOpacity(0.2)
//                           : Colors.white.withOpacity(0.2)),
//                       width: 2.w,
//                     ),
//                   ),
//                   child: Icon(
//                     Icons.error_outline_rounded,
//                     color: themeProvider.isDarkMode
//                         ? AppColors.darkText
//                         : Colors.white,
//                     size: 50.sp,
//                   ),
//                 ).animate().shake(duration: 600.ms),
//                 SizedBox(height: 30.h),
//                 Text(
//                   'Connection Issue',
//                   style: TextStyle(
//                     color: themeProvider.isDarkMode
//                         ? AppColors.darkText
//                         : Colors.white,
//                     fontSize: 24.sp,
//                     fontWeight: FontWeight.w700,
//                   ),
//                   textAlign: TextAlign.center,
//                 ),
//                 SizedBox(height: 15.h),
//                 Text(
//                   message,
//                   style: TextStyle(
//                     color: themeProvider.isDarkMode
//                         ? AppColors.darkText.withOpacity(0.7)
//                         : Colors.white70,
//                     fontSize: 16.sp,
//                   ),
//                   textAlign: TextAlign.center,
//                 ),
//                 SizedBox(height: 30.h),
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     ElevatedButton(
//                       onPressed: () {
//                         if (currentUserId != null) {
//                           context.read<ChatCubit>().loadChatRooms();
//                         }
//                       },
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: themeProvider.isDarkMode
//                             ? AppColors.darkCard
//                             : Colors.white,
//                         foregroundColor: themeProvider.isDarkMode
//                             ? AppColors.darkText
//                             : AppColors.primaryColor,
//                         padding: EdgeInsets.symmetric(
//                           horizontal: 30.w,
//                           vertical: 15.h,
//                         ),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(15.r),
//                         ),
//                         elevation: 5,
//                       ),
//                       child: Text(
//                         'Try Again',
//                         style: TextStyle(
//                           fontWeight: FontWeight.w600,
//                           fontSize: 14.sp,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildEnhancedHeader() {
//     final themeProvider = Provider.of<AppThemeProvider>(context);
//     final parallaxOffset = _scrollOffset * 0.5;
//
//     return Transform.translate(
//       offset: Offset(0, parallaxOffset * 0.3),
//       child: Container(
//         decoration: BoxDecoration(
//           gradient: themeProvider.isDarkMode
//               ? LinearGradient(
//             colors: [
//               AppColors.darkSurface.withOpacity(0.9),
//               AppColors.darkBackground.withOpacity(0.7),
//             ],
//             begin: Alignment.topCenter,
//             end: Alignment.bottomCenter,
//           )
//               : LinearGradient(
//             colors: [
//               AppColors.primaryColor.withOpacity(0.9),
//               AppColors.secondaryColor.withOpacity(0.7),
//             ],
//             begin: Alignment.topCenter,
//             end: Alignment.bottomCenter,
//           ),
//           borderRadius: const BorderRadius.vertical(
//             bottom: Radius.circular(30),
//           ),
//           boxShadow: [
//             BoxShadow(
//               color: (themeProvider.isDarkMode
//                   ? AppColors.darkSurface.withOpacity(0.3)
//                   : AppColors.primaryColor.withOpacity(0.3)),
//               blurRadius: 20.r,
//               offset: const Offset(0, 10),
//             ),
//           ],
//         ),
//         child: SafeArea(
//           bottom: false,
//           child: Padding(
//             padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Text(
//                       'Messages',
//                       style: TextStyle(
//                         color: themeProvider.isDarkMode
//                             ? AppColors.darkText
//                             : Colors.white,
//                         fontSize: 28.sp,
//                         fontWeight: FontWeight.bold,
//                         shadows: [
//                           Shadow(
//                             color: Colors.black.withOpacity(0.1),
//                             blurRadius: 4.r,
//                             offset: const Offset(0, 2),
//                           ),
//                         ],
//                       ),
//                     ).animate().fadeIn(duration: 500.ms),
//                     SizedBox(width: 8.w),
//                     Container(
//                       decoration: BoxDecoration(
//                         color: (themeProvider.isDarkMode
//                             ? AppColors.darkText.withOpacity(0.2)
//                             : Colors.white.withOpacity(0.2)),
//                         borderRadius: BorderRadius.circular(15.r),
//                         border: Border.all(
//                           color: (themeProvider.isDarkMode
//                               ? AppColors.darkText.withOpacity(0.3)
//                               : Colors.white.withOpacity(0.3)),
//                         ),
//                       ),
//                       child: IconButton(
//                         icon: Icon(
//                           Icons.people_alt_rounded,
//                           color: themeProvider.isDarkMode
//                               ? AppColors.darkText
//                               : Colors.white,
//                           size: 20.sp,
//                         ),
//                         tooltip: 'All connected people',
//                         onPressed: _showAllConnectedPeople,
//                       ),
//                     ).animate().scale(duration: 600.ms),
//                   ],
//                 ),
//               ],
//             ),
//
//
//
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildEnhancedEmptyState() {
//     final themeProvider = Provider.of<AppThemeProvider>(context);
//
//     return Container(
//       width: double.infinity,
//       height: double.infinity,
//       decoration: BoxDecoration(
//         gradient: themeProvider.isDarkMode
//             ? LinearGradient(
//           colors: [AppColors.darkSurface, AppColors.darkBackground],
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//         )
//             : const LinearGradient(
//           colors: [AppColors.primaryColor, AppColors.secondaryColor],
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//         ),
//       ),
//       child: Center(
//         child: Padding(
//           padding: EdgeInsets.all(20.w),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Container(
//                 width: 150.r,
//                 height: 150.r,
//                 decoration: BoxDecoration(
//                   color: (themeProvider.isDarkMode
//                       ? AppColors.darkText.withOpacity(0.1)
//                       : Colors.white.withOpacity(0.1)),
//                   shape: BoxShape.circle,
//                   border: Border.all(
//                     color: (themeProvider.isDarkMode
//                         ? AppColors.darkText.withOpacity(0.2)
//                         : Colors.white.withOpacity(0.2)),
//                     width: 2.w,
//                   ),
//                 ),
//                 child: Icon(
//                   Icons.forum_outlined,
//                   color: themeProvider.isDarkMode
//                       ? AppColors.darkText
//                       : Colors.white,
//                   size: 60.sp,
//                 ),
//               ).animate().scale(duration: 800.ms),
//               SizedBox(height: 30.h),
//               Text(
//                 'No Messages Yet',
//                 style: TextStyle(
//                   color: themeProvider.isDarkMode
//                       ? AppColors.darkText
//                       : Colors.white,
//                   fontSize: 24.sp,
//                   fontWeight: FontWeight.w700,
//                 ),
//                 textAlign: TextAlign.center,
//               ),
//               SizedBox(height: 15.h),
//               Text(
//                 'Start meaningful conversations with people\nyou connect with! Your chat history will appear here.',
//                 style: TextStyle(
//                   color: themeProvider.isDarkMode
//                       ? AppColors.darkText.withOpacity(0.7)
//                       : Colors.white70,
//                   fontSize: 16.sp,
//                   height: 1.5,
//                 ),
//                 textAlign: TextAlign.center,
//               ),
//               SizedBox(height: 30.h),
//               ElevatedButton(
//                 onPressed: _findMatches,
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: themeProvider.isDarkMode
//                       ? AppColors.darkCard
//                       : Colors.white,
//                   foregroundColor: themeProvider.isDarkMode
//                       ? AppColors.darkText
//                       : AppColors.primaryColor,
//                   padding: EdgeInsets.symmetric(
//                     horizontal: 30.w,
//                     vertical: 15.h,
//                   ),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(15.r),
//                   ),
//                   elevation: 5,
//                 ),
//                 child: Text(
//                   'Explore People',
//                   style: TextStyle(
//                     fontWeight: FontWeight.w600,
//                     fontSize: 14.sp,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final themeProvider = Provider.of<AppThemeProvider>(context);
//
//     return Scaffold(
//       backgroundColor: themeProvider.isDarkMode
//           ? AppColors.darkBackground
//           : Colors.white,
//       body: Container(
//         decoration: BoxDecoration(
//           gradient: themeProvider.isDarkMode
//               ? LinearGradient(
//             colors: [AppColors.darkSurface, AppColors.darkBackground],
//             begin: Alignment.topCenter,
//             end: Alignment.bottomCenter,
//             stops: const [0.0, 0.8],
//           )
//               : const LinearGradient(
//             colors: [AppColors.primaryColor, AppColors.secondaryColor],
//             begin: Alignment.topCenter,
//             end: Alignment.bottomCenter,
//             stops: [0.0, 0.8],
//           ),
//         ),
//         child: BlocConsumer<ChatCubit, ChatState>(
//           listener: (context, state) {
//             if (state is ChatError) {
//               _showEnhancedErrorSnackBar(context, state.message);
//             }
//           },
//           builder: (context, state) {
//             if (state is ChatLoading) {
//               return _buildEnhancedLoadingState();
//             }
//
//             if (state is ChatError) {
//               return _buildEnhancedErrorState(state.message);
//             }
//
//             return PopScope(
//               canPop: false,
//               child: CustomScrollView(
//                 controller: _scrollController,
//                 slivers: [
//                   // Enhanced Header with Parallax
//                   SliverAppBar(
//                     expandedHeight: 100.h,
//                     automaticallyImplyLeading: false,
//                     floating: false,
//                     pinned: true,
//                     flexibleSpace: FlexibleSpaceBar(
//                       collapseMode: CollapseMode.pin,
//                       background: _buildEnhancedHeader(),
//                     ),
//                     backgroundColor: Colors.transparent,
//                     elevation: 0,
//                   ),
//
//                   // Chat List
//                   if (state is ChatRoomsLoaded)
//                     _buildEnhancedChatList(state.chatRooms)
//                   else
//                     const SliverToBoxAdapter(child: SizedBox.shrink()),
//                 ],
//               ),
//             );
//           },
//         ),
//       ),
//     );
//   }
//
//   Widget _buildEnhancedChatList(List<ChatRoom> chatRooms) {
//     if (chatRooms.isEmpty) {
//       return SliverFillRemaining(child: _buildEnhancedEmptyState());
//     }
//
//     return SliverPadding(
//       padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 100.h),
//       sliver: SliverList(
//         delegate: SliverChildBuilderDelegate((context, index) {
//           final chatRoom = chatRooms[index];
//
//           if (chatRoom.deletedFor?[currentUserId] == true) {
//             return const SizedBox();
//           }
//
//           return Padding(
//             padding: EdgeInsets.only(bottom: 16.h),
//             child: _buildEnhancedChatListItem(
//               context,
//               chatRoom,
//               currentUserId ?? '',
//             ),
//           ).animate().scale(delay: (index * 100).ms, duration: 500.ms);
//         }, childCount: chatRooms.length),
//       ),
//     );
//   }
//
//   Widget _buildEnhancedChatListItem(
//       BuildContext context,
//       ChatRoom chatRoom,
//       String currentUserId,
//       ) {
//     final themeProvider = Provider.of<AppThemeProvider>(context);
//     final otherUser = _getOtherUser(chatRoom, currentUserId);
//     final lastMessage = chatRoom.lastMessage?['text'] ?? 'Start a conversation';
//     final isFromMe = chatRoom.lastMessage?['senderId'] == currentUserId;
//
//     final unreadCount = chatRoom.unreadCount?[currentUserId] ?? 0;
//     final hasUnread = unreadCount > 0;
//
//     return Container(
//       decoration: BoxDecoration(
//         color: themeProvider.isDarkMode ? AppColors.darkCard : Colors.white,
//         borderRadius: BorderRadius.circular(25.r),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.1),
//             blurRadius: 20.r,
//             offset: const Offset(0, 8),
//           ),
//         ],
//       ),
//       child: Material(
//         color: Colors.transparent,
//         child: InkWell(
//           borderRadius: BorderRadius.circular(25.r),
//           onTap: () => _navigateToChatScreen(context, chatRoom),
//           child: Padding(
//             padding: EdgeInsets.all(20.w),
//             child: Row(
//               children: [
//                 _buildEnhancedUserAvatar(otherUser),
//                 SizedBox(width: 16.w),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Row(
//                         children: [
//                           Expanded(
//                             child: Text(
//                               otherUser.name,
//                               style: TextStyle(
//                                 color: themeProvider.isDarkMode
//                                     ? AppColors.darkText
//                                     : AppColors.darkBlue,
//                                 fontSize: 18.sp,
//                                 fontWeight: FontWeight.bold,
//                               ),
//                               overflow: TextOverflow.ellipsis,
//                             ),
//                           ),
//                           if (hasUnread) ...[
//                             _buildEnhancedUnreadCounter(unreadCount),
//                             SizedBox(width: 8.w),
//                           ],
//                           _buildChatItemMenu(chatRoom, otherUser),
//                           SizedBox(width: 8.w),
//                           Text(
//                             _formatTime(chatRoom.updatedAt),
//                             style: TextStyle(
//                               color: themeProvider.isDarkMode
//                                   ? AppColors.darkText.withOpacity(0.6)
//                                   : Colors.grey.shade600,
//                               fontSize: 12.sp,
//                               fontWeight: hasUnread
//                                   ? FontWeight.w600
//                                   : FontWeight.normal,
//                             ),
//                           ),
//                         ],
//                       ),
//                       SizedBox(height: 8.h),
//                       Row(
//                         children: [
//                           Expanded(
//                             child: Text(
//                               isFromMe ? 'You: $lastMessage' : lastMessage,
//                               style: TextStyle(
//                                 color: hasUnread
//                                     ? (themeProvider.isDarkMode
//                                     ? AppColors.darkText
//                                     : AppColors.darkBlue)
//                                     : (themeProvider.isDarkMode
//                                     ? AppColors.darkText.withOpacity(0.6)
//                                     : Colors.grey.shade600),
//                                 fontSize: 14.sp,
//                                 fontWeight: hasUnread
//                                     ? FontWeight.w600
//                                     : FontWeight.normal,
//                               ),
//                               overflow: TextOverflow.ellipsis,
//                               maxLines: 1,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildChatItemMenu(ChatRoom chatRoom, ChatUser otherUser) {
//     return PopupMenuButton<String>(
//       onSelected: (value) =>
//           _handleChatItemMenuSelection(value, chatRoom, otherUser),
//       itemBuilder: (BuildContext context) => [
//         PopupMenuItem<String>(
//           value: 'delete',
//           child: Row(
//             children: [
//               Icon(
//                 Icons.delete_outline_rounded,
//                 color: Colors.red.shade400,
//                 size: 20.sp,
//               ),
//               SizedBox(width: 8.w),
//               Text(
//                 'Delete Chat',
//                 style: TextStyle(
//                   color: Colors.red.shade400,
//                   fontWeight: FontWeight.w500,
//                   fontSize: 14.sp,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ],
//       icon: Container(
//         padding: EdgeInsets.all(4.w),
//         decoration: BoxDecoration(
//           color: Colors.transparent,
//           borderRadius: BorderRadius.circular(8.r),
//         ),
//         child: Icon(
//           Icons.more_vert_rounded,
//           color: Colors.grey.shade500,
//           size: 18.sp,
//         ),
//       ),
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15.r)),
//       elevation: 4,
//       padding: EdgeInsets.zero,
//     );
//   }
//
//   void _handleChatItemMenuSelection(
//       String value,
//       ChatRoom chatRoom,
//       ChatUser otherUser,
//       ) {
//     switch (value) {
//       case 'delete':
//         _showDeleteConfirmation(chatRoom, otherUser);
//         break;
//     }
//   }
//
//   void _showDeleteConfirmation(ChatRoom chatRoom, ChatUser otherUser) {
//     showDialog(
//       context: context,
//       builder: (BuildContext context) {
//         final themeProvider = Provider.of<AppThemeProvider>(context);
//
//         return AlertDialog(
//           backgroundColor: themeProvider.isDarkMode
//               ? AppColors.darkCard
//               : Colors.white,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(20.r),
//           ),
//           title: Text(
//             'Delete Chat?',
//             style: TextStyle(
//               color: themeProvider.isDarkMode
//                   ? AppColors.darkText
//                   : AppColors.darkBlue,
//               fontWeight: FontWeight.bold,
//               fontSize: 18.sp,
//             ),
//           ),
//           content: Text(
//             'This will permanently delete your chat history with ${otherUser.name}. This action cannot be undone.',
//             style: TextStyle(
//               color: themeProvider.isDarkMode
//                   ? AppColors.darkText.withOpacity(0.7)
//                   : Colors.grey.shade600,
//               fontSize: 14.sp,
//             ),
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(context),
//               child: Text(
//                 'Cancel',
//                 style: TextStyle(
//                   color: themeProvider.isDarkMode
//                       ? AppColors.darkText.withOpacity(0.6)
//                       : Colors.grey.shade600,
//                   fontSize: 14.sp,
//                 ),
//               ),
//             ),
//             TextButton(
//               onPressed: () {
//                 Navigator.pop(context);
//                 _deleteChat(chatRoom);
//               },
//               child: Text(
//                 'Delete',
//                 style: TextStyle(
//                   color: Colors.red.shade400,
//                   fontWeight: FontWeight.w600,
//                   fontSize: 14.sp,
//                 ),
//               ),
//             ),
//           ],
//         );
//       },
//     );
//   }
//
//   void _deleteChat(ChatRoom chatRoom) {
//     try {
//       if (currentUserId != null) {
//         context.read<ChatCubit>().deleteChatForMe(chatRoom.id);
//
//
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Row(
//               children: [
//                 Icon(Icons.delete_rounded, color: Colors.white, size: 20.sp),
//                 SizedBox(width: 8.w),
//                 Text(
//                   'Chat deleted successfully',
//                   style: TextStyle(color: Colors.white, fontSize: 14.sp),
//                 ),
//               ],
//             ),
//             backgroundColor: Colors.green,
//             behavior: SnackBarBehavior.floating,
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(15.r),
//             ),
//             margin: EdgeInsets.all(16.w),
//             duration: const Duration(seconds: 2),
//           ),
//         );
//       }
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Row(
//             children: [
//               Icon(Icons.error_rounded, color: Colors.white, size: 20.sp),
//               SizedBox(width: 8.w),
//               Text(
//                 'Failed to delete chat',
//                 style: TextStyle(color: Colors.white, fontSize: 14.sp),
//               ),
//             ],
//           ),
//           backgroundColor: Colors.red,
//           behavior: SnackBarBehavior.floating,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(15.r),
//           ),
//           margin: EdgeInsets.all(16.w),
//           duration: const Duration(seconds: 3),
//         ),
//       );
//     }
//   }
//
//   Widget _buildEnhancedUnreadCounter(int count) {
//     return Badge.count(count: count,backgroundColor: AppColors.primaryColor,);
//   }
//
//   ImageProvider? _getProfileImage(dynamic user) {
//     if (user.profileImageBase64 != null &&
//         user.profileImageBase64!.isNotEmpty) {
//       try {
//         final bytes = base64Decode(user.profileImageBase64);
//         return MemoryImage(bytes);
//       } catch (e) {
//         print('❌ [Home] Error decoding base64 image: $e');
//       }
//     }
//     return null;
//   }
//
//   Widget _buildEnhancedSkillSection(
//       String title,
//       List<String> skills,
//       AppThemeProvider themeProvider,
//       ) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           title,
//           style: TextStyle(
//             color: themeProvider.isDarkMode
//                 ? AppColors.darkText
//                 : AppColors.darkBlue,
//             fontSize: 16,
//             fontWeight: FontWeight.w600,
//           ),
//         ),
//         const SizedBox(height: 12),
//         Wrap(
//           spacing: 10,
//           runSpacing: 8,
//           children: skills.take(6).map((skill) {
//             return Container(
//               padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
//               decoration: BoxDecoration(
//                 gradient: const LinearGradient(
//                   colors: [AppColors.primaryColor, AppColors.secondaryColor],
//                   begin: Alignment.topLeft,
//                   end: Alignment.bottomRight,
//                 ),
//                 borderRadius: BorderRadius.circular(20),
//               ),
//               child: Text(
//                 skill,
//                 style: const TextStyle(
//                   color: Colors.white,
//                   fontSize: 12,
//                   fontWeight: FontWeight.w500,
//                 ),
//               ),
//             );
//           }).toList(),
//         ),
//       ],
//     );
//   }
//
//   void _showEnhancedUserProfile(
//       BuildContext context,
//       ChatUser user, [
//         ChatRoom? chatRoom,
//       ]) {
//     final themeProvider = Provider.of<AppThemeProvider>(context, listen: false);
//     final imageProvider = _getProfileImage(user);
//
//     showDialog(
//       context: context,
//       builder: (context) {
//         return Dialog(
//           backgroundColor: Colors.transparent,
//           insetPadding: const EdgeInsets.all(20),
//           child: Container(
//             decoration: BoxDecoration(
//               color: themeProvider.isDarkMode
//                   ? AppColors.darkCard
//                   : Colors.white,
//               borderRadius: BorderRadius.circular(30),
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.black.withOpacity(0.2),
//                   blurRadius: 30,
//                   offset: const Offset(0, 10),
//                 ),
//               ],
//             ),
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 // Header with gradient
//                 Container(
//                   height: 140,
//                   decoration: const BoxDecoration(
//                     gradient: LinearGradient(
//                       colors: [
//                         AppColors.primaryColor,
//                         AppColors.secondaryColor,
//                       ],
//                       begin: Alignment.topLeft,
//                       end: Alignment.bottomRight,
//                     ),
//                     borderRadius: BorderRadius.vertical(
//                       top: Radius.circular(30),
//                     ),
//                   ),
//                   child: Center(
//                     child: Container(
//                       width: 120,
//                       height: 120,
//                       decoration: BoxDecoration(
//                         shape: BoxShape.circle,
//                         color: themeProvider.isDarkMode
//                             ? AppColors.darkCard
//                             : Colors.white,
//                         border: Border.all(
//                           color: themeProvider.isDarkMode
//                               ? AppColors.darkCard
//                               : Colors.white,
//                           width: 4,
//                         ),
//                         boxShadow: [
//                           BoxShadow(
//                             color: Colors.black.withOpacity(0.2),
//                             blurRadius: 15,
//                             offset: const Offset(0, 5),
//                           ),
//                         ],
//                       ),
//                       child: ClipOval(
//                         child: imageProvider != null
//                             ? Image(
//                           image: imageProvider,
//                           fit: BoxFit.cover,
//                           errorBuilder: (context, error, stackTrace) {
//                             return Container(
//                               decoration: const BoxDecoration(
//                                 gradient: LinearGradient(
//                                   colors: [
//                                     AppColors.primaryColor,
//                                     AppColors.secondaryColor,
//                                   ],
//                                   begin: Alignment.topLeft,
//                                   end: Alignment.bottomRight,
//                                 ),
//                                 shape: BoxShape.circle,
//                               ),
//                               child: Icon(
//                                 Icons.person,
//                                 color: Colors.white,
//                                 size: 50,
//                               ),
//                             );
//                           },
//                         )
//                             : Container(
//                           decoration: const BoxDecoration(
//                             gradient: LinearGradient(
//                               colors: [
//                                 AppColors.primaryColor,
//                                 AppColors.secondaryColor,
//                               ],
//                               begin: Alignment.topLeft,
//                               end: Alignment.bottomRight,
//                             ),
//                             shape: BoxShape.circle,
//                           ),
//                           child: Icon(
//                             Icons.person,
//                             color: Colors.white,
//                             size: 50,
//                           ),
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//
//                 // User info
//                 Padding(
//                   padding: const EdgeInsets.all(24),
//                   child: Column(
//                     children: [
//                       Text(
//                         user.name,
//                         style: TextStyle(
//                           color: themeProvider.isDarkMode
//                               ? AppColors.darkText
//                               : AppColors.darkBlue,
//                           fontSize: 26,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                       const SizedBox(height: 8),
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           Container(
//                             width: 10,
//                             height: 10,
//                             decoration: BoxDecoration(
//                               color: user.isOnline ? Colors.green : Colors.grey,
//                               shape: BoxShape.circle,
//                             ),
//                           ),
//                           const SizedBox(width: 8),
//                           Text(
//                             user.statusText,
//                             style: TextStyle(
//                               color: themeProvider.isDarkMode
//                                   ? AppColors.darkText.withOpacity(0.6)
//                                   : Colors.grey.shade600,
//                               fontSize: 14,
//                             ),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 24),
//
//                       if (user.skillsToTeach.isNotEmpty) ...[
//                         _buildEnhancedSkillSection(
//                           'Skills to Teach',
//                           user.skillsToTeach,
//                           themeProvider,
//                         ),
//                         const SizedBox(height: 20),
//                       ],
//
//                       if (user.skillsToLearn.isNotEmpty) ...[
//                         _buildEnhancedSkillSection(
//                           'Skills to Learn',
//                           user.skillsToLearn,
//                           themeProvider,
//                         ),
//                         const SizedBox(height: 24),
//                       ],
//
//                       // Action buttons
//                       Row(
//                         children: [
//                           Expanded(
//                             child: OutlinedButton(
//                               onPressed: () => Navigator.pop(context),
//                               style: OutlinedButton.styleFrom(
//                                 foregroundColor: AppColors.primaryColor,
//                                 padding: const EdgeInsets.symmetric(
//                                   vertical: 16,
//                                 ),
//                                 shape: RoundedRectangleBorder(
//                                   borderRadius: BorderRadius.circular(15),
//                                 ),
//                                 side: BorderSide(color: AppColors.primaryColor),
//                               ),
//                               child: Text(
//                                 'Close',
//                                 style: TextStyle(
//                                   fontSize: 16,
//                                   color: AppColors.primaryColor,
//                                 ),
//                               ),
//                             ),
//                           ),
//                           const SizedBox(width: 12),
//                           Expanded(
//                             child: ElevatedButton(
//                               onPressed: () {
//                                 Navigator.pop(context);
//                                 _startChatWithPerson(user);
//                               },
//                               style: ElevatedButton.styleFrom(
//                                 backgroundColor: AppColors.primaryColor,
//                                 foregroundColor: Colors.white,
//                                 padding: const EdgeInsets.symmetric(
//                                   vertical: 16,
//                                 ),
//                                 shape: RoundedRectangleBorder(
//                                   borderRadius: BorderRadius.circular(15),
//                                 ),
//                                 elevation: 2,
//                               ),
//                               child: const Text(
//                                 'Message',
//                                 style: TextStyle(fontSize: 16),
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ).animate().scale(duration: 400.ms, curve: Curves.easeOutBack);
//       },
//     );
//   }
//
//   Widget _buildEnhancedUserAvatar(ChatUser otherUser) {
//     final themeProvider = Provider.of<AppThemeProvider>(context);
//     final imageProvider = _getProfileImage(otherUser);
//
//     return Stack(
//       children: [
//         GestureDetector(
//           onTap: () => _showEnhancedUserProfile(context, otherUser),
//           child: Container(
//             width: 65.r,
//             height: 65.r,
//             decoration: BoxDecoration(
//               shape: BoxShape.circle,
//               border: Border.all(
//                 color: AppColors.primaryColor.withOpacity(0.3),
//                 width: 3.w,
//               ),
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.black.withOpacity(0.2),
//                   blurRadius: 10.r,
//                   offset: const Offset(0, 4),
//                 ),
//               ],
//             ),
//             child: ClipOval(
//               child: imageProvider != null
//                   ? Image(
//                 image: imageProvider,
//                 fit: BoxFit.cover,
//                 errorBuilder: (context, error, stackTrace) {
//                   return _buildDefaultAvatar(themeProvider);
//                 },
//               )
//                   : _buildDefaultAvatar(themeProvider),
//             ),
//           ),
//         ),
//         if (otherUser.isOnline)
//           Positioned(
//             bottom: 2.h,
//             right: 2.w,
//             child: Container(
//               width: 16.r,
//               height: 16.r,
//               decoration: BoxDecoration(
//                 color: Colors.green,
//                 shape: BoxShape.circle,
//                 border: Border.all(
//                   color: themeProvider.isDarkMode
//                       ? AppColors.darkCard
//                       : Colors.white,
//                   width: 2.w,
//                 ),
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.green.withOpacity(0.5),
//                     blurRadius: 4.r,
//                   ),
//                 ],
//               ),
//             ),
//           ),
//       ],
//     );
//   }
//
//   void _navigateToChatScreen(BuildContext context, ChatRoom chatRoom) {
//     // Get cubit reference before navigation to avoid context issues
//     final chatCubit = context.read<ChatCubit>();
//
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (context) => ChatScreen(chatRoom: chatRoom),
//       ),
//     ).then((_) {
//       // Refresh chat list when returning from chat screen
//       // Check if widget is still mounted before using setState or accessing context
//       if (mounted && currentUserId != null) {
//         chatCubit.loadChatRooms();
//       }
//     });
//   }
//   String? _loadingPersonId;
//
//   void _showAllConnectedPeople() {
//     _showAllPeopleDialog();
//   }
//
//   void _showAllPeopleDialog() {
//     final themeProvider = Provider.of<AppThemeProvider>(context, listen: false);
//
//     showDialog(
//       context: context,
//       builder: (context) {
//         final dialog = Dialog(
//           backgroundColor: Colors.transparent,
//           insetPadding: EdgeInsets.all(20.w),
//           child: Container(
//             decoration: BoxDecoration(
//               color: themeProvider.isDarkMode
//                   ? AppColors.darkCard
//                   : Colors.white,
//               borderRadius: BorderRadius.circular(30.r),
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.black.withOpacity(0.3),
//                   blurRadius: 30.r,
//                   offset: const Offset(0, 10),
//                 ),
//               ],
//             ),
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 // Header
//                 Container(
//                   height: 80.h,
//                   decoration: BoxDecoration(
//                     gradient: themeProvider.isDarkMode
//                         ? LinearGradient(
//                       colors: [
//                         AppColors.darkSurface,
//                         AppColors.darkBackground,
//                       ],
//                       begin: Alignment.topLeft,
//                       end: Alignment.bottomRight,
//                     )
//                         : const LinearGradient(
//                       colors: [
//                         AppColors.primaryColor,
//                         AppColors.secondaryColor,
//                       ],
//                       begin: Alignment.topLeft,
//                       end: Alignment.bottomRight,
//                     ),
//                     borderRadius: const BorderRadius.vertical(
//                       top: Radius.circular(30),
//                     ),
//                   ),
//                   child: Center(
//                     child: Text(
//                       'All Connected People',
//                       style: TextStyle(
//                         color: Colors.white,
//                         fontSize: 20.sp,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ),
//                 ),
//
//                 // Content
//                 Expanded(child: _buildConnectedPeopleList()),
//
//                 // Close Button
//                 Padding(
//                   padding: EdgeInsets.all(20.w),
//                   child: SizedBox(
//                     width: double.infinity,
//                     child: ElevatedButton(
//                       onPressed: () => Navigator.pop(context),
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: AppColors.primaryColor,
//                         foregroundColor: Colors.white,
//                         padding: EdgeInsets.symmetric(vertical: 16.h),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(15.r),
//                         ),
//                         elevation: 2,
//                       ),
//                       child: Text('Close', style: TextStyle(fontSize: 16.sp)),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         );
//
//         // Apply animation to the dialog widget
//         return dialog.animate().scale(
//           duration: 400.ms,
//           curve: Curves.easeOutBack,
//         );
//       },
//     );
//   }
//
//   Widget _buildConnectedPeopleList() {
//     return FutureBuilder<List<ChatUser>>(
//       future: _loadConnectedPeople(),
//       builder: (context, snapshot) {
//         if (snapshot.connectionState == ConnectionState.waiting) {
//           return _buildLoadingState();
//         }
//
//         if (snapshot.hasError) {
//           print('❌ Error in FutureBuilder: ${snapshot.error}');
//           return _buildErrorState(snapshot.error.toString());
//         }
//
//         final connectedPeople = snapshot.data ?? [];
//
//         print('📊 Displaying ${connectedPeople.length} connected people');
//
//         if (connectedPeople.isEmpty) {
//           return _buildNoConnectedPeopleState();
//         }
//
//         return ListView.builder(
//           padding: EdgeInsets.all(20.w),
//           itemCount: connectedPeople.length,
//           itemBuilder: (context, index) {
//             final person = connectedPeople[index];
//             return _buildConnectedPersonListItem(context, person);
//           },
//         );
//       },
//     );
//   }
//
//   Future<List<ChatUser>> _loadConnectedPeople() async {
//     try {
//       final chatCubit = context.read<ChatCubit>();
//       final connectedPeople = await chatCubit.getConnectedPeople();
//       print('🎯 Loaded ${connectedPeople.length} connected people');
//       return connectedPeople;
//     } catch (e) {
//       print('❌ Error loading connected people: $e');
//       // Fallback: Extract from existing chat rooms
//       final state = context.read<ChatCubit>().state;
//       if (state is ChatRoomsLoaded) {
//         final connectedPeople = <String, ChatUser>{};
//         for (final chatRoom in state.chatRooms) {
//           final otherUser = _getOtherUser(chatRoom, currentUserId ?? '');
//           if (!connectedPeople.containsKey(otherUser.id) &&
//               otherUser.id != 'unknown') {
//             connectedPeople[otherUser.id] = otherUser;
//           }
//         }
//         print(
//           '🔄 Fallback: Found ${connectedPeople.length} people from chat rooms',
//         );
//         return connectedPeople.values.toList();
//       }
//
//       return [];
//     }
//   }
//
//   Widget _buildLoadingState() {
//     return Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           CircularProgressIndicator(),
//           SizedBox(height: 16.h),
//           Text(
//             'Loading connected people...',
//             style: TextStyle(fontSize: 14.sp),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildErrorState(String error) {
//     return Center(
//       child: Padding(
//         padding: EdgeInsets.all(20.w),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(Icons.error_outline, color: Colors.red, size: 50.sp),
//             SizedBox(height: 16.h),
//             Text(
//               'Error loading connections',
//               style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
//             ),
//             SizedBox(height: 8.h),
//             Text(
//               error,
//               textAlign: TextAlign.center,
//               style: TextStyle(fontSize: 14.sp),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildNoConnectedPeopleState() {
//     final themeProvider = Provider.of<AppThemeProvider>(context);
//
//     return Center(
//       child: Padding(
//         padding: EdgeInsets.all(40.w),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(
//               Icons.people_outline_rounded,
//               size: 60.sp,
//               color: themeProvider.isDarkMode
//                   ? AppColors.darkText.withOpacity(0.5)
//                   : Colors.grey.shade400,
//             ),
//             SizedBox(height: 16.h),
//             Text(
//               'No connections yet',
//               style: TextStyle(
//                 color: themeProvider.isDarkMode
//                     ? AppColors.darkText
//                     : AppColors.darkBlue,
//                 fontSize: 18.sp,
//                 fontWeight: FontWeight.w600,
//               ),
//               textAlign: TextAlign.center,
//             ),
//             SizedBox(height: 8.h),
//             Text(
//               'Connect with people to start chatting',
//               style: TextStyle(
//                 color: themeProvider.isDarkMode
//                     ? AppColors.darkText.withOpacity(0.6)
//                     : Colors.grey.shade600,
//                 fontSize: 14.sp,
//               ),
//               textAlign: TextAlign.center,
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildConnectedPersonListItem(BuildContext context, ChatUser person) {
//     final themeProvider = Provider.of<AppThemeProvider>(context);
//     final imageProvider = _getProfileImage(person);
//
//     return Container(
//       margin: EdgeInsets.only(bottom: 12.h),
//       decoration: BoxDecoration(
//         color: themeProvider.isDarkMode
//             ? AppColors.darkSurface
//             : Colors.grey.shade50,
//         borderRadius: BorderRadius.circular(20.r),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.1),
//             blurRadius: 8.r,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: ListTile(
//         leading: Container(
//           width: 50.r,
//           height: 50.r,
//           decoration: BoxDecoration(
//             shape: BoxShape.circle,
//             border: Border.all(
//               color: AppColors.primaryColor.withOpacity(0.3),
//               width: 2.w,
//             ),
//           ),
//           child: ClipOval(
//             child: imageProvider != null
//                 ? Image(
//               image: imageProvider,
//               fit: BoxFit.cover,
//               errorBuilder: (context, error, stackTrace) {
//                 return Container(
//                   decoration: const BoxDecoration(
//                     gradient: LinearGradient(
//                       colors: [
//                         AppColors.primaryColor,
//                         AppColors.secondaryColor,
//                       ],
//                       begin: Alignment.topLeft,
//                       end: Alignment.bottomRight,
//                     ),
//                     shape: BoxShape.circle,
//                   ),
//                   child: Icon(
//                     Icons.person,
//                     color: Colors.white,
//                     size: 24.sp,
//                   ),
//                 );
//               },
//             )
//                 : Container(
//               decoration: const BoxDecoration(
//                 gradient: LinearGradient(
//                   colors: [
//                     AppColors.primaryColor,
//                     AppColors.secondaryColor,
//                   ],
//                   begin: Alignment.topLeft,
//                   end: Alignment.bottomRight,
//                 ),
//                 shape: BoxShape.circle,
//               ),
//               child: Icon(Icons.person, color: Colors.white, size: 24.sp),
//             ),
//           ),
//         ),
//         title: Text(
//           person.name,
//           style: TextStyle(
//             color: themeProvider.isDarkMode
//                 ? AppColors.darkText
//                 : AppColors.darkBlue,
//             fontWeight: FontWeight.w600,
//             fontSize: 16.sp,
//           ),
//         ),
//         subtitle: Text(
//           _getUserStatusText(person),
//           style: TextStyle(
//             color: themeProvider.isDarkMode
//                 ? AppColors.darkText.withOpacity(0.6)
//                 : Colors.grey.shade600,
//             fontSize: 12.sp,
//           ),
//         ),
//         trailing: _isLoadingChat && person.id == _loadingPersonId
//             ? SizedBox(
//           width: 20.r,
//           height: 20.r,
//           child: CircularProgressIndicator(
//             strokeWidth: 2.r,
//             color: AppColors.primaryColor,
//           ),
//         )
//             : Container(
//           width: 10.r,
//           height: 10.r,
//           decoration: BoxDecoration(
//             color: person.isOnline ? Colors.green : Colors.grey,
//             shape: BoxShape.circle,
//           ),
//         ),
//         onTap: () {
//           _loadingPersonId = person.id;
//           Navigator.pop(context); // Close the dialog first
//           _startChatWithPerson(person);
//         },
//       ),
//     );
//   }
//
//   String _getUserStatusText(ChatUser user) {
//     if (user.isOnline) {
//       return 'Online';
//     }
//
//     if (user.lastSeen != null) {
//       return 'Last seen ${_formatLastSeen(user.lastSeen!)}';
//     }
//
//     return 'Offline';
//   }
//
//   String _formatLastSeen(DateTime lastSeen) {
//     final now = DateTime.now();
//     final difference = now.difference(lastSeen);
//
//     if (difference.inSeconds < 60) {
//       return 'just now';
//     } else if (difference.inMinutes < 60) {
//       final minutes = difference.inMinutes;
//       return '$minutes ${minutes == 1 ? 'minute' : 'minutes'} ago';
//     } else if (difference.inHours < 24) {
//       final hours = difference.inHours;
//       return '$hours ${hours == 1 ? 'hour' : 'hours'} ago';
//     } else if (difference.inDays < 7) {
//       final days = difference.inDays;
//       return '$days ${days == 1 ? 'day' : 'days'} ago';
//     } else if (difference.inDays < 30) {
//       final weeks = (difference.inDays / 7).floor();
//       return '$weeks ${weeks == 1 ? 'week' : 'weeks'} ago';
//     } else {
//       final months = (difference.inDays / 30).floor();
//       return '$months ${months == 1 ? 'month' : 'months'} ago';
//     }
//   }
//
//   Future<void> _startChatWithPerson(ChatUser person) async {
//     try {
//       if (_isLoadingChat) return;
//
//       setState(() {
//         _isLoadingChat = true;
//         _loadingPersonId = person.id;
//       });
//
//       print('🚀 Getting or creating chat room with ${person.name} (${person.id})');
//
//       // Get current user ID
//       final authState = context.read<AuthCubit>().state;
//       final currentUserId = authState is AuthAuthenticated ? authState.user.id : null;
//
//       if (currentUserId == null) {
//         throw Exception('User not authenticated');
//       }
//
//       // Use getOrCreateChatRoom - it checks Firestore directly
//       // If room exists, it returns the existing roomId (no creation)
//       // If room doesn't exist, it creates a new room
//       final chatCubit = context.read<ChatCubit>();
//       final chatRoom = await chatCubit.getOrCreateChatRoom(person.id);
//
//       if (chatRoom == null) {
//         throw Exception('Failed to get or create chat room');
//       }
//
//       print('✅ Chat room ready: ${chatRoom.id}');
//
//       setState(() {
//         _isLoadingChat = false;
//         _loadingPersonId = null;
//       });
//
//       // Reload chat rooms - the stream will automatically update the UI
//       // If it's a new room, it will appear. If it's existing, the list will refresh
//       chatCubit.loadChatRooms();
//
//       // Don't navigate - just get/create the room and let it appear in the chat list
//       // User can click on the room to navigate to chat screen
//
//     } catch (e, stackTrace) {
//       print('❌ Error getting/creating chat room: $e');
//       print('Stack trace: $stackTrace');
//
//       setState(() {
//         _isLoadingChat = false;
//         _loadingPersonId = null;
//       });
//
//       _showErrorSnackBar(context, 'Failed to get or create chat room. Please try again.');
//     }
//   }
//
//   Future<Map<String, dynamic>> _getCurrentUserData() async {
//     final authState = context.read<AuthCubit>().state;
//     if (authState is AuthAuthenticated) {
//       return {
//         'id': authState.user.id,
//         'name': authState.user.username ?? 'Current User',
//         'email': authState.user.email ?? '',
//         'isOnline': true,
//         'lastSeen': DateTime.now(),
//       };
//     }
//     return {};
//   }
//
//   void _showErrorSnackBar(BuildContext context, String message) {
//     final themeProvider = Provider.of<AppThemeProvider>(context, listen: false);
//
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Row(
//           children: [
//             Icon(Icons.error_outline_rounded, color: Colors.red, size: 20.sp),
//             SizedBox(width: 8.w),
//             Expanded(
//               child: Text(
//                 message,
//                 style: TextStyle(
//                   color: themeProvider.isDarkMode
//                       ? AppColors.darkText
//                       : Colors.white,
//                   fontSize: 14.sp,
//                 ),
//               ),
//             ),
//           ],
//         ),
//         backgroundColor: themeProvider.isDarkMode
//             ? AppColors.darkCard
//             : Colors.red.shade100,
//         behavior: SnackBarBehavior.floating,
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(15.r),
//         ),
//         margin: EdgeInsets.all(16.w),
//         duration: const Duration(seconds: 3),
//       ),
//     );
//   }
//
//   void _findMatches() {
//     Navigator.pushAndRemoveUntil(
//       context,
//       MaterialPageRoute(
//         builder: (context) => const BottomNavigation(initialIndex: 2),
//       ),
//           (route) => false,
//     );
//   }
//
//   void _showEnhancedErrorSnackBar(BuildContext context, String message) {
//     final themeProvider = Provider.of<AppThemeProvider>(context, listen: false);
//
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Row(
//           children: [
//             Container(
//               width: 30.r,
//               height: 30.r,
//               decoration: BoxDecoration(
//                 color: themeProvider.isDarkMode
//                     ? AppColors.darkCard
//                     : Colors.white,
//                 shape: BoxShape.circle,
//               ),
//               child: Icon(
//                 Icons.error_outline_rounded,
//                 color: Colors.red,
//                 size: 20.sp,
//               ),
//             ),
//             SizedBox(width: 12.w),
//             Expanded(
//               child: Text(
//                 message,
//                 style: TextStyle(
//                   color: themeProvider.isDarkMode
//                       ? AppColors.darkText
//                       : Colors.white,
//                   fontSize: 14.sp,
//                   fontWeight: FontWeight.w500,
//                 ),
//               ),
//             ),
//           ],
//         ),
//         backgroundColor: Colors.red,
//         behavior: SnackBarBehavior.floating,
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(15.r),
//         ),
//         margin: EdgeInsets.all(16.w),
//         elevation: 5,
//       ),
//     );
//   }
//
//   ChatUser _getOtherUser(ChatRoom chatRoom, String currentUserId) {
//     try {
//       final otherUserId = chatRoom.getOtherUserId(currentUserId);
//       final rawUserData = chatRoom.participantData[otherUserId];
//
//       // Convert to Map<String, dynamic> to avoid type casting issues
//       final userData = rawUserData != null
//           ? Map<String, dynamic>.from(rawUserData as Map)
//           : <String, dynamic>{};
//
//       final user = ChatUser.fromFirestore(userData, otherUserId);
//       print('👤 Loaded user: ${user.name}  - Online: ${user.isOnline}');
//       return user;
//     } catch (e) {
//       print('❌ Error getting other user: $e');
//       return ChatUser(
//         id: 'unknown',
//         name: 'Unknown User',
//         email: '',
//       );
//     }
//   }
//
//   String _formatTime(DateTime dateTime) {
//     final now = DateTime.now();
//     final difference = now.difference(dateTime);
//
//     if (difference.inDays > 0) {
//       return '${difference.inDays}d';
//     } else if (difference.inHours > 0) {
//       return '${difference.inHours}h';
//     } else if (difference.inMinutes > 0) {
//       return '${difference.inMinutes}m';
//     } else {
//       return 'now';
//     }
//   }
//
//   @override
//   void dispose() {
//     _scrollController.removeListener(_onScroll);
//     _scrollController.dispose();
//     super.dispose();
//   }
// }
