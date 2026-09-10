import 'package:flutter/material.dart';

import '../tokens/app_tokens.dart';

class AppTextField extends StatelessWidget {
  final String? label;
  final String? hintText;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final String? errorText;
  final bool autofocus;
  final FocusNode? focusNode;

  const AppTextField({
    super.key,
    this.label,
    this.hintText,
    this.controller,
    this.onChanged,
    this.onSubmitted,
    this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.keyboardType,
    this.errorText,
    this.autofocus = false,
    this.focusNode,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null) ...[
          Text(
            label!,
            style: AppTypography.labelMedium.copyWith(
              color: context.appColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.spacing6),
        ],
        SizedBox(
          height: ColorPalette.heightRegular,
          child: TextField(
            controller: controller,
            focusNode: focusNode,
            autofocus: autofocus,
            obscureText: obscureText,
            keyboardType: keyboardType,
            onChanged: onChanged,
            onSubmitted: onSubmitted,
            style: AppTypography.bodyMedium.copyWith(
              color: context.appColors.textPrimary,
            ),
            cursorColor: context.appColors.goldAccent,
            decoration: InputDecoration(
              isDense: true,
              hintText: hintText,
              hintStyle: AppTypography.bodyMedium.copyWith(
                color: context.appColors.textMuted,
              ),
              prefixIcon: prefixIcon != null
                  ? IconTheme(
                      data: IconThemeData(
                        color: context.appColors.textSecondary,
                        size: 16,
                      ),
                      child: prefixIcon!,
                    )
                  : null,
              suffixIcon: suffixIcon != null
                  ? IconTheme(
                      data: IconThemeData(
                        color: context.appColors.textSecondary,
                        size: 16,
                      ),
                      child: suffixIcon!,
                    )
                  : null,
              filled: true,
              fillColor: context.appColors.surfaceCard,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.spacing12,
                vertical: AppSpacing.spacing8,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: AppRadius.border8,
                borderSide: BorderSide(
                  color: context.appColors.borderCard,
                  width: 1,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: AppRadius.border8,
                borderSide: BorderSide(
                  color: context.appColors.goldAccent,
                  width: 1.5,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: AppRadius.border8,
                borderSide: BorderSide(
                  color: context.appColors.danger,
                  width: 1,
                ),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: AppRadius.border8,
                borderSide: BorderSide(
                  color: context.appColors.danger,
                  width: 1.5,
                ),
              ),
            ),
          ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: AppSpacing.spacing4),
          Text(
            errorText!,
            style: AppTypography.bodySmall.copyWith(
              color: context.appColors.danger,
            ),
          ),
        ],
      ],
    );
  }
}
