import 'package:flutter/material.dart';
import 'package:popular_movies/core/theme/theme_extensions.dart';
import 'package:popular_movies/core/utils/constants/app_constants.dart';

/// Theme-aware search field shell shared by home and search headers.
class AppSearchField extends StatefulWidget {
  const AppSearchField({
    super.key,
    required this.controller,
    required this.hintText,
    this.focusNode,
    this.onChanged,
    this.onSubmitted,
    this.onClear,
    this.leading,
    this.leadingSpacing,
    this.trailing,
    this.autofocus = false,
    this.textInputAction,
    this.padding,
    this.contentPadding,
    this.showFocusBorder = false,
    this.textStyle,
    this.hintStyle,
    this.cursorColor,
    this.clearSemanticLabel,
  });

  final TextEditingController controller;
  final FocusNode? focusNode;
  final String hintText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onClear;
  final Widget? leading;
  final double? leadingSpacing;
  final Widget? trailing;
  final bool autofocus;
  final TextInputAction? textInputAction;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? contentPadding;
  final bool showFocusBorder;
  final TextStyle? textStyle;
  final TextStyle? hintStyle;
  final Color? cursorColor;
  final String? clearSemanticLabel;

  @override
  State<AppSearchField> createState() => _AppSearchFieldState();
}

class _AppSearchFieldState extends State<AppSearchField> {
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    widget.focusNode?.addListener(_onFocusChanged);
    _focused = widget.focusNode?.hasFocus ?? false;
  }

  @override
  void didUpdateWidget(covariant AppSearchField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      oldWidget.focusNode?.removeListener(_onFocusChanged);
      widget.focusNode?.addListener(_onFocusChanged);
      _focused = widget.focusNode?.hasFocus ?? false;
    }
  }

  @override
  void dispose() {
    widget.focusNode?.removeListener(_onFocusChanged);
    super.dispose();
  }

  void _onFocusChanged() {
    if (mounted) setState(() => _focused = widget.focusNode?.hasFocus ?? false);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dimens = context.dimens;
    final typography = context.typography;
    final colorScheme = Theme.of(context).colorScheme;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return AnimatedContainer(
      duration: reduceMotion
          ? Duration.zero
          : AppConstants.stateTransitionDuration,
      curve: Curves.easeOut,
      padding: widget.padding ?? EdgeInsets.symmetric(horizontal: dimens.dim16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(dimens.dim32),
        border: Border.all(
          color: widget.showFocusBorder && _focused
              ? colors.governorBayApprox
              : colors.outlineVariant,
          width: dimens.dim1,
        ),
        boxShadow: [
          BoxShadow(
            color: colors.navBarShadow,
            blurRadius: dimens.dim8,
            offset: Offset(0, dimens.dim2),
          ),
        ],
      ),
      child: Row(
        children: [
          if (widget.leading != null) widget.leading!,
          if (widget.leading != null)
            SizedBox(width: widget.leadingSpacing ?? dimens.dim8),
          Expanded(
            child: TextField(
              controller: widget.controller,
              focusNode: widget.focusNode,
              onChanged: widget.onChanged,
              onSubmitted: widget.onSubmitted,
              autofocus: widget.autofocus,
              textInputAction: widget.textInputAction,
              style:
                  widget.textStyle ??
                  typography.smallRegular.copyWith(color: colors.mirageApprox),
              cursorColor: widget.cursorColor,
              decoration: InputDecoration(
                hintText: widget.hintText,
                hintStyle:
                    widget.hintStyle ??
                    typography.smallRegular.copyWith(color: colors.outline),
                border: InputBorder.none,
                isDense: true,
                contentPadding:
                    widget.contentPadding ??
                    EdgeInsets.symmetric(vertical: dimens.dim10),
              ),
            ),
          ),
          if (widget.onClear != null)
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: widget.controller,
              builder: (context, value, _) => value.text.isEmpty
                  ? const SizedBox.shrink()
                  : Semantics(
                      button: true,
                      label: widget.clearSemanticLabel,
                      child: IconButton(
                        onPressed: widget.onClear,
                        icon: const Icon(Icons.close_rounded),
                        iconSize: dimens.dim18,
                        color: colors.rhinoApprox,
                        splashRadius: dimens.dim20,
                      ),
                    ),
            ),
          if (widget.trailing != null) widget.trailing!,
        ],
      ),
    );
  }
}
