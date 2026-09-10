import 'dart:async';

import 'package:flutter/material.dart';

import '../tokens/app_tokens.dart';

class AppSearchField extends StatefulWidget {
  final String hintText;
  final ValueChanged<String> onChanged;
  final VoidCallback? onClear;
  final String? initialValue;
  final String? shortcutHint;
  final Duration debounceDuration;
  final double width;
  final FocusNode? focusNode;

  const AppSearchField({
    super.key,
    this.hintText = 'Search wishes...',
    required this.onChanged,
    this.onClear,
    this.initialValue,
    this.shortcutHint,
    this.debounceDuration = const Duration(milliseconds: 250),
    this.width = 280.0,
    this.focusNode,
  });

  @override
  State<AppSearchField> createState() => _AppSearchFieldState();
}

class _AppSearchFieldState extends State<AppSearchField> {
  late final TextEditingController _controller;
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onTextChanged(String text) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(widget.debounceDuration, () {
      widget.onChanged(text);
    });
    setState(() {});
  }

  void _clear() {
    _controller.clear();
    widget.onChanged('');
    if (widget.onClear != null) {
      widget.onClear!();
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.width,
      height: ColorPalette.heightRegular,
      child: TextField(
        controller: _controller,
        focusNode: widget.focusNode,
        onChanged: _onTextChanged,
        style: AppTypography.bodyMedium.copyWith(
          color: context.appColors.textPrimary,
        ),
        cursorColor: context.appColors.goldAccent,
        decoration: InputDecoration(
          isDense: true,
          hintText: widget.hintText,
          hintStyle: AppTypography.bodySmall.copyWith(
            color: context.appColors.textMuted,
          ),
          prefixIcon: Icon(
            Icons.search,
            size: 16,
            color: context.appColors.textSecondary,
          ),
          suffixIcon: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_controller.text.isNotEmpty)
                IconButton(
                  icon: const Icon(Icons.clear, size: 14),
                  color: context.appColors.textSecondary,
                  splashRadius: 12,
                  onPressed: _clear,
                )
              else if (widget.shortcutHint != null)
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.spacing8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: context.appColors.surfaceActive,
                      borderRadius: AppRadius.border4,
                      border: Border.all(color: context.appColors.borderSubtle),
                    ),
                    child: Text(
                      widget.shortcutHint!,
                      style: AppTypography.labelSmall.copyWith(
                        color: context.appColors.textMuted,
                        fontSize: 10,
                      ),
                    ),
                  ),
                ),
            ],
          ),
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
        ),
      ),
    );
  }
}
