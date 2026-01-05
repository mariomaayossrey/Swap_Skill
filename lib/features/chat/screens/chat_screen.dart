// import 'dart:convert';
// // removed unused import
//
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:flutter_animate/flutter_animate.dart';
// import 'package:provider/provider.dart';
// import 'package:swapskill/core/constants/colors.dart';
// import '../../../core/providers/theme_provider.dart';
// import '../cubit/chat_cubit.dart';
// import '../models/ChatRoom.dart';
// import '../models/Message.dart';
// import '../models/ChatUser.dart';
// import '../repositories/ChatRepositoryImp.dart';
// import '../widgets/message_bubble.dart';
//
// class ChatScreen extends StatefulWidget {
//   final ChatRoom chatRoom;
//
//   const ChatScreen({Key? key, required this.chatRoom}) : super(key: key);
//
//   @override
//   _ChatScreenState createState() => _ChatScreenState();
// }
//
// class _ChatScreenState extends State<ChatScreen> {
//   final TextEditingController _messageController = TextEditingController();
//   final ScrollController _scrollController = ScrollController();
//   final FocusNode _focusNode = FocusNode();
//   bool _isTyping = false;
//   bool _showScrollToBottom = false;
//   bool _userScrolled = false;
//   double _lastScrollPosition = 0;
//   // Local cache of messages to preserve UI across transient cubit states
//   List<Message> _messagesCache = [];
//
//   // Helper to apply opacity without using the deprecated withOpacity API
//   Color _withOpacity(Color color, double opacity) {
//     return color.withAlpha((opacity * 255).round().clamp(0, 255));
//   }
//
//   @override
//   void initState() {
//     super.initState();
//
//     // Load chat messages
//     context.read<ChatCubit>().loadMessages(widget.chatRoom.id);
//
//     // Scroll listener - only show scroll-to-bottom button when user scrolls up
//     _scrollController.addListener(() {
//       final maxScroll = _scrollController.position.maxScrollExtent;
//       final currentScroll = _scrollController.position.pixels;
//       final threshold = 100.0;
//
//       // Show scroll-to-bottom button when not at bottom and user has scrolled
//       final shouldShow = (maxScroll - currentScroll) > threshold;
//
//       if (shouldShow != _showScrollToBottom) {
//         setState(() => _showScrollToBottom = shouldShow);
//       }
//
//       // Detect user scrolling by comparing current and last position
//       if ((currentScroll - _lastScrollPosition).abs() > 10) {
//         _userScrolled = true;
//       }
//       _lastScrollPosition = currentScroll;
//       ChatRepository().markMessagesAsRead(widget.chatRoom.id);
//     });
//
//     // Typing detection
//     _messageController.addListener(() {
//       final isTyping = _messageController.text.isNotEmpty;
//       if (isTyping != _isTyping) {
//         setState(() {
//           _isTyping = isTyping;
//         });
//       }
//     });
//   }
//
//   void _sendMessage() {
//     final text = _messageController.text.trim();
//     if (text.isNotEmpty) {
//       context.read<ChatCubit>().sendMessage(widget.chatRoom.id, text);
//       _messageController.clear();
//
//       // Only auto-scroll if user hasn't manually scrolled up
//       if (!_userScrolled) {
//         _scrollToBottom();
//       }
//     }
//   }
//
//   void _scrollToBottom() {
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       if (_scrollController.hasClients) {
//         _scrollController.animateTo(
//           _scrollController.position.maxScrollExtent,
//           duration: const Duration(milliseconds: 300),
//           curve: Curves.easeOut,
//         ).then((_) {
//           // Reset user scroll flag when we programmatically scroll to bottom
//           _userScrolled = false;
//         });
//       }
//     });
//   }
//
//   ChatUser _getOtherUser() {
//     final currentUserId = ChatUser.getCurrentUserId();
//     final otherUserId = widget.chatRoom.getOtherUserId(currentUserId);
//
//     if (otherUserId.isEmpty) {
//       return ChatUser(
//         id: 'unknown',
//         name: 'Unknown User',
//         email: '',
//         profileImageBase64: null,
//         skillsToTeach: [],
//         skillsToLearn: [],
//         lastSeen: null,
//         isOnline: false,
//       );
//     }
//
//     final rawUserData = widget.chatRoom.participantData[otherUserId];
//     // Convert to Map<String, dynamic> to avoid type casting issues
//     final userData = rawUserData != null
//         ? Map<String, dynamic>.from(rawUserData as Map)
//         : <String, dynamic>{};
//
//     return ChatUser.fromFirestore(userData, otherUserId);
//   }
//
//   // Profile image handler - same as in chat list
//   ImageProvider? _getProfileImage(dynamic user) {
//     // Priority 1: Base64 image
//     if (user.profileImageBase64 != null && user.profileImageBase64!.isNotEmpty) {
//       try {
//         print('🖼️ [ChatScreen] Loading profile image from base64');
//         final bytes = base64Decode(user.profileImageBase64!);
//         return MemoryImage(bytes);
//       } catch (e) {
//         print('❌ [ChatScreen] Error decoding base64 image: $e');
//       }
//     }
//     return null;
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
//         size: 28,
//       ),
//     );
//   }
//
//   Widget _buildEnhancedLoadingState() {
//     final themeProvider = Provider.of<AppThemeProvider>(context, listen: false);
//
//     return Scaffold(
//       body: Container(
//         width: double.infinity,
//         height: double.infinity,
//         decoration: BoxDecoration(
//           gradient: themeProvider.isDarkMode
//               ? LinearGradient(
//             colors: [_withOpacity(AppColors.darkSurface, 1.0), _withOpacity(AppColors.darkBackground, 1.0)],
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//           )
//               : LinearGradient(
//             colors: [_withOpacity(AppColors.primaryColor, 1.0), _withOpacity(AppColors.secondaryColor, 1.0)],
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//           ),
//         ),
//         child: Center(
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Container(
//                 width: 80,
//                 height: 80,
//                 decoration: BoxDecoration(
//                   gradient: themeProvider.isDarkMode
//                       ? const LinearGradient(
//                     colors: [AppColors.darkCard, AppColors.darkSurface],
//                     begin: Alignment.topLeft,
//                     end: Alignment.bottomRight,
//                   )
//                       : const LinearGradient(
//                     colors: [Colors.white, Color(0xFFE3F2FD)],
//                     begin: Alignment.topLeft,
//                     end: Alignment.bottomRight,
//                   ),
//                   borderRadius: BorderRadius.circular(20),
//                   boxShadow: [
//                     BoxShadow(
//                       color: _withOpacity(themeProvider.isDarkMode ? Colors.white : Colors.white, themeProvider.isDarkMode ? 0.1 : 0.3),
//                       blurRadius: 15,
//                       spreadRadius: 2,
//                     ),
//                   ],
//                 ),
//                 child: Icon(
//                   Icons.chat_bubble_rounded,
//                   color: themeProvider.isDarkMode ? AppColors.darkText : AppColors.primaryColor,
//                   size: 40,
//                 ),
//               ).animate(
//                 onPlay: (controller) => controller.repeat(reverse: true),
//               ).scale(duration: 1500.ms, curve: Curves.elasticOut),
//               const SizedBox(height: 30),
//               Text(
//                 'Loading Conversation',
//                 style: TextStyle(
//                   color: themeProvider.isDarkMode ? AppColors.darkText : Colors.white,
//                   fontSize: 20,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//               const SizedBox(height: 15),
//               SizedBox(
//                 width: 200,
//                 child: LinearProgressIndicator(
//                   backgroundColor: _withOpacity(themeProvider.isDarkMode ? AppColors.darkText : Colors.white, 0.2),
//                   valueColor: AlwaysStoppedAnimation<Color>(
//                       _withOpacity(themeProvider.isDarkMode ? AppColors.darkText : Colors.white, 0.8)),
//                   borderRadius: BorderRadius.circular(10),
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
//     final themeProvider = Provider.of<AppThemeProvider>(context, listen: false);
//     final otherUser = _getOtherUser();
//
//     return Scaffold(
//       backgroundColor: themeProvider.isDarkMode ? AppColors.darkBackground : Colors.white,
//       body: Container(
//         decoration: BoxDecoration(
//           gradient: themeProvider.isDarkMode
//               ? LinearGradient(
//             colors: [_withOpacity(AppColors.darkSurface, 0.9), _withOpacity(AppColors.darkBackground, 0.7)],
//             begin: Alignment.topCenter,
//             end: Alignment.bottomCenter,
//           )
//               : LinearGradient(
//             colors: [_withOpacity(AppColors.primaryColor, 0.9), _withOpacity(AppColors.secondaryColor, 0.7)],
//             begin: Alignment.topCenter,
//             end: Alignment.bottomCenter,
//           ),
//         ),
//         child: Column(
//           children: [
//             // Enhanced Header
//             _buildEnhancedAppBar(otherUser),
//
//             // Messages Area
//             Expanded(
//               child: Container(
//                 decoration: BoxDecoration(
//                   color: themeProvider.isDarkMode ? AppColors.darkCard : Colors.white,
//                   borderRadius: const BorderRadius.vertical(
//                     top: Radius.circular(30),
//                   ),
//                 ),
//                 child: BlocConsumer<ChatCubit, ChatState>(
//                   listener: (context, state) {
//                     // Only auto-scroll to bottom when new messages arrive
//                     // AND user hasn't manually scrolled up
//                     if (state is MessagesLoaded && state.roomId == widget.chatRoom.id) {
//                       // update local cache and optionally auto-scroll
//                       setState(() {
//                         _messagesCache = state.messages;
//                       });
//                       if (!_userScrolled) {
//                         WidgetsBinding.instance.addPostFrameCallback((_) {
//                           _scrollToBottom();
//                         });
//                       }
//                     }
//                   },
//                   builder: (context, state) {
//                     // Show loading state only when explicitly loading and we don't have cached messages yet
//                     if (state is ChatLoading && _messagesCache.isEmpty) {
//                       return _buildEnhancedLoadingState();
//                     }
//
//                     // Use local cached messages so transient states (e.g., MessageSending)
//                     // don't clear the UI
//                     return _buildMessageContent(_messagesCache, otherUser);
//                   },
//                 ),
//               ),
//             ),
//
//             // Message Input
//             _buildEnhancedMessageInput(),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildMessageContent(List<Message> messages, ChatUser otherUser) {
//     return Stack(
//       children: [
//         // Messages list
//         Positioned.fill(
//           child: _buildEnhancedMessageList(messages, otherUser),
//         ),
//
//         // Scroll to bottom FAB
//         if (_showScrollToBottom && messages.isNotEmpty)
//           Positioned(
//             bottom: 20,
//             right: 20,
//             child: _buildScrollToBottomButton(),
//           ),
//       ],
//     );
//   }
//
//   Widget _buildEnhancedAppBar(ChatUser otherUser) {
//     final themeProvider = Provider.of<AppThemeProvider>(context, listen: false);
//     final imageProvider = _getProfileImage(otherUser);
//
//     return Container(
//       decoration: BoxDecoration(
//         gradient: themeProvider.isDarkMode
//             ? LinearGradient(
//           colors: [_withOpacity(AppColors.darkSurface, 0.9), _withOpacity(AppColors.darkBackground, 0.7)],
//           begin: Alignment.topCenter,
//           end: Alignment.bottomCenter,
//         )
//             : LinearGradient(
//           colors: [_withOpacity(AppColors.primaryColor, 0.9), _withOpacity(AppColors.secondaryColor, 0.7)],
//           begin: Alignment.topCenter,
//           end: Alignment.bottomCenter,
//         ),
//         borderRadius: const BorderRadius.vertical(
//           bottom: Radius.circular(30),
//         ),
//         boxShadow: [
//           BoxShadow(
//             color: themeProvider.isDarkMode ? _withOpacity(AppColors.darkSurface, 0.3) : _withOpacity(AppColors.primaryColor, 0.3),
//             blurRadius: 20,
//             offset: const Offset(0, 10),
//           ),
//         ],
//       ),
//       child: SafeArea(
//         bottom: false,
//         child: Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
//           child: Row(
//             children: [
//               // Back Button
//               Container(
//                 decoration: BoxDecoration(
//                   color: _withOpacity(themeProvider.isDarkMode ? AppColors.darkText : Colors.white, 0.2),
//                   borderRadius: BorderRadius.circular(15),
//                   border: Border.all(
//                       color: _withOpacity(themeProvider.isDarkMode ? AppColors.darkText : Colors.white, 0.3)),
//                 ),
//                 child: IconButton(
//                   icon: Icon(Icons.arrow_back_rounded, color: themeProvider.isDarkMode ? AppColors.darkText : Colors.white),
//                   onPressed: () => Navigator.pop(context),
//                 ),
//               ),
//               const SizedBox(width: 12),
//
//               // User Avatar - Updated to match chat list
//               GestureDetector(
//                 onTap: () => _showEnhancedUserProfile(context, otherUser),
//                 child: Stack(
//                   children: [
//                     Container(
//                       width: 50,
//                       height: 50,
//                       decoration: BoxDecoration(
//                         shape: BoxShape.circle,
//                         border: Border.all(
//                           color: _withOpacity(AppColors.primaryColor, 0.3),
//                           width: 3,
//                         ),
//                         boxShadow: [
//                           BoxShadow(
//                             color: _withOpacity(Colors.black, 0.2),
//                             blurRadius: 10,
//                             offset: const Offset(0, 4),
//                           ),
//                         ],
//                       ),
//                       child: ClipOval(
//                         child: imageProvider != null
//                             ? Image(
//                           image: imageProvider,
//                           fit: BoxFit.cover,
//                           errorBuilder: (context, error, stackTrace) {
//                             return _buildDefaultAvatar(themeProvider);
//                           },
//                         )
//                             : _buildDefaultAvatar(themeProvider),
//                       ),
//                     ),
//                     if (otherUser.isOnline)
//                       Positioned(
//                         bottom: 2,
//                         right: 2,
//                         child: Container(
//                           width: 14,
//                           height: 14,
//                           decoration: BoxDecoration(
//                             color: Colors.green,
//                             shape: BoxShape.circle,
//                             border: Border.all(
//                               color: themeProvider.isDarkMode ? AppColors.darkCard : Colors.white,
//                               width: 2,
//                             ),
//                             boxShadow: [
//                               BoxShadow(
//                                 color: _withOpacity(Colors.green, 0.5),
//                                 blurRadius: 4,
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
//                   ],
//                 ),
//               ),
//               const SizedBox(width: 12),
//
//               // User Info
//               Expanded(
//                 child: GestureDetector(
//                   onTap: () => _showEnhancedUserProfile(context, otherUser),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         otherUser.name,
//                         style: TextStyle(
//                           color: themeProvider.isDarkMode ? AppColors.darkText : Colors.white,
//                           fontSize: 18,
//                           fontWeight: FontWeight.bold,
//                         ),
//                         overflow: TextOverflow.ellipsis,
//                       ),
//                       const SizedBox(height: 2),
//                       Text(
//                         otherUser.statusText,
//                         style: TextStyle(
//                           color: _withOpacity(themeProvider.isDarkMode ? AppColors.darkText : Colors.white, 0.8),
//                           fontSize: 12,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//
//               // Action Buttons
//               Row(
//                 children: [
//                   Container(
//                     decoration: BoxDecoration(
//                       color: _withOpacity(themeProvider.isDarkMode ? AppColors.darkText : Colors.white, 0.2),
//                       borderRadius: BorderRadius.circular(15),
//                       border: Border.all(
//                           color: _withOpacity(themeProvider.isDarkMode ? AppColors.darkText : Colors.white, 0.3)),
//                     ),
//                     child: IconButton(
//                       icon: Icon(Icons.phone_rounded, color: themeProvider.isDarkMode ? AppColors.darkText : Colors.white, size: 20),
//                       onPressed: () => _startVoiceCall(otherUser),
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildEnhancedMessageList(List<Message> messages, ChatUser otherUser) {
//     // إذا مفيش رسائل
//     if (messages.isEmpty) {
//       return _buildEnhancedEmptyState(otherUser);
//     }
//
//     return ListView.builder(
//       controller: _scrollController,
//       physics: const BouncingScrollPhysics(),
//       padding: const EdgeInsets.all(16),
//       itemCount: messages.length,
//       itemBuilder: (context, index) {
//         final message = messages[index];
//
//         // لو اليوم مختلف → نعمل فاصل
//         final showDateSeparator = index == 0 ||
//             _isDifferentDay(
//               messages[index].timestamp,
//               messages[index - 1].timestamp,
//             );
//
//         return Column(
//           children: [
//             if (showDateSeparator)
//               Container(
//                 margin: const EdgeInsets.symmetric(vertical: 20),
//                 padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//                 decoration: BoxDecoration(
//                   color: _withOpacity(AppColors.primaryColor, 0.1),
//                   borderRadius: BorderRadius.circular(15),
//                 ),
//                 child: Text(
//                   _formatDate(message.timestamp),
//                   style: const TextStyle(
//                     color: AppColors.primaryColor,
//                     fontSize: 12,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//               ),
//
//             // الرسالة + الأنيميشن
//             MessageBubble(
//               message: message,
//               currentUserId: ChatUser.getCurrentUserId(),
//             )
//                 .animate()
//                 .fadeIn(duration: 300.ms)
//                 .slideX(
//               begin: message.senderId == ChatUser.getCurrentUserId() ? 0.1 : -0.1,
//               curve: Curves.easeOutCubic,
//             ),
//           ],
//         );
//       },
//     );
//   }
//
//   Widget _buildEnhancedEmptyState(ChatUser otherUser) {
//     final themeProvider = Provider.of<AppThemeProvider>(context, listen: false);
//
//     return SingleChildScrollView(
//       child: Center(
//         child: Padding(
//           padding: const EdgeInsets.all(32.0),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Container(
//                 width: 120,
//                 height: 120,
//                 decoration: BoxDecoration(
//                   color: _withOpacity(AppColors.primaryColor, 0.1),
//                   shape: BoxShape.circle,
//                   border: Border.all(color: _withOpacity(AppColors.primaryColor, 0.2), width: 2),
//                 ),
//                 child: Icon(
//                   Icons.chat_bubble_outline_rounded,
//                   color: AppColors.primaryColor,
//                   size: 50,
//                 ),
//               ).animate().scale(duration: 800.ms),
//               const SizedBox(height: 30),
//               Text(
//                 'Start a Conversation!',
//                 style: TextStyle(
//                   color: themeProvider.isDarkMode ? AppColors.darkText : AppColors.darkBlue,
//                   fontSize: 24,
//                   fontWeight: FontWeight.w700,
//                 ),
//               ),
//               const SizedBox(height: 12),
//               Text(
//                 'Send the first message to ${otherUser.name} and start\nyour skill exchange journey',
//                 style: TextStyle(
//                   color: themeProvider.isDarkMode ? _withOpacity(AppColors.darkText, 0.6) : Colors.grey.shade600,
//                   fontSize: 16,
//                   height: 1.5,
//                 ),
//                 textAlign: TextAlign.center,
//               ),
//               const SizedBox(height: 30),
//               if (otherUser.skillsToTeach.isNotEmpty)
//                 Container(
//                   width: double.infinity,
//                   padding: const EdgeInsets.all(20),
//                   decoration: BoxDecoration(
//                     color: themeProvider.isDarkMode ? AppColors.darkSurface : Colors.white,
//                     borderRadius: BorderRadius.circular(20),
//                     boxShadow: [
//                       BoxShadow(
//                         color: _withOpacity(Colors.black, 0.1),
//                         blurRadius: 15,
//                         offset: const Offset(0, 5),
//                       ),
//                     ],
//                   ),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         '${otherUser.name} can teach:',
//                         style: TextStyle(
//                           color: themeProvider.isDarkMode ? AppColors.darkText : AppColors.darkBlue,
//                           fontSize: 16,
//                           fontWeight: FontWeight.w600,
//                         ),
//                       ),
//                       const SizedBox(height: 12),
//                       Wrap(
//                         spacing: 10,
//                         runSpacing: 8,
//                         children: otherUser.skillsToTeach.take(4).map((skill) {
//                           return Container(
//                             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//                             decoration: BoxDecoration(
//                               gradient: const LinearGradient(
//                                 colors: [AppColors.primaryColor, AppColors.secondaryColor],
//                                 begin: Alignment.topLeft,
//                                 end: Alignment.bottomRight,
//                               ),
//                               borderRadius: BorderRadius.circular(15),
//                             ),
//                             child: Text(
//                               skill,
//                               style: const TextStyle(
//                                 color: Colors.white,
//                                 fontSize: 12,
//                                 fontWeight: FontWeight.w500,
//                               ),
//                             ),
//                           );
//                         }).toList(),
//                       ),
//                     ],
//                   ),
//                 ).animate().slideY(
//                   begin: 0.5,
//                   duration: 500.ms,
//                 ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildEnhancedMessageInput() {
//     final themeProvider = Provider.of<AppThemeProvider>(context, listen: false);
//
//     return Container(
//       padding: const EdgeInsets.all(20),
//       decoration: BoxDecoration(
//         color: themeProvider.isDarkMode ? AppColors.darkCard : Colors.white,
//         boxShadow: [
//           BoxShadow(
//             offset: const Offset(0, -2),
//             blurRadius: 20,
//             color: _withOpacity(Colors.black, 0.1),
//           ),
//         ],
//         borderRadius: const BorderRadius.vertical(
//           top: Radius.circular(30),
//         ),
//       ),
//       child: Column(
//         children: [
//           Row(
//             children: [
//               // Attachment button
//               Container(
//                 width: 50,
//                 height: 50,
//                 decoration: BoxDecoration(
//                   color: _withOpacity(AppColors.primaryColor, 0.1),
//                   shape: BoxShape.circle,
//                   boxShadow: [
//                     BoxShadow(
//                       color: _withOpacity(AppColors.primaryColor, 0.2),
//                       blurRadius: 8,
//                       offset: const Offset(0, 2),
//                     ),
//                   ],
//                 ),
//                 child: IconButton(
//                   icon: Icon(
//                     Icons.add_rounded,
//                     color: AppColors.primaryColor,
//                     size: 22,
//                   ),
//                   onPressed: _showEnhancedAttachmentOptions,
//                   padding: EdgeInsets.zero,
//                 ),
//               ),
//               const SizedBox(width: 12),
//
//               // Message input field
//               Expanded(
//                 child: Container(
//                   decoration: BoxDecoration(
//                     color: themeProvider.isDarkMode ? AppColors.darkSurface : Colors.grey.shade50,
//                     borderRadius: BorderRadius.circular(25),
//                     boxShadow: [
//                       BoxShadow(
//                         color: _withOpacity(Colors.black, 0.05),
//                         blurRadius: 8,
//                         offset: const Offset(0, 2),
//                       ),
//                     ],
//                     border: Border.all(
//                       color: _withOpacity(AppColors.primaryColor, 0.1),
//                     ),
//                   ),
//                   child: TextField(
//                     controller: _messageController,
//                     focusNode: _focusNode,
//                     decoration: InputDecoration(
//                       hintText: 'Type a message...',
//                       hintStyle: TextStyle(
//                         color: _withOpacity(themeProvider.isDarkMode ? AppColors.darkText : Colors.grey.shade500, 0.5),
//                         fontSize: 16,
//                       ),
//                       border: InputBorder.none,
//                       contentPadding: const EdgeInsets.symmetric(
//                         horizontal: 20,
//                         vertical: 16,
//                       ),
//                       suffixIcon: _isTyping
//                           ? Icon(
//                         Icons.emoji_emotions_outlined,
//                         color: AppColors.primaryColor,
//                         size: 22,
//                       )
//                           : null,
//                     ),
//                     style: TextStyle(
//                       color: themeProvider.isDarkMode ? AppColors.darkText : AppColors.darkBlue,
//                       fontSize: 16,
//                     ),
//                     maxLines: null,
//                     onSubmitted: (_) => _sendMessage(),
//                   ),
//                 ),
//               ),
//               const SizedBox(width: 12),
//
//               // Send button
//               BlocBuilder<ChatCubit, ChatState>(
//                 builder: (context, state) {
//                   final isSending = state is MessageSending;
//                   final hasText = _messageController.text.trim().isNotEmpty;
//
//                   return Container(
//                     width: 50,
//                     height: 50,
//                     decoration: BoxDecoration(
//                       gradient: hasText
//                           ? const LinearGradient(
//                         colors: [AppColors.primaryColor, AppColors.secondaryColor],
//                         begin: Alignment.topLeft,
//                         end: Alignment.bottomRight,
//                       )
//                           : null,
//                       color: hasText ? null : (themeProvider.isDarkMode ? AppColors.darkSurface : Colors.grey.shade300),
//                       shape: BoxShape.circle,
//                       boxShadow: hasText
//                           ? [
//                         BoxShadow(
//                           color: _withOpacity(AppColors.primaryColor, 0.3),
//                           blurRadius: 10,
//                           offset: const Offset(0, 3),
//                         ),
//                       ]
//                           : null,
//                     ),
//                     child: IconButton(
//                       icon: isSending
//                           ? SizedBox(
//                         width: 18,
//                         height: 18,
//                         child: CircularProgressIndicator(
//                           strokeWidth: 2,
//                           valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
//                         ),
//                       )
//                           : Icon(
//                         Icons.send_rounded,
//                         color: hasText
//                             ? Colors.white
//                             : (themeProvider.isDarkMode ? _withOpacity(AppColors.darkText, 0.5) : Colors.grey.shade500),
//                         size: 22,
//                       ),
//                       onPressed: (isSending || !hasText) ? null : _sendMessage,
//                       padding: EdgeInsets.zero,
//                     ),
//                   );
//                 },
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildScrollToBottomButton() {
//     return FloatingActionButton(
//       mini: true,
//       backgroundColor: AppColors.primaryColor,
//       onPressed: _scrollToBottom,
//       child: const Icon(Icons.arrow_downward, color: Colors.white),
//     );
//   }
//
//   void _showEnhancedAttachmentOptions() {
//     final themeProvider = Provider.of<AppThemeProvider>(context, listen: false);
//
//     showModalBottomSheet(
//       context: context,
//       backgroundColor: Colors.transparent,
//       isScrollControlled: true,
//       builder: (context) {
//         return Container(
//           decoration: BoxDecoration(
//             color: themeProvider.isDarkMode ? AppColors.darkCard : Colors.white,
//             borderRadius: const BorderRadius.vertical(
//               top: Radius.circular(30),
//             ),
//           ),
//           padding: const EdgeInsets.all(24),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               // Handle
//               Container(
//                 width: 40,
//                 height: 4,
//                 decoration: BoxDecoration(
//                   color: _withOpacity(themeProvider.isDarkMode ? AppColors.darkText : Colors.grey.shade300, 0.3),
//                   borderRadius: BorderRadius.circular(2),
//                 ),
//               ),
//               const SizedBox(height: 20),
//
//               Text(
//                 'Share Content',
//                 style: TextStyle(
//                   color: themeProvider.isDarkMode ? AppColors.darkText : AppColors.darkBlue,
//                   fontSize: 20,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//               const SizedBox(height: 24),
//
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                 children: [
//                   _buildEnhancedAttachmentOption(
//                     icon: Icons.photo_library_rounded,
//                     label: 'Gallery',
//                     color: Colors.blue,
//                     onTap: () {
//                       Navigator.pop(context);
//                     },
//                   ),
//                   _buildEnhancedAttachmentOption(
//                     icon: Icons.camera_alt_rounded,
//                     label: 'Camera',
//                     color: Colors.green,
//                     onTap: () {
//                       Navigator.pop(context);
//                       // Implement camera
//                     },
//                   ),
//                   _buildEnhancedAttachmentOption(
//                     icon: Icons.attach_file_rounded,
//                     label: 'Document',
//                     color: Colors.orange,
//                     onTap: () {
//                       Navigator.pop(context);
//                       // Implement document picker
//                     },
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 24),
//
//               SizedBox(
//                 width: double.infinity,
//                 child: OutlinedButton(
//                   onPressed: () => Navigator.pop(context),
//                   style: OutlinedButton.styleFrom(
//                     foregroundColor: themeProvider.isDarkMode ? AppColors.darkText : AppColors.grey,
//                     padding: const EdgeInsets.symmetric(vertical: 16),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(15),
//                     ),
//                     side: BorderSide(color: _withOpacity(themeProvider.isDarkMode ? AppColors.darkText : Colors.grey.shade300, 0.3)),
//                   ),
//                   child: Text('Cancel',
//                       style: TextStyle(fontSize: 16, color: themeProvider.isDarkMode ? AppColors.darkText : null)),
//                 ),
//               ),
//             ],
//           ),
//         ).animate().slideY(
//           begin: 1.0,
//           duration: 400.ms,
//           curve: Curves.easeOutCubic,
//         );
//       },
//     );
//   }
//
//   Widget _buildEnhancedAttachmentOption({
//     required IconData icon,
//     required String label,
//     required Color color,
//     required VoidCallback onTap,
//   }) {
//     return Column(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         Container(
//           width: 70,
//           height: 70,
//           decoration: BoxDecoration(
//             color: _withOpacity(color, 0.1),
//             shape: BoxShape.circle,
//             border: Border.all(color: _withOpacity(color, 0.2), width: 2),
//           ),
//           child: IconButton(
//             icon: Icon(icon, color: color, size: 28),
//             onPressed: onTap,
//           ),
//         ),
//         const SizedBox(height: 8),
//         Text(
//           label,
//           style: const TextStyle(
//             color: AppColors.darkBlue,
//             fontSize: 12,
//             fontWeight: FontWeight.w500,
//           ),
//         ),
//       ],
//     );
//   }
//
//   void _showEnhancedUserProfile(BuildContext context, ChatUser user) {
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
//               color: themeProvider.isDarkMode ? AppColors.darkCard : Colors.white,
//               borderRadius: BorderRadius.circular(30),
//               boxShadow: [
//                 BoxShadow(
//                   color: _withOpacity(Colors.black, 0.2),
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
//                       colors: [AppColors.primaryColor, AppColors.secondaryColor],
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
//                         color: themeProvider.isDarkMode ? AppColors.darkCard : Colors.white,
//                         border: Border.all(
//                           color: themeProvider.isDarkMode ? AppColors.darkCard : Colors.white,
//                           width: 4,
//                         ),
//                         boxShadow: [
//                           BoxShadow(
//                             color: _withOpacity(Colors.black, 0.2),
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
//                                   colors: [AppColors.primaryColor, AppColors.secondaryColor],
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
//                               colors: [AppColors.primaryColor, AppColors.secondaryColor],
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
//                           color: themeProvider.isDarkMode ? AppColors.darkText : AppColors.darkBlue,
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
//                               color: themeProvider.isDarkMode ? _withOpacity(AppColors.darkText, 0.6) : Colors.grey.shade600,
//                               fontSize: 14,
//                             ),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 24),
//
//                       if (user.skillsToTeach.isNotEmpty) ...[
//                         _buildEnhancedSkillSection('Skills to Teach', user.skillsToTeach, themeProvider),
//                         const SizedBox(height: 20),
//                       ],
//
//                       if (user.skillsToLearn.isNotEmpty) ...[
//                         _buildEnhancedSkillSection('Skills to Learn', user.skillsToLearn, themeProvider),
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
//                                 padding: const EdgeInsets.symmetric(vertical: 16),
//                                 shape: RoundedRectangleBorder(
//                                   borderRadius: BorderRadius.circular(15),
//                                 ),
//                                 side: BorderSide(color: AppColors.primaryColor),
//                               ),
//                               child: Text('Close',
//                                   style: TextStyle(fontSize: 16, color: AppColors.primaryColor)),
//                             ),
//                           ),
//                           const SizedBox(width: 12),
//                           Expanded(
//                             child: ElevatedButton(
//                               onPressed: () {
//                                 Navigator.pop(context);
//                                 // Start new chat or other action
//                               },
//                               style: ElevatedButton.styleFrom(
//                                 backgroundColor: AppColors.primaryColor,
//                                 foregroundColor: Colors.white,
//                                 padding: const EdgeInsets.symmetric(vertical: 16),
//                                 shape: RoundedRectangleBorder(
//                                   borderRadius: BorderRadius.circular(15),
//                                 ),
//                                 elevation: 2,
//                               ),
//                               child: const Text('Message', style: TextStyle(fontSize: 16)),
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
//         ).animate().scale(
//           duration: 400.ms,
//           curve: Curves.easeOutBack,
//         );
//       },
//     );
//   }
//
//   Widget _buildEnhancedSkillSection(String title, List<String> skills, AppThemeProvider themeProvider) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           title,
//           style: TextStyle(
//             color: themeProvider.isDarkMode ? AppColors.darkText : AppColors.darkBlue,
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
//   // Utility methods
//   String _formatDate(DateTime date) {
//     final now = DateTime.now();
//     final today = DateTime(now.year, now.month, now.day);
//     final yesterday = DateTime(now.year, now.month, now.day - 1);
//     final messageDate = DateTime(date.year, date.month, date.day);
//
//     if (messageDate == today) return 'Today';
//     if (messageDate == yesterday) return 'Yesterday';
//
//     return '${date.day}/${date.month}/${date.year}';
//   }
//
//   bool _isDifferentDay(DateTime date1, DateTime date2) {
//     return date1.year != date2.year || date1.month != date2.month || date1.day != date2.day;
//   }
//
//   void _startVoiceCall(ChatUser user) {
//     print('Starting voice call with ${user.name}');
//   }
//
//   @override
//   void dispose() {
//     _messageController.dispose();
//     _scrollController.dispose();
//     _focusNode.dispose();
//     super.dispose();
//   }
// }
//
//
//
//
//
//
//
//
//
//
//
//
//
