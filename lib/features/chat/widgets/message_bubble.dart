// import 'package:flutter/material.dart';
// import 'package:swapskill/core/constants/colors.dart';
// import 'package:swapskill/core/constants/styles.dart';
// import '../models/Message.dart';
//
// class MessageBubble extends StatelessWidget {
//   final Message message;
//   final String currentUserId;
//
//   const MessageBubble({
//     Key? key,
//     required this.message,
//     required this.currentUserId,
//   }) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     final isMe = message.senderId == currentUserId;
//
//     return Container(
//       margin: const EdgeInsets.symmetric(vertical: 4),
//       child: Row(
//         mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
//         crossAxisAlignment: CrossAxisAlignment.end,
//         children: [
//           if (!isMe) ...[
//             // Other user's avatar
//             Container(
//               width: 32,
//               height: 32,
//               decoration: const BoxDecoration(
//                 shape: BoxShape.circle,
//                 color: AppColors.primaryColor,
//               ),
//               child: const Icon(
//                 Icons.person,
//                 size: 16,
//                 color: AppColors.white,
//               ),
//             ),
//             const SizedBox(width: 8),
//           ],
//
//           // Message content
//           Flexible(
//             child: Container(
//               padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//               decoration: BoxDecoration(
//                 color: isMe ? AppColors.primaryColor : AppColors.white,
//                 borderRadius: BorderRadius.circular(18),
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black.withOpacity(0.1),
//                     blurRadius: 4,
//                     offset: const Offset(0, 2),
//                   ),
//                 ],
//               ),
//               child: Column(
//                 crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     message.text,
//                     style: AppStyles.bodyMedium.copyWith(
//                       color: isMe ? AppColors.white : AppColors.darkBlue,
//                     ),
//                   ),
//                   const SizedBox(height: 4),
//                   Text(
//                     _formatTime(message.timestamp),
//                     style: AppStyles.caption.copyWith(
//                       color: isMe ? AppColors.white.withOpacity(0.7) : AppColors.grey,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//
//           if (isMe) ...[
//             const SizedBox(width: 8),
//             // Current user's avatar with read status
//             Column(
//               children: [
//                 Container(
//                   width: 32,
//                   height: 32,
//                   decoration: const BoxDecoration(
//                     shape: BoxShape.circle,
//                     color: AppColors.secondaryColor,
//                   ),
//                   child: const Icon(
//                     Icons.person,
//                     size: 16,
//                     color: AppColors.white,
//                   ),
//                 ),
//                 if (message.isRead) ...[
//                   const SizedBox(height: 2),
//                   Icon(
//                     Icons.done_all,
//                     size: 12,
//                     color: AppColors.primaryColor,
//                   ),
//                 ],
//               ],
//             ),
//           ],
//         ],
//       ),
//     );
//   }
//
//   String _formatTime(DateTime dateTime) {
//     final now = DateTime.now();
//     final difference = now.difference(dateTime);
//
//     if (difference.inDays > 0) {
//       return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
//     } else {
//       return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
//     }
//   }
// }