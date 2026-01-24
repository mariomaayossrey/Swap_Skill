import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../core/localization/app_localizations.dart';
import '../../../../../../widgets/custom_text_field.dart';

class EmailTextField extends StatelessWidget {
  final FocusNode? focusNode;
  final TextEditingController controller;
  final bool hasSubmitted;
  final ValueChanged<String>? onChanged;
  final String? Function(String?)? validator;
  final TextInputAction textInputAction;

  const EmailTextField({
    Key? key,
    this.focusNode,
    required this.controller,
    required this.hasSubmitted,
    this.onChanged,
    this.validator,
    this.textInputAction = TextInputAction.next,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Focus(
      focusNode: focusNode,
      child: CustomTextField(
        label: AppLocalizations.of(context)!.translate('email') ?? 'Email',
        prefixIcon: Icons.email_outlined,
        controller: controller,
        keyboardType: TextInputType.emailAddress,
        validator: validator ?? (value) => _defaultValidator(value, context),
        onChanged: onChanged,
        textInputAction: textInputAction,
      ),
    );
  }

  String? _defaultValidator(String? value, BuildContext context) {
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
  }
}