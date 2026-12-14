import 'package:flutter_test/flutter_test.dart';
import 'package:ssm_merchant/core/entities/store_category.dart';
import 'package:ssm_merchant/core/models/store_category_model.dart';

StoreCategory _category(String nameEn, String? orderingMode) =>
    StoreCategoryModel.fromJson(<String, dynamic>{
      'id': 1,
      'name': nameEn,
      'name_ar': '',
      'name_en': nameEn,
      'ordering_mode': orderingMode,
    });

void main() {
  test('reads ordering_mode from stores[0].category', () {
    expect(
      _category('Supermarket', 'request').orderingMode,
      StoreOrderingMode.request,
    );
    expect(
      _category('Restaurant', 'catalog').orderingMode,
      StoreOrderingMode.catalog,
    );
  });

  test('a missing or unknown mode is unknown', () {
    expect(
      _category('Restaurant', null).orderingMode,
      StoreOrderingMode.unknown,
    );
    expect(
      _category('Restaurant', 'menu').orderingMode,
      StoreOrderingMode.unknown,
    );
  });

  test('a request-mode store that is not a pharmacy uses store requests', () {
    expect(_category('Supermarket', 'request').usesStoreRequests, isTrue);
  });

  test('a catalog store does not use store requests', () {
    expect(_category('Restaurant', 'catalog').usesStoreRequests, isFalse);
  });

  test('a store without a mode does not use store requests', () {
    expect(_category('Supermarket', null).usesStoreRequests, isFalse);
  });

  test('a pharmacy keeps its prescription requests, even in request mode', () {
    final StoreCategory pharmacy = _category('Pharmacy', 'request');

    expect(pharmacy.isPharmacy, isTrue);
    expect(pharmacy.usesStoreRequests, isFalse);
  });
}
