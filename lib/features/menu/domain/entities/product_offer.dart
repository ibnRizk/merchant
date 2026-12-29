import 'package:equatable/equatable.dart';

enum OfferDiscountType {
  percent('percent'),
  amount('amount');

  /// `discount_type` on the API.
  final String code;

  const OfferDiscountType(this.code);
}

enum OfferStatus { active, scheduled, expired }

/// A product's discount with an optional period (`offer_settings`). Kept
/// after it ends, so the merchant can still see and renew it.
class ProductOffer extends Equatable {
  final double discount;
  final OfferDiscountType type;

  /// `null`: started as soon as it was saved.
  final DateTime? startsAt;

  /// `null`: runs until the merchant deletes it.
  final DateTime? endsAt;

  /// `null` when the server sent a status this app doesn't know.
  final OfferStatus? status;

  const ProductOffer({
    required this.discount,
    required this.type,
    this.startsAt,
    this.endsAt,
    this.status,
  });

  @override
  List<Object?> get props => [discount, type, startsAt, endsAt, status];
}
