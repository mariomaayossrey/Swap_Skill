// lib/features/auth/presentation/views/widgets/NameField.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../../core/localization/app_localizations.dart';
import '../../../../../../widgets/custom_text_field.dart';
import '../AnimationWidgets/SlideInWidget.dart';

class NameTextField extends StatelessWidget {
  final FocusNode? focusNode;
  final TextEditingController controller;
  final bool hasSubmitted;
  final ValueChanged<String>? onChanged;
  final String? Function(String?)? validator;
  final TextInputAction textInputAction;

  const NameTextField({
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
    return SlideInWidget(
      delay: 100,
      child: Focus(
          focusNode: focusNode,
       child: CustomTextField(
      label: AppLocalizations.of(context)!.translate('full_name') ?? 'Full Name',
      prefixIcon: Icons.person_outline,
      controller: controller,
      validator: validator ?? (value) => _defaultValidator(value, context),
      onChanged: onChanged,
      textInputAction: textInputAction,
       )
      )
    );
  }

  String? _defaultValidator(String? value, BuildContext context) {
    if (!hasSubmitted) return null;
    if (value == null || value.isEmpty) {
      return AppLocalizations.of(context)!.translate('name_required') ??
          'Name is required';
    }
    if (value.length < 2) {
      return AppLocalizations.of(context)!.translate('name_length') ??
          'Name must be at least 2 characters';
    }
    return null;
  }
}