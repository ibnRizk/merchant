import 'package:flutter_test/flutter_test.dart';
import 'package:ssm_merchant/core/entities/store_category.dart';
import 'package:ssm_merchant/features/pharmacy/domain/entities/pharmacy_request.dart';

void main() {
  test('only submitted and quoted requests can be priced', () {
    expect(
      <PharmacyRequestStatus>[
        for (final PharmacyRequestStatus s in PharmacyRequestStatus.values)
          if (s.canQuote) s,
      ],
      <PharmacyRequestStatus>[
        PharmacyRequestStatus.submitted,
        PharmacyRequestStatus.quoted,
      ],
    );
  });

  test('a request can be rejected only while it can be priced', () {
    for (final PharmacyRequestStatus s in PharmacyRequestStatus.values) {
      expect(s.canReject, s.canQuote, reason: '$s');
    }
  });

  group('customerTotal', () {
    test("prefers the server's total", () {
      const PharmacyRequest r = PharmacyRequest(
        id: 1,
        status: PharmacyRequestStatus.quoted,
        quote: PharmacyQuote(amount: 90, summary: 'x'),
        deliveryFee: 33,
        totalAmount: 125,
      );

      expect(r.customerTotal, 125);
    });

    test('otherwise adds the delivery fee to the quote', () {
      const PharmacyRequest r = PharmacyRequest(
        id: 1,
        status: PharmacyRequestStatus.quoted,
        quote: PharmacyQuote(amount: 90, summary: 'x'),
        deliveryFee: 33,
      );

      expect(r.customerTotal, 123);
    });

    test('is unknown without a quote or a fee', () {
      expect(
        const PharmacyRequest(
          id: 1,
          status: PharmacyRequestStatus.submitted,
          deliveryFee: 33,
        ).customerTotal,
        isNull,
      );
      expect(
        const PharmacyRequest(
          id: 1,
          status: PharmacyRequestStatus.quoted,
          quote: PharmacyQuote(amount: 90, summary: 'x'),
        ).customerTotal,
        isNull,
      );
    });
  });

  test('rejected() keeps everything but the status', () {
    const PharmacyRequest r = PharmacyRequest(
      id: 1,
      status: PharmacyRequestStatus.submitted,
      customerNote: 'Panadol',
      deliveryFee: 33,
      orderId: 5,
    );

    final PharmacyRequest rejected = r.rejected();

    expect(rejected.status, PharmacyRequestStatus.rejected);
    expect(rejected.customerNote, 'Panadol');
    expect(rejected.deliveryFee, 33);
    expect(rejected.orderId, 5);
  });

  test('a quote needs a positive amount and a summary', () {
    expect(
      const PharmacyQuote(amount: 0, summary: 'x').validationError,
      PharmacyQuoteError.invalidAmount,
    );
    expect(
      const PharmacyQuote(amount: 10, summary: '  ').validationError,
      PharmacyQuoteError.missingSummary,
    );
    expect(
      const PharmacyQuote(amount: 10, summary: 'Panadol').validationError,
      isNull,
    );
  });

  test('a pharmacy store is recognised by slug or English name', () {
    const StoreCategory bySlug = StoreCategory(
      id: 1,
      name: 'صيدلية',
      nameAr: 'صيدلية',
      nameEn: '',
      slug: 'pharmacy',
    );
    const StoreCategory byName = StoreCategory(
      id: 2,
      name: 'Pharmacies',
      nameAr: 'صيدليات',
      nameEn: 'Pharmacies',
    );
    const StoreCategory grocery = StoreCategory(
      id: 3,
      name: 'Grocery',
      nameAr: 'بقالة',
      nameEn: 'Grocery',
    );

    expect(bySlug.isPharmacy, isTrue);
    expect(byName.isPharmacy, isTrue);
    expect(grocery.isPharmacy, isFalse);
  });
}
