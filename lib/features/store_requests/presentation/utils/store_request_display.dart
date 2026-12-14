import 'package:flutter/material.dart';

import '../../../../core/utils/values/app_colors.dart';
import '../../../../core/utils/values/strings.dart';
import '../../domain/entities/store_request.dart';

extension StoreRequestStatusDisplay on StoreRequestStatus {
  String get label => switch (this) {
    StoreRequestStatus.pending => Strings.storeRequestPending,
    StoreRequestStatus.quoted => Strings.storeRequestQuoted,
    StoreRequestStatus.converted => Strings.storeRequestConverted,
    StoreRequestStatus.rejected => Strings.statusRejected,
    StoreRequestStatus.declined => Strings.storeRequestDeclined,
    StoreRequestStatus.cancelled => Strings.storeRequestCancelled,
    StoreRequestStatus.expired => Strings.storeRequestExpired,
    StoreRequestStatus.unknown => Strings.statusUnknown,
  };

  /// Pill colors: (background, text).
  (Color, Color) pillColors(AppColors colors) => switch (this) {
    StoreRequestStatus.pending => (colors.primaryLight, colors.primary),
    StoreRequestStatus.quoted => (
      colors.info.withValues(alpha: 0.12),
      colors.info,
    ),
    StoreRequestStatus.converted => (colors.successContainer, colors.success),
    StoreRequestStatus.rejected ||
    StoreRequestStatus.declined ||
    StoreRequestStatus.cancelled => (colors.errorContainer, colors.error),
    StoreRequestStatus.expired || StoreRequestStatus.unknown => (
      colors.border,
      colors.textSecondary,
    ),
  };
}

extension StoreQuoteErrorDisplay on StoreQuoteError {
  String get message => switch (this) {
    StoreQuoteError.invalidAmount => Strings.quoteAmountInvalid,
    StoreQuoteError.missingSummary => Strings.quoteSummaryRequired,
    StoreQuoteError.invalidValidity => Strings.quoteValidMinutesInvalid,
  };
}
