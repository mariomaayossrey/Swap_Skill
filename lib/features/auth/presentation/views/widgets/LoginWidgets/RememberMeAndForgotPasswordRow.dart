import 'package:flutter/material.dart';

import '../ForgotPasswordWidgets.dart';
import 'ForgotPasswordButton.dart';
import 'RememberMeCheckbox.dart';

class RememberMeAndForgotPasswordRow extends StatelessWidget {
  final bool rememberMe;
  final ValueChanged<bool> onRememberMeChanged;
  final VoidCallback onForgotPasswordPressed;

  const RememberMeAndForgotPasswordRow({
    Key? key,
    required this.rememberMe,
    required this.onRememberMeChanged,
    required this.onForgotPasswordPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SlideInWidget(
      delay: 250,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          RememberMeCheckbox(
            rememberMe: rememberMe,
            onChanged: onRememberMeChanged,
          ),
          ForgotPasswordButton(
            onPressed: onForgotPasswordPressed,
          ),
        ],
      ),
    );
  }
}
