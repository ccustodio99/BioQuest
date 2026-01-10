import 'package:flutter/material.dart';

import 'package:bioquest/shared/ui/candy_pill_button.dart';

class CandyButton extends StatelessWidget {
  const CandyButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.gradient,
    this.padding = const EdgeInsets.symmetric(vertical: 14, horizontal: 28),
    this.textStyle,
    this.semanticLabel,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final Gradient? gradient;
  final EdgeInsetsGeometry padding;
  final TextStyle? textStyle;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return CandyPillButton(
      label: label,
      icon: icon,
      onPressed: onPressed,
      gradient: gradient,
      padding: padding,
      textStyle: textStyle,
      semanticLabel: semanticLabel,
    );
  }
}
