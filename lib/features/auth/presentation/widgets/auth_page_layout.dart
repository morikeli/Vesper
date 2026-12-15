import 'package:flutter/material.dart';

import '../../../../shared/theme/app_spacing.dart';
import 'auth_brand_header.dart';

class AuthPageLayout extends StatelessWidget {
  const AuthPageLayout({
    required this.content,
    required this.footer,
    super.key,
    this.header,
  });

  final Widget content;
  final Widget footer;
  final Widget? header;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xl,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - 48,
                ),
                child: IntrinsicHeight(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          header ?? const AuthBrandHeader(),
                          const Spacer(),
                          content,
                          const Spacer(),
                          footer,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
