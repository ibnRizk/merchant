import 'package:flutter/material.dart';

import '../../../../core/utils/values/app_colors.dart';
import '../../../../core/utils/values/strings.dart';
import '../../domain/entities/product_offer.dart';
import '../../domain/params/offer_draft.dart';

extension OfferStatusDisplay on OfferStatus {
  String get label => switch (this) {
    OfferStatus.active => Strings.offerActive,
    OfferStatus.scheduled => Strings.offerScheduled,
    OfferStatus.expired => Strings.offerExpired,
  };

  /// Pill colors: (background, text).
  (Color, Color) pillColors(AppColors colors) => switch (this) {
    OfferStatus.active => (colors.successContainer, colors.success),
    OfferStatus.scheduled => (colors.info.withValues(alpha: 0.12), colors.info),
    OfferStatus.expired => (colors.border, colors.textSecondary),
  };
}

extension OfferErrorDisplay on OfferError {
  String get message => switch (this) {
    OfferError.invalidDiscount => Strings.offerInvalidDiscount,
    OfferError.percentTooHigh => Strings.offerPercentTooHigh,
    OfferError.amountTooHigh => Strings.offerAmountTooHigh,
    OfferError.endBeforeStart => Strings.offerEndBeforeStart,
    OfferError.endInPast => Strings.offerEndInPast,
  };
}
