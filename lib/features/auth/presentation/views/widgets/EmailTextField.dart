import 'package:flutter/material.dart';

import '../../../../../core/localization/app_localizations.dart';
import '../../../../../widgets/custom_text_field.dart';
import 'ForgotPasswordWidgets.dart';



class EmailTextField extends StatelessWidget {
  final FocusNode focusNode;
  final TextEditingController controller;
  final bool hasSubmitted;
  final ValueChanged<String>? onChanged;

  const EmailTextField({
    Key? key,
    required this.focusNode,
    required this.controller,
    required this.hasSubmitted,
    this.onChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SlideInWidget(
      delay: 100,
      child: Focus(
        focusNode: focusNode,
        child: CustomTextField(
          label: AppLocalizations.of(context)!.translate('email') ?? 'Email',
          prefixIcon: Icons.email_outlined,
          controller: controller,
          keyboardType: TextInputType.emailAddress,
          validator: (value) {
            if (!hasSubmitted) return null;
            if (value == null || value.isEmpty) {
              return AppLocalizations.of(context)!.translate('email_required') ??
                  'Email is required';
            }
            if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
              return AppLocalizations.of(context)!.translate('invalid_email_format') ??
                  'Invalid email format';
            }
            return null;
          },
          onChanged: onChanged,
        ),
      ),
    );
  }
}
