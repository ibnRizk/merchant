import '../../../../../core/entities/store_availability.dart';

/// The store's availability button.
final class StoreStatusState {
  /// `null` until the first load succeeds.
  final StoreAvailability? availability;

  /// The mode being applied; the button already shows it.
  final AvailabilityMode? pendingMode;

  /// The first load failed, so there is nothing to show but a retry.
  final bool loadFailed;

  /// The last change failed and was reverted. A new instance per failure,
  /// so a listener can tell it apart.
  final StoreStatusFailure? failure;

  const StoreStatusState({
    this.availability,
    this.pendingMode,
    this.loadFailed = false,
    this.failure,
  });

  bool get isUpdating => pendingMode != null;
}

final class StoreStatusFailure {
  final String message;

  // Not const: each failure must be a distinct instance.
  StoreStatusFailure(this.message);
}
