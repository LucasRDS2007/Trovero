import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:trovero/shared/theme/app_colors.dart';
import 'package:trovero/shared/theme/app_sizes.dart';
import 'package:trovero/shared/widgets/app_band.dart';

/// Convite para uma ação em uma área vazia, como criar o primeiro registro.
class AppInviteBand extends StatelessWidget {
  const AppInviteBand({
    super.key,
    required this.title,
    required this.message,
    required this.onTap,
    this.icon = LucideIcons.plus,
    this.closed = false,
  });

  final String title;
  final String message;
  final VoidCallback onTap;
  final IconData icon;

  /// Ver `AppBand.closed`: para quando não há outra faixa embaixo.
  final bool closed;

  static const double minHeight = 224;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final texts = Theme.of(context).textTheme;

    return AppBand(
      color: colors.secondary,
      facetColor: colors.secondaryFacet,
      minHeight: minHeight,
      closed: closed,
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
            child: Icon(icon, size: 28, color: colors.onPrimary),
          ),
        ],
      ),
    );
  }
}
