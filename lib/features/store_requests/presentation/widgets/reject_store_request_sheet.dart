import 'package:flutter/material.dart';

import '../../../../core/utils/values/strings.dart';
import '../../../../core/widgets/reason_sheet.dart';

/// The preset reasons a store declines a request for.
enum StoreRejectReason {
  itemsUnavailable,
  cantDeliver,
  busy,

  /// The merchant writes the reason; a note is required.
  other;

  String get label => switch (this) {
    itemsUnavailable => Strings.storeRejectItemsUnavailable,
    cantDeliver => Strings.storeRejectCantDeliver,
    busy => Strings.storeRejectBusy,
    other => Strings.rejectReasonOther,
  };
}

/// The `reason` text sent to the server, which may show it to the customer
/// as is: the preset's label (in the app's language), with the note after
/// it when one was typed; for [StoreRejectReason.other], the note alone.
String storeRejectReasonText(StoreRejectReason reason, String note) {
  final String typed = note.trim();
  if (reason == StoreRejectReason.other) return typed;
  return typed.isEmpty ? reason.label : '${reason.label} — $typed';
}

/// Asks why the store declines the request and resolves to the readable
/// reason to send; `null` when dismissed.
Future<String?> showRejectStoreRequestSheet(BuildContext context) async {
  final ({StoreRejectReason reason, String note})? decision =
      await showReasonSheet<StoreRejectReason>(
        context,
        title: Strings.rejectPharmacyRequestTitle,
        reasonLabel: Strings.rejectReasonLabel,
        confirmLabel: Strings.rejectPharmacyRequest,
        reasons: StoreRejectReason.values,
        label: (StoreRejectReason reason) => reason.label,
        requiresNote: (StoreRejectReason reason) =>
            reason == StoreRejectReason.other,
        requiredNoteHint: Strings.pharmacyRejectOtherHint,
      );
  if (decision == null) return null;
  return storeRejectReasonText(decision.reason, decision.note);
}
