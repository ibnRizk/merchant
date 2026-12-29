import 'package:flutter_test/flutter_test.dart';
import 'package:ssm_merchant/features/menu/domain/entities/product_offer.dart';
import 'package:ssm_merchant/features/menu/domain/params/offer_draft.dart';

void main() {
  final DateTime now = DateTime(2026, 12, 28, 12);

  OfferError? errorOf(
    double discount, {
    OfferDiscountType type = OfferDiscountType.percent,
    DateTime? startsAt,
    DateTime? endsAt,
  }) => OfferDraft(
    discount: discount,
    type: type,
    startsAt: startsAt,
    endsAt: endsAt,
  ).validationError(price: 50, now: now);

  group('validationError', () {
    test('accepts an open-ended offer', () => expect(errorOf(20), isNull));

    test('refuses a zero discount', () {
      expect(errorOf(0), OfferError.invalidDiscount);
    });

    test('refuses 100 percent', () {
      expect(errorOf(100), OfferError.percentTooHigh);
    });

    test('refuses an amount equal to the price', () {
      expect(
        errorOf(50, type: OfferDiscountType.amount),
        OfferError.amountTooHigh,
      );
    });

    test('compares the price with amounts only', () {
      expect(errorOf(60), isNull);
    });

    test('refuses an end that is not after the start', () {
      final DateTime start = now.add(const Duration(days: 1));
      expect(
        errorOf(20, startsAt: start, endsAt: start),
        OfferError.endBeforeStart,
      );
    });

    test('refuses an end in the past', () {
      expect(
        errorOf(20, endsAt: now.subtract(const Duration(minutes: 1))),
        OfferError.endInPast,
      );
    });

    test('accepts a start in the past', () {
      expect(
        errorOf(20, startsAt: now.subtract(const Duration(days: 1))),
        isNull,
      );
    });
  });

  group('matches', () {
    final OfferDraft draft = OfferDraft(
      discount: 20,
      type: OfferDiscountType.percent,
      startsAt: now,
    );

    test('the saved offer, even with times in another zone', () {
      expect(
        draft.matches(
          ProductOffer(
            discount: 20,
            type: OfferDiscountType.percent,
            startsAt: now.toUtc(),
          ),
        ),
        isTrue,
      );
    });

    test('not one with another period', () {
      expect(
        draft.matches(
          ProductOffer(
            discount: 20,
            type: OfferDiscountType.percent,
            startsAt: now,
            endsAt: now.add(const Duration(days: 1)),
          ),
        ),
        isFalse,
      );
    });

    test('never when there is no offer', () {
      expect(draft.matches(null), isFalse);
    });
  });
}
