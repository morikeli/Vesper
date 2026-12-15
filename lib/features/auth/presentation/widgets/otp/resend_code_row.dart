import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../../shared/theme/app_radius.dart';
import '../../../../../shared/theme/app_spacing.dart';

class ResendCodeRow extends StatefulWidget {
  const ResendCodeRow({
    required this.onResend,
    super.key,
    this.initialSeconds = 42,
  });

  final int initialSeconds;
  final VoidCallback onResend;

  @override
  State<ResendCodeRow> createState() => _ResendCodeRowState();
}

class _ResendCodeRowState extends State<ResendCodeRow> {
  Timer? _timer;
  late int _remaining;

  @override
  void initState() {
    super.initState();

    _remaining = widget.initialSeconds;
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remaining <= 1) {
        timer.cancel();

        setState(() {
          _remaining = 0;
        });
      } else {
        setState(() {
          _remaining--;
        });
      }
    });
  }

  String get _formattedTime {
    final minutes = (_remaining ~/ 60).toString().padLeft(2, '0');
    final seconds = (_remaining % 60).toString().padLeft(2, '0');

    return '$minutes:$seconds';
  }

  void _resend() {
    widget.onResend();

    setState(() {
      _remaining = widget.initialSeconds;
    });

    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        border: Border.all(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        children: [
          Icon(Icons.schedule, color: colors.onSurfaceVariant, size: 20),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text.rich(
              TextSpan(
                text: 'Resend available in ',
                style: textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
                children: [
                  TextSpan(
                    text: _formattedTime,
                    style: textTheme.labelMedium?.copyWith(
                      color: colors.onSurface,
                      fontFamily: 'SourceCodePro',
                    ),
                  ),
                ],
              ),
            ),
          ),
          TextButton(
            onPressed: _remaining == 0 ? _resend : null,
            child: const Text('Resend'),
          ),
        ],
      ),
    );
  }
}
