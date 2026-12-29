import 'package:equatable/equatable.dart';

import '../entities/product_offer.dart';

/// The offer section's values: body of
/// `PUT /vendor/catalog/items/{id}/offer`.
class OfferDraft extends Equatable {
  final double discount;
  final OfferDiscountType type;

  /// `null` starts the offer right away.
  final DateTime? startsAt;

  /// `null` keeps it running until it is deleted.
  final DateTime? endsAt;

  const OfferDraft({
    required this.discount,
    required this.type,
    this.startsAt,
    this.endsAt,
  });

  /// Whether saving this would leave [offer] as it is.
  bool matches(ProductOffer? offer) =>
      offer != null &&
      offer.discount == discount &&
      offer.type == type &&
      _sameMoment(offer.startsAt, startsAt) &&
      _sameMoment(offer.endsAt, endsAt);

  /// Why this offer can't be saved on a product sold at [price], or `null`
  /// when it can.
  OfferError? validationError({required double price, required DateTime now}) {
    if (discount <= 0) return OfferError.invalidDiscount;
    if (type == OfferDiscountType.percent && discount >= 100) {
      return OfferError.percentTooHigh;
    }
    if (type == OfferDiscountType.amount && discount >= price) {
      return OfferError.amountTooHigh;
    }
    final DateTime? end = endsAt;
    if (end == null) return null;
    final DateTime? start = startsAt;
    if (start != null && !end.isAfter(start)) return OfferError.endBeforeStart;
    if (!end.isAfter(now)) return OfferError.endInPast;
    return null;
  }

  static bool _sameMoment(DateTime? a, DateTime? b) =>
      a == null || b == null ? a == b : a.isAtSameMomentAs(b);

  @override
  List<Object?> get props => [discount, type, startsAt, endsAt];
}

enum OfferError {
  invalidDiscount,
  percentTooHigh,
  amountTooHigh,
  endBeforeStart,
  endInPast,
}
