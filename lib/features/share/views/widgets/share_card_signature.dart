import 'package:flutter/material.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/widgets/app_logo.dart';

/// Símbolo e nome do app, no pé dos cartões.
class ShareCardSignature extends StatelessWidget {
  const ShareCardSignature({super.key});

  static const double _logoSize = 24;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: AppSizes.sm,
      children: [
        const AppLogo(size: _logoSize),
        Text(
          'Trovero',
          style: Theme.of(
            context,
          ).textTheme.headlineSmall!.copyWith(fontSize: 19),
        ),
      ],
    );
  }
}
