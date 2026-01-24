import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';


import '../../../cubit/AuthCubit.dart';
import '../../../cubit/AuthState.dart';
import '../ForgotPasswordWidgets.dart';
import 'RegisterButton.dart';

class RegisterButtonRow extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController nameController;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final ValueNotifier<bool> formValidNotifier;
  final bool hasSubmitted;
  final ValueChanged<bool> onHasSubmittedChanged;

  const RegisterButtonRow({
    Key? key,
    required this.formKey,
    required this.nameController,
    required this.emailController,
    required this.passwordController,
    required this.formValidNotifier,
    required this.hasSubmitted,
    required this.onHasSubmittedChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SlideInWidget(
      delay: 300,
      child: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, state) {
          final loading = state is AuthLoading && state.type == 'register';
          return ValueListenableBuilder<bool>(
            valueListenable: formValidNotifier,
            builder: (context, isFormValid, child) {
              return RegisterButton(
                loading: loading,
                isFormValid: isFormValid,
                onPressed: () => _handleRegister(context, isFormValid),
              );
            },
          );
        },
      ),
    );
  }

  void _handleRegister(BuildContext context, bool isFormValid) {
    onHasSubmittedChanged(true);

    if (formKey.currentState?.validate() ?? false) {
      HapticFeedback.lightImpact();
      context.read<AuthCubit>().signUp(
        emailController.text.trim(),
        passwordController.text.trim(),
        nameController.text.trim(),
      );
    }
  }
}
