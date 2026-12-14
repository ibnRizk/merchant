import 'package:flutter_test/flutter_test.dart';
import 'package:ssm_merchant/features/store_requests/domain/entities/store_request.dart';

void main() {
  group('StoreRequestStatus actions', () {
    test('only a pending request can be priced', () {
      expect(StoreRequestStatus.pending.canQuote, isTrue);
      for (final StoreRequestStatus status in StoreRequestStatus.values) {
        if (status != StoreRequestStatus.pending) {
          expect(status.canQuote, isFalse, reason: '$status');
        }
      }
    });

    test('pending and quoted requests can be rejected', () {
      expect(StoreRequestStatus.pending.canReject, isTrue);
      expect(StoreRequestStatus.quoted.canReject, isTrue);
      expect(StoreRequestStatus.converted.canReject, isFalse);
      expect(StoreRequestStatus.cancelled.canReject, isFalse);
    });

    test('an unknown status reads as unknown', () {
      expect(
        StoreRequestStatus.fromApi('archived'),
        StoreRequestStatus.unknown,
      );
      expect(StoreRequestStatus.fromApi(null), StoreRequestStatus.unknown);
    });
  });

  group('StoreRequestQuote validation', () {
    test('a complete quote is valid', () {
      expect(
        const StoreRequestQuote(itemsAmount: 80, summary: 'x').validationError,
        isNull,
      );
    });

    test('the amount must be above zero', () {
      expect(
        const StoreRequestQuote(itemsAmount: 0, summary: 'x').validationError,
        StoreQuoteError.invalidAmount,
      );
    });

    test('the summary is required', () {
      expect(
        const StoreRequestQuote(itemsAmount: 80, summary: '  ').validationError,
        StoreQuoteError.missingSummary,
      );
    });

    test('the validity is 1 to 1440 minutes', () {
      StoreQuoteError? errorFor(int minutes) => StoreRequestQuote(
        itemsAmount: 80,
        summary: 'x',
        validMinutes: minutes,
      ).validationError;

      expect(errorFor(1), isNull);
      expect(errorFor(1440), isNull);
      expect(errorFor(0), StoreQuoteError.invalidValidity);
      expect(errorFor(1441), StoreQuoteError.invalidValidity);
    });
  });

  group('StoreRequest', () {
    test('the customer pays the items plus delivery until the server says', () {
      const StoreRequest request = StoreRequest(
        id: 9,
        status: StoreRequestStatus.quoted,
        deliveryFee: 10,
        quote: StoreRequestQuote(itemsAmount: 80, summary: 'x'),
      );

      expect(request.customerTotal, 90);
    });

    test("the server's total wins", () {
      const StoreRequest request = StoreRequest(
        id: 9,
        status: StoreRequestStatus.quoted,
        deliveryFee: 10,
        totalAmount: 95,
        quote: StoreRequestQuote(itemsAmount: 80, summary: 'x'),
      );

      expect(request.customerTotal, 95);
    });

    test('no total without a delivery fee', () {
      const StoreRequest request = StoreRequest(
        id: 9,
        status: StoreRequestStatus.quoted,
        quote: StoreRequestQuote(itemsAmount: 80, summary: 'x'),
      );

      expect(request.customerTotal, isNull);
    });

    test('a quoted price past its expiry is expired', () {
      final StoreRequest request = StoreRequest(
        id: 9,
        status: StoreRequestStatus.quoted,
        quoteExpiresAt: DateTime(2026, 12, 14, 11),
      );

      expect(request.isQuoteExpired(DateTime(2026, 12, 14, 10)), isFalse);
      expect(request.isQuoteExpired(DateTime(2026, 12, 14, 12)), isTrue);
    });

    test('a rejection code is not shown as a reason', () {
      const StoreRequest cancelled = StoreRequest(
        id: 9,
        status: StoreRequestStatus.cancelled,
        rejectionReason: 'customer_cancelled',
      );
      const StoreRequest rejected = StoreRequest(
        id: 9,
        status: StoreRequestStatus.rejected,
        rejectionReason: 'الأصناف غير متوفرة',
      );

      expect(cancelled.readableRejectionReason, isEmpty);
      expect(rejected.readableRejectionReason, 'الأصناف غير متوفرة');
    });

    test('a response without photos keeps the ones already listed', () {
      const StoreRequestImage photo = StoreRequestImage(id: 5);
      const StoreRequest before = StoreRequest(
        id: 9,
        status: StoreRequestStatus.pending,
        images: <StoreRequestImage>[photo],
        imagesCount: 1,
      );
      const StoreRequest after = StoreRequest(
        id: 9,
        status: StoreRequestStatus.rejected,
      );

      final StoreRequest kept = after.keepingImagesOf(before);

      expect(kept.status, StoreRequestStatus.rejected);
      expect(kept.images, const <StoreRequestImage>[photo]);
    });
  });
}
