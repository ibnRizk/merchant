import 'package:flutter/material.dart';

import '../../../../core/utils/values/strings.dart';
import '../../../../core/widgets/reason_sheet.dart';
import '../../domain/params/order_command.dart';

typedef RejectDecision = ({RejectReason reason, String note});
typedef CancelDecision = ({CancelReason reason, String note});

/// Asks for a rejection reason (required by the API) and an optional note.
/// Resolves to `null` when dismissed.
Future<RejectDecision?> showRejectOrderSheet(BuildContext context) async {
  return showReasonSheet<RejectReason>(
    context,
    title: Strings.rejectOrderTitle,
    reasonLabel: Strings.rejectReasonLabel,
    confirmLabel: Strings.rejectOrder,
    reasons: RejectReason.values,
    label: (RejectReason reason) => switch (reason) {
      RejectReason.itemUnavailable => Strings.rejectReasonItemUnavailable,
      RejectReason.storeBusy => Strings.rejectReasonStoreBusy,
      RejectReason.storeClosing => Strings.rejectReasonStoreClosing,
      RejectReason.other => Strings.rejectReasonOther,
    },
  );
}

/// Asks why an accepted order is being cancelled (required by the API) and
/// for an optional note. Resolves to `null` when dismissed.
Future<CancelDecision?> showCancelOrderSheet(BuildContext context) async {
  return showReasonSheet<CancelReason>(
    context,
    title: Strings.cancelOrderTitle,
    reasonLabel: Strings.cancelReasonLabel,
    confirmLabel: Strings.cancelOrder,
    reasons: CancelReason.values,
    label: (CancelReason reason) => switch (reason) {
      CancelReason.itemUnavailable => Strings.rejectReasonItemUnavailable,
      CancelReason.storeClosing => Strings.rejectReasonStoreClosing,
      CancelReason.customerRequest => Strings.cancelReasonCustomerRequest,
      CancelReason.other => Strings.rejectReasonOther,
    },
  );
}
