import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../cubit/AuthCubit.dart';
import '../../../cubit/AuthState.dart';
import '../ForgotPasswordWidgets.dart';
import 'BiometricLoginButton.dart';
import 'LoginButton.dart';


class LoginButtonRow extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final ValueNotifier<bool> formValidNotifier;
  final bool hasSubmitted;
  final ValueChanged<bool> onHasSubmittedChanged;

  const LoginButtonRow({
    Key? key,
    required this.formKey,
    required this.emailController,
    required this.passwordController,
    required this.formValidNotifier,
    required this.hasSubmitted,
    required this.onHasSubmittedChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SlideInWidget(
          delay: 300,
          child: BlocBuilder<AuthCubit, AuthState>(
            builder: (context, state) {
              final loading = state is AuthLoading && state.type == 'email';
              return ValueListenableBuilder<bool>(
                valueListenable: formValidNotifier,
                builder: (context, isFormValid, child) {
                  return LoginButton(
                    loading: loading,
                    isFormValid: isFormValid,
                    onPressed: () => _handleLogin(context, isFormValid),
                  );
                },
              );
            },
          ),
        ),
        SizedBox(width: 10.w),
        BiometricLoginButton(),
      ],
    );
  }

  void _handleLogin(BuildContext context, bool isFormValid) {
    onHasSubmittedChanged(true);

    if (formKey.currentState?.validate() ?? false) {
      HapticFeedback.lightImpact();
      context.read<AuthCubit>().signIn(
        emailController.text.trim(),
        passwordController.text.trim(),
      );
    }
  }
}
