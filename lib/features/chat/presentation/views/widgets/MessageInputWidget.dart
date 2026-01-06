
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
                const SizedBox(width: 12),
                _buildAttachmentButton(themeProvider, context),
              ]
                  : [
                _buildAttachmentButton(themeProvider, context),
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

  Widget _buildAttachmentButton(AppThemeProvider themeProvider, BuildContext context) {
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        color: AppColors.primaryColor.withOpacity(0.1),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryColor.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: IconButton(
        icon: Icon(
          Icons.add_rounded,
          color: AppColors.primaryColor,
          size: 22,
        ),
        onPressed: _showAttachmentOptionsDialog,
        padding: EdgeInsets.zero,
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
            suffixIcon: widget.isTyping
                ? Icon(
              Icons.emoji_emotions_outlined,
              color: AppColors.primaryColor,
              size: 22,
            )
                : null,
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

  void _showAttachmentOptionsDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => _buildAttachmentOptions(context),
    );
  }

  Widget _buildAttachmentOptions(BuildContext context) {
    final themeProvider = Provider.of<AppThemeProvider>(context, listen: false);
    final appLocalizations = AppLocalizations.of(context);
    final localeProvider = Provider.of<LocaleProvider>(context, listen: false);
    final isRTL = localeProvider.locale.languageCode == 'ar';

    return Directionality(
      textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Container(
        decoration: BoxDecoration(
          color: themeProvider.isDarkMode ? AppColors.darkCard : Colors.white,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(30),
          ),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              appLocalizations!.translate('share_content'),
              style: TextStyle(
                color: themeProvider.isDarkMode ? AppColors.darkText : AppColors.darkBlue,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildAttachmentOption(
                  context,
                  icon: Icons.photo_library_rounded,
                  label: appLocalizations!.translate('gallery'),
                  color: Colors.blue,
                ),
                _buildAttachmentOption(
                  context,
                  icon: Icons.camera_alt_rounded,
                  label: appLocalizations!.translate('camera'),
                  color: Colors.green,
                ),
                _buildAttachmentOption(
                  context,
                  icon: Icons.attach_file_rounded,
                  label: appLocalizations!.translate('document'),
                  color: Colors.orange,
                ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.grey,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  side: BorderSide(color: Colors.grey.shade300.withOpacity(0.3)),
                ),
                child: Text(
                  appLocalizations!.translate('cancel'),
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ).animate().slideY(
        begin: 1.0,
        duration: 400.ms,
        curve: Curves.easeOutCubic,
      ),
    );
  }

  Widget _buildAttachmentOption(
      BuildContext context, {
        required IconData icon,
        required String label,
        required Color color,
      }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 70,
          height: 70,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
            border: Border.all(color: color.withOpacity(0.2), width: 2),
          ),
          child: IconButton(
            icon: Icon(icon, color: color, size: 28),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.darkBlue,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}