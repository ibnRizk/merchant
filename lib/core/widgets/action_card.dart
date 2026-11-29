import 'package:flutter/material.dart';

import '../utils/values/app_colors.dart';

/// Surface-colored summary card: title/subtitle on the right, a small
/// primary-tinted action button on the left. Shared by the home
/// "تحتاج انتباهك" list and the orders tab's collapsed order rows.
class ActionCard extends StatelessWidget {
  const ActionCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.onTap,
    this.badgeCount = 0,
  });

  final String title;
  final String subtitle;
  final String actionLabel;
  final VoidCallback onTap;

  /// Shown as a count badge next to the title, and the card is tinted to
  /// stand out; nothing when 0.
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    final bool highlighted = badgeCount > 0;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: highlighted ? colors.primaryLight : colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: highlighted ? colors.primary : colors.border),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Flexible(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.start,
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                    if (highlighted) ...<Widget>[
                      const SizedBox(width: 8),
                      _buildBadge(colors),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.start,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 12.5,
                    fontWeight: FontWeight.w400,
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          _buildActionButton(context),
        ],
      ),
    );
  }

  Widget _buildBadge(AppColors colors) => Container(
    constraints: const BoxConstraints(minWidth: 22, minHeight: 22),
    padding: const EdgeInsets.symmetric(horizontal: 6),
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: colors.primary,
      borderRadius: BorderRadius.circular(11),
    ),
    child: Text(
      badgeCount > 99 ? '99+' : '$badgeCount',
      style: const TextStyle(
        fontFamily: 'Cairo',
        fontSize: 11.5,
        fontWeight: FontWeight.w700,
        color: Colors.white,
      ),
    ),
  );

  Widget _buildActionButton(BuildContext context) {
    final AppColors colors = context.colors;
    return Material(
      // On a highlighted card the tint is the card's own: use the surface.
      color: badgeCount > 0 ? colors.surface : colors.primaryLight,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Text(
            actionLabel,
            maxLines: 1,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: colors.primary,
            ),
          ),
        ),
      ),
    );
  }
}
