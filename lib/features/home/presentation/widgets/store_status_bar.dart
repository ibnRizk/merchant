import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/entities/store_availability.dart';
import '../../../../core/utils/values/app_colors.dart';
import '../../../../core/utils/values/strings.dart';

/// The availability button: whether customers can order right now, why,
/// and a three-way choice of open now / follow the working hours / closed.
/// Green while orders are accepted, neutral otherwise.
class StoreStatusBar extends StatelessWidget {
  const StoreStatusBar({
    super.key,
    required this.availability,
    required this.isUpdating,
    required this.loadFailed,
    required this.onModeChanged,
    required this.onRetry,
  });

  /// `null` while loading (or after a failed first load).
  final StoreAvailability? availability;
  final bool isUpdating;
  final bool loadFailed;
  final ValueChanged<AvailabilityMode> onModeChanged;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    final StoreAvailability? current = availability;
    final bool accepting = current?.isAcceptingOrders ?? false;
    final Color foreground = accepting ? colors.success : colors.textSecondary;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: accepting ? colors.successContainer : colors.surface,
        borderRadius: BorderRadius.circular(14),
        border: accepting ? null : Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                accepting
                    ? Icons.storefront_rounded
                    : Icons.store_mall_directory_outlined,
                size: 20,
                color: foreground,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      current == null
                          ? (loadFailed
                                ? Strings.availabilityLoadFailed
                                : Strings.loading)
                          : (accepting
                                ? Strings.storeOpen
                                : Strings.storeClosed),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.start,
                      style: TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: foreground,
                      ),
                    ),
                    if (current != null)
                      Text(
                        _hintOf(current),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.start,
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 12,
                          color: colors.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
              if (isUpdating)
                SizedBox.square(
                  dimension: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: colors.primary,
                  ),
                )
              else if (current == null && loadFailed)
                TextButton(
                  onPressed: onRetry,
                  child: Text(
                    Strings.retry,
                    style: const TextStyle(
                      fontFamily: 'Cairo',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          if (current != null) ...<Widget>[
            const SizedBox(height: 12),
            AbsorbPointer(
              absorbing: isUpdating,
              child: _ModeSelector(
                modes: current.modes,
                selected: current.mode,
                onChanged: onModeChanged,
              ),
            ),
          ],
        ],
      ),
    );
  }

  static String _hintOf(StoreAvailability availability) =>
      switch (availability.mode) {
        AvailabilityMode.open => Strings.availabilityOpenHint,
        AvailabilityMode.closed => Strings.availabilityClosedHint,
        AvailabilityMode.schedule when !availability.hasWorkingHours =>
          Strings.availabilityNoHoursHint,
        AvailabilityMode.schedule when availability.withinWorkingHours =>
          Strings.availabilityScheduleOpenHint,
        AvailabilityMode.schedule => Strings.availabilityScheduleClosedHint,
        AvailabilityMode.unknown => '',
      };
}

/// One segment per mode the server accepts.
class _ModeSelector extends StatelessWidget {
  const _ModeSelector({
    required this.modes,
    required this.selected,
    required this.onChanged,
  });

  final List<AvailabilityMode> modes;
  final AvailabilityMode selected;
  final ValueChanged<AvailabilityMode> onChanged;

  static String labelOf(AvailabilityMode mode) => switch (mode) {
    AvailabilityMode.open => Strings.availabilityModeOpen,
    AvailabilityMode.schedule => Strings.availabilityModeSchedule,
    AvailabilityMode.closed => Strings.availabilityModeClosed,
    AvailabilityMode.unknown => '',
  };

  static IconData iconOf(AvailabilityMode mode) => switch (mode) {
    AvailabilityMode.open => Icons.lock_open_rounded,
    AvailabilityMode.schedule => Icons.schedule_rounded,
    AvailabilityMode.closed => Icons.do_not_disturb_on_outlined,
    AvailabilityMode.unknown => Icons.help_outline_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        children: <Widget>[
          for (final AvailabilityMode mode in modes)
            Expanded(
              child: _Segment(
                label: labelOf(mode),
                icon: iconOf(mode),
                isSelected: mode == selected,
                onTap: () => onChanged(mode),
              ),
            ),
        ],
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    final Color foreground = isSelected
        ? Theme.of(context).colorScheme.onPrimary
        : colors.textSecondary;

    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          if (isSelected) return;
          HapticFeedback.selectionClick();
          onTap();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          decoration: BoxDecoration(
            color: isSelected ? colors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(icon, size: 15, color: foreground),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                    color: foreground,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
