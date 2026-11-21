import 'package:flutter/material.dart';

import '../../../../core/utils/values/strings.dart';
import '../../../../core/widgets/reason_sheet.dart';

/// The preset reasons a pharmacy declines a request for.
enum PharmacyRejectReason {
  medicineUnavailable,
  prescriptionUnclear,
  prescriptionRequired,

  /// The merchant writes the reason; a note is required.
  other;

  String get label => switch (this) {
    medicineUnavailable => Strings.pharmacyRejectMedicineUnavailable,
    prescriptionUnclear => Strings.pharmacyRejectPrescriptionUnclear,
    prescriptionRequired => Strings.pharmacyRejectPrescriptionRequired,
    other => Strings.rejectReasonOther,
  };
}

/// The `reason` text sent to the server, which may show it to the customer
/// as is: the preset's label (in the app's language), with the note after
/// it when one was typed; for [PharmacyRejectReason.other], the note alone.
String pharmacyRejectReasonText(PharmacyRejectReason reason, String note) {
  final String typed = note.trim();
  if (reason == PharmacyRejectReason.other) return typed;
  return typed.isEmpty ? reason.label : '${reason.label} — $typed';
}

/// Asks why the pharmacy declines the request, as an order rejection does,
/// and resolves to the readable reason to send; `null` when dismissed.
Future<String?> showRejectPharmacyRequestSheet(BuildContext context) async {
  final ({PharmacyRejectReason reason, String note})? decision =
      await showReasonSheet<PharmacyRejectReason>(
        context,
        title: Strings.rejectPharmacyRequestTitle,
        reasonLabel: Strings.rejectReasonLabel,
        confirmLabel: Strings.rejectPharmacyRequest,
        reasons: PharmacyRejectReason.values,
        label: (PharmacyRejectReason reason) => reason.label,
        requiresNote: (PharmacyRejectReason reason) =>
            reason == PharmacyRejectReason.other,
        requiredNoteHint: Strings.pharmacyRejectOtherHint,
      );
  if (decision == null) return null;
  return pharmacyRejectReasonText(decision.reason, decision.note);
}
