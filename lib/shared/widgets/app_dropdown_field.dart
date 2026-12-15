import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';
import 'app_input_decoration.dart';

class AppDropdownField<T> extends StatelessWidget {
  const AppDropdownField({
    required this.label,
    required this.hintText,
    required this.items,
    required this.onChanged,
    super.key,
    this.value,
    this.prefixIcon,
    this.validator,
    this.helperText,
    this.enabled = true,
  });

  final String label;
  final String hintText;
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final IconData? prefixIcon;
  final String? Function(T?)? validator;
  final String? helperText;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label.isNotEmpty) ...[
          Text(label, style: textTheme.labelMedium),
          const SizedBox(height: AppSpacing.xs),
        ],
        DropdownButtonFormField<T>(
          initialValue: value,
          items: items,
          onChanged: enabled ? onChanged : null,
          validator: validator,
          isExpanded: true,
          style: textTheme.bodyMedium,
          dropdownColor: Theme.of(context).colorScheme.surfaceContainerLow,
          decoration: buildAppInputDecoration(
            context,
            hintText: hintText,
            prefixIcon: prefixIcon,
            helperText: helperText,
          ),
        ),
      ],
    );
  }
}