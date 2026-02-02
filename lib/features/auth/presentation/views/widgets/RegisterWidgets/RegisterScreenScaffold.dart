import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../../../core/constants/colors.dart';
import '../../../../../../core/providers/theme_provider.dart';
import '../../../cubit/AuthCubit.dart';

class RegisterScreenScaffold extends StatelessWidget {
  final AnimationController animationController;
  final ScrollController scrollController;
  final bool keyboardVisible;
  final FocusNode nameFocusNode;
  final FocusNode emailFocusNode;
  final FocusNode passwordFocusNode;
  final FocusNode confirmPasswordFocusNode;
  final ValueNotifier<bool> formValidNotifier;
  final bool hasSubmitted;
  final Widget header;
  final Widget registerForm;

  const RegisterScreenScaffold({
    Key? key,
    required this.animationController,
    required this.scrollController,
    required this.keyboardVisible,
    required this.nameFocusNode,
    required this.emailFocusNode,
    required this.passwordFocusNode,
    required this.confirmPasswordFocusNode,
    required this.formValidNotifier,
    required this.hasSubmitted,
    required this.header,
    required this.registerForm,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        body: SingleChildScrollView(
          child: Consumer<AppThemeProvider>(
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
                              child: SingleChildScrollView(
                                child: Column(
                                  children: [
                                    SizedBox(height: 20.h),
                                    header,

                                    // Spacer to push form to bottom when no keyboard
                                    if (!keyboardVisible)
                                      Expanded(child: SizedBox()),

                                    // Form at the bottom
                                    registerForm,
                                  ],
                                ),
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
        )
      ),
    );
  }

  void _handleEnterKey(BuildContext context) {
    if (nameFocusNode.hasFocus) {
      emailFocusNode.requestFocus();
    } else if (emailFocusNode.hasFocus) {
      passwordFocusNode.requestFocus();
    } else if (passwordFocusNode.hasFocus) {
      confirmPasswordFocusNode.requestFocus();
    } else if (confirmPasswordFocusNode.hasFocus) {
      confirmPasswordFocusNode.unfocus();
      final bool isFormValid = formValidNotifier.value;
      if (isFormValid) {
        HapticFeedback.lightImpact();
        context.read<AuthCubit>().signUp(
          emailFocusNode.context?.findRenderObject()?.toString() ?? '',
          passwordFocusNode.context?.findRenderObject()?.toString() ?? '',
          nameFocusNode.context?.findRenderObject()?.toString() ?? '',
        );
      }
    }
  }
}