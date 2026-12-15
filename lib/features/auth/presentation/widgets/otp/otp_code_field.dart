import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../shared/theme/app_radius.dart';
import '../../../../../shared/theme/app_spacing.dart';

class OtpCodeField extends StatefulWidget {
  const OtpCodeField({
    required this.onChanged,
    super.key,
    this.length = 6,
  }) : assert(length > 0, "OTP length must be greater than 0.");

  final int length;
  final ValueChanged<String> onChanged;

  @override
  State<OtpCodeField> createState() => _OtpCodeFieldState();
}

class _OtpCodeFieldState extends State<OtpCodeField> {
  late final List<TextEditingController> _controllers;
  late final List<FocusNode> _focusNodes;

  @override
  void initState() {
    super.initState();

    _controllers = List.generate(widget.length, (_) => TextEditingController());

    _focusNodes = List.generate(widget.length, (_) => FocusNode());
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }

    for (final node in _focusNodes) {
      node.dispose();
    }

    super.dispose();
  }

  void _handleChange(int index, String value) {
    // Handle pasting multiple digits.
    if (value.length > 1) {
      final digits = value.replaceAll(RegExp(r"\D"), "");

      // Clear the current and subsequent fields.
      for (var i = index; i < widget.length; i++) {
        _controllers[i].clear();
      }

      // Distribute the pasted digits across the fields.
      final availableDigits = digits
          .split('')
          .take(widget.length - index)
          .toList();

      for (var i = 0; i < availableDigits.length; i++) {
        _controllers[index + i].value = TextEditingValue(
          text: availableDigits[i],
          selection: const TextSelection.collapsed(offset: 1),
        );
      }

      if (availableDigits.isNotEmpty) {
        final lastIndex = index + availableDigits.length - 1;
        _focusNodes[lastIndex].requestFocus();
      }

      _notifyChanged();
      return;
    }

    if (value.isNotEmpty) {
      // Move to the next field after entering a digit.
      if (index < widget.length - 1) {
        _focusNodes[index + 1].requestFocus();
      }
    } else if (index > 0) {
      // Move backwards when the current digit is deleted.
      _focusNodes[index - 1].requestFocus();
    }

    _notifyChanged();
  }

  void _notifyChanged() {
    final code = _controllers.map((controller) => controller.text).join();

    widget.onChanged(code);
  }

  Widget _buildDigitField(int index, ColorScheme colors, TextTheme textTheme) {
    return Expanded(
      child: SizedBox(
        height: 48,
        child: TextField(
          controller: _controllers[index],
          focusNode: _focusNodes[index],
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          textInputAction: index == widget.length - 1
              ? TextInputAction.done
              : TextInputAction.next,
          style: textTheme.titleLarge,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          autofillHints: index == 0 ? const [AutofillHints.oneTimeCode] : null,
          decoration: InputDecoration(
            counterText: '',
            hintText: '·',
            filled: true,
            fillColor: colors.surfaceContainer,
            contentPadding: EdgeInsets.zero,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.sm),
              borderSide: BorderSide(color: colors.outlineVariant),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.sm),
              borderSide: BorderSide(color: colors.outlineVariant),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.sm),
              borderSide: BorderSide(color: colors.primary, width: 2),
            ),
          ),
          onChanged: (value) {
            _handleChange(index, value);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        for (var i = 0; i < widget.length; i++) ...[
          if (i > 0) const SizedBox(width: AppSpacing.sm),
          _buildDigitField(i, colors, textTheme),
        ],
      ],
    );
  }
}
