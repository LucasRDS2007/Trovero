import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:trovero/shared/theme/app_colors.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/widgets/app_band.dart';

/// Convite para criar o primeiro registro de uma área vazia.
class AppInviteBand extends StatelessWidget {
  const AppInviteBand({
    super.key,
    required this.title,
    required this.message,
    required this.onTap,
  });

  final String title;
  final String message;
  final VoidCallback onTap;

  static const double minHeight = 224;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final texts = Theme.of(context).textTheme;

    return AppBand(
      color: colors.secondary,
      facetColor: colors.secondaryFacet,
      minHeight: minHeight,
      onTap: onTap,
      child: Row(
        spacing: 14,
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSizes.sm,
              children: [
                Text(
                  title,
                  style: texts.headlineMedium!.copyWith(
                    color: colors.onSecondary,
                  ),
                ),
                Text(
                  message,
                  style: texts.titleMedium!.copyWith(
                    color: colors.onSecondary,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: colors.primary,
              shape: BoxShape.circle,
            ),
            child: Icon(LucideIcons.plus, size: 28, color: colors.onPrimary),
          ),
        ],
      ),
    );
  }
}
