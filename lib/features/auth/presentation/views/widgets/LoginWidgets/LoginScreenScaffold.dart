import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../../../../../../core/constants/colors.dart';
import '../../../../../../core/providers/theme_provider.dart';
import '../../../cubit/AuthCubit.dart';


class LoginScreenScaffold extends StatelessWidget {
  final AnimationController animationController;
  final ScrollController scrollController;
  final bool keyboardVisible;
  final FocusNode emailFocusNode;
  final FocusNode passwordFocusNode;
  final ValueNotifier<bool> formValidNotifier;
  final bool hasSubmitted;
  final Widget header;
  final Widget loginForm;
  final Future<void> Function() onSaveEmail;

  const LoginScreenScaffold({
    Key? key,
    required this.animationController,
    required this.scrollController,
    required this.keyboardVisible,
    required this.emailFocusNode,
    required this.passwordFocusNode,
    required this.formValidNotifier,
    required this.hasSubmitted,
    required this.header,
    required this.loginForm,
    required this.onSaveEmail,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        body: Consumer<AppThemeProvider>(
          builder: (context, themeProvider, child) {
            return Container(
              width: double.infinity,
              height: double.infinity,
              decoration: BoxDecoration(
                gradient: themeProvider.isDarkMode
                    ? LinearGradient(
                  colors: [
                    Color(0xFF0A0F1C),
                    Color(0xFF1A1F2C),
                    Color(0xFF2A2F3C),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0.0, 0.6, 1.0],
                )
                    : LinearGradient(
                  colors: [
                    AppColors.primaryColor,
                    Color(0xFF4A8FB9),
                    AppColors.secondaryColor,
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0.0, 0.7, 1.0],
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: KeyboardListener(
                  focusNode: FocusNode(),
                  onKeyEvent: (KeyEvent event) {
                    if (event is KeyDownEvent) {
                      if (event.logicalKey == LogicalKeyboardKey.enter ||
                          event.logicalKey == LogicalKeyboardKey.numpadEnter) {
                        _handleEnterKey(context);
                      }
                    }
                  },
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return SingleChildScrollView(
                        controller: scrollController,
                        physics: keyboardVisible
                            ? const ClampingScrollPhysics()
                            : const NeverScrollableScrollPhysics(),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight,
                          ),
                          child: IntrinsicHeight(
                            child: Column(
                              children: [
                                SizedBox(height: 20.h),
                                header,

                                if (!keyboardVisible)
                                  Expanded(child: SizedBox()),

                                loginForm,
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _handleEnterKey(BuildContext context) {
    if (emailFocusNode.hasFocus) {
      passwordFocusNode.requestFocus();
    } else if (passwordFocusNode.hasFocus) {
      passwordFocusNode.unfocus();
      final bool isFormValid = formValidNotifier.value;
      if (isFormValid) {
        HapticFeedback.lightImpact();
        context.read<AuthCubit>().signIn(
          emailFocusNode.context?.findRenderObject()?.toString() ?? '',
          passwordFocusNode.context?.findRenderObject()?.toString() ?? '',
        );
      }
    }
  }
}
