import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:swapskill/core/constants/colors.dart';
import 'package:swapskill/core/localization/app_localizations.dart';
import 'package:swapskill/core/providers/locale_provider.dart';
import 'package:swapskill/features/chat/presentation/cubit/chat_cubit.dart';
import 'package:swapskill/features/chat/presentation/cubit/chat_state.dart';
import '../../../../../core/providers/theme_provider.dart';

class MessageInputWidget extends StatefulWidget {
  final String roomId;
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool isTyping;
  final bool userScrolled;
  final Function() onSend;
  final Function() onScrollToBottom;

  const MessageInputWidget({
    super.key,
    required this.roomId,
    required this.controller,
    required this.focusNode,
    required this.isTyping,
    required this.userScrolled,
    required this.onSend,
    required this.onScrollToBottom,
  });

  @override
  State<MessageInputWidget> createState() => _MessageInputWidgetState();
}

class _MessageInputWidgetState extends State<MessageInputWidget> {
  bool _showAttachmentOptions = false;

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context);
    final appLocalizations = AppLocalizations.of(context);
    final localeProvider = Provider.of<LocaleProvider>(context);
    final isRTL = localeProvider.locale.languageCode == 'ar';

    return Directionality(
      textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: themeProvider.isDarkMode ? AppColors.darkCard : Colors.white,
          boxShadow: [
            BoxShadow(
              offset: const Offset(0, -2),
              blurRadius: 20,
              color: Colors.black.withOpacity(0.1),
            ),
          ],
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(30),
          ),
        ),
        child: Column(
          children: [
            Row(
              children: isRTL
                  ? [
                _buildSendButton(themeProvider, context),
                const SizedBox(width: 12),
                _buildMessageInputField(themeProvider, context, appLocalizations!, isRTL),
              ]
                  : [
                const SizedBox(width: 12),
                _buildMessageInputField(themeProvider, context, appLocalizations!, isRTL),
                const SizedBox(width: 12),
                _buildSendButton(themeProvider, context),
              ],
            ),
          ],
        ),
      ),
    );
  }


  Widget _buildMessageInputField(AppThemeProvider themeProvider, BuildContext context, AppLocalizations appLocalizations, bool isRTL) {
    return Expanded(
      child: Container(
        decoration: BoxDecoration(
          color: themeProvider.isDarkMode ? AppColors.darkSurface : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
          border: Border.all(
            color: AppColors.primaryColor.withOpacity(0.1),
          ),
        ),
        child: TextField(
          controller: widget.controller,
          focusNode: widget.focusNode,
          textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
          decoration: InputDecoration(
            hintText: appLocalizations.translate('type_hint'),
            hintStyle: TextStyle(
              color: Colors.grey.shade500.withOpacity(0.5),
              fontSize: 16,
            ),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 16,
            ),
          ),
          style: TextStyle(
            color: themeProvider.isDarkMode ? AppColors.darkText : AppColors.darkBlue,
            fontSize: 16,
          ),
          maxLines: null,
          onSubmitted: (_) => widget.onSend(),
        ),
      ),
    );
  }

  Widget _buildSendButton(AppThemeProvider themeProvider, BuildContext context) {
    return BlocBuilder<ChatCubit, ChatState>(
      builder: (context, state) {
        final isSending = state is MessageSending;
        final hasText = widget.controller.text.trim().isNotEmpty;

        return Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            gradient: hasText
                ? const LinearGradient(
              colors: [AppColors.primaryColor, AppColors.secondaryColor],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            )
                : null,
            color: hasText ? null : (themeProvider.isDarkMode ? AppColors.darkSurface : Colors.grey.shade300),
            shape: BoxShape.circle,
            boxShadow: hasText
                ? [
              BoxShadow(
                color: AppColors.primaryColor.withOpacity(0.3),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ]
                : null,
          ),
          child: IconButton(
            icon: isSending
                ? SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            )
                : Icon(
              Icons.send_rounded,
              color: hasText ? Colors.white : Colors.grey.shade500,
              size: 22,
            ),
            onPressed: (isSending || !hasText) ? null : widget.onSend,
            padding: EdgeInsets.zero,
          ),
        );
      },
    );
  }



}