import 'package:flutter/material.dart';

import 'package:bioquest/shared/ui/candy_pill_button.dart';

class CandyActionButton extends StatelessWidget {
  const CandyActionButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return CandyPillButton(
      label: label,
      icon: icon,
      onPressed: onPressed,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 22),
    );
  }
}
