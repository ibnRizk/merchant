import 'package:flutter_test/flutter_test.dart';
import 'package:ssm_merchant/features/menu/data/datasources/catalog_remote_data_source.dart';
import 'package:ssm_merchant/features/menu/data/models/catalog_models.dart';
import 'package:ssm_merchant/features/menu/data/repos/catalog_repository_impl.dart';
import 'package:ssm_merchant/features/menu/domain/entities/product_offer.dart';
import 'package:ssm_merchant/features/menu/domain/params/offer_draft.dart';

import '../menu_fakes.dart';

const Map<String, dynamic> _settings = <String, dynamic>{
  'discount': 20,
  'discount_type': 'amount',
  'price_before_discount': 100,
  'price_after_discount': 80,
  'starts_at': '2026-12-29T10:00:00+00:00',
  'ends_at': null,
  'status': 'scheduled',
};

void main() {
  group('offer_settings', () {
    test('is read with its period and status', () {
      final ProductOffer offer = parseProductOffer(_settings)!;

      expect(offer.discount, 20);
      expect(offer.type, OfferDiscountType.amount);
      expect(offer.startsAt!.toUtc(), DateTime.utc(2026, 12, 29, 10));
      expect(offer.endsAt, isNull);
      expect(offer.status, OfferStatus.scheduled);
    });

    test('null is no offer', () => expect(parseProductOffer(null), isNull));

    test('an unknown status is not guessed', () {
      final ProductOffer offer = parseProductOffer(<String, dynamic>{
        ..._settings,
        'status': 'paused',
      })!;

      expect(offer.status, isNull);
    });
  });

  group('requests', () {
    late FakeDioConsumer client;
    late CatalogRepositoryImpl repository;

    setUp(() {
      client = FakeDioConsumer()
        ..response = <String, dynamic>{
          'item': <String, dynamic>{'id': 4, 'offer_settings': _settings},
        };
      repository = CatalogRepositoryImpl(
        remote: CatalogRemoteDataSourceImpl(client: client),
      );
    });

    test('saveOffer puts the offer and returns the product', () async {
      final result = await repository.saveOffer(
        4,
        const OfferDraft(discount: 20, type: OfferDiscountType.percent),
      );

      expect(client.calls.single.verb, 'PUT');
      expect(client.calls.single.path, '/vendor/catalog/items/4/offer');
      expect(client.calls.single.body, <String, dynamic>{
        'discount': 20.0,
        'discount_type': 'percent',
      });
      expect(result.getOrElse(() => throw 'failed').offer, isNotNull);
    });

    test('times are sent in UTC', () async {
      await repository.saveOffer(
        4,
        OfferDraft(
          discount: 20,
          type: OfferDiscountType.percent,
          startsAt: DateTime.utc(2026, 12, 29, 10).toLocal(),
          endsAt: DateTime.utc(2026, 12, 31, 23, 59).toLocal(),
        ),
      );

      final Map<String, dynamic> body = client.calls.single.body!;
      expect(body['starts_at'], '2026-12-29 10:00:00');
      expect(body['ends_at'], '2026-12-31 23:59:00');
    });

    test('deleteOffer deletes it', () async {
      await repository.deleteOffer(4);

      expect(client.calls.single.verb, 'DELETE');
      expect(client.calls.single.path, '/vendor/catalog/items/4/offer');
    });
  });
}
