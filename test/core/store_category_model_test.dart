import 'package:ssm_merchant/core/entities/store_category.dart';
import 'package:ssm_merchant/core/models/store_category_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  _isPharmacyTests();
  group('StoreCategoryModel', () {
    test('parses id and all three names', () {
      final StoreCategoryModel model = StoreCategoryModel.fromJson(
        <String, dynamic>{
          'id': 1,
          'name': 'مطعم',
          'name_ar': 'مطعم',
          'name_en': 'Restaurant',
        },
      );

      expect(model.id, 1);
      expect(model.name, 'مطعم');
      expect(model.nameAr, 'مطعم');
      expect(model.nameEn, 'Restaurant');
    });

    test('tryParse returns null for a store without a category', () {
      expect(StoreCategoryModel.tryParse(null), isNull);
    });
  });

  group('StoreCategory.localizedName', () {
    const StoreCategory category = StoreCategory(
      id: 1,
      name: 'Restaurant',
      nameAr: 'مطعم',
      nameEn: '',
    );

    test('picks the name for the language', () {
      expect(category.localizedName('ar'), 'مطعم');
    });

    test('falls back to name when that translation is missing', () {
      expect(category.localizedName('en'), 'Restaurant');
    });
  });
}

void _isPharmacyTests() {
  group('StoreCategory.isPharmacy', () {
    test('matches the slug', () {
      const StoreCategory c = StoreCategory(
        id: 1,
        name: 'x',
        nameAr: '',
        nameEn: '',
        slug: 'pharmacy',
      );
      expect(c.isPharmacy, isTrue);
    });

    test('matches an Arabic-only category', () {
      const StoreCategory c = StoreCategory(
        id: 1,
        name: 'صيدلية',
        nameAr: 'صيدلية',
        nameEn: '',
      );
      expect(c.isPharmacy, isTrue);
    });

    test('does not match other store types', () {
      for (final String name in <String>['Restaurant', 'Supermarket', 'Sweets']) {
        expect(
          StoreCategory(id: 1, name: name, nameAr: '', nameEn: name).isPharmacy,
          isFalse,
        );
      }
      const StoreCategory arabic = StoreCategory(
        id: 1,
        name: 'مطعم',
        nameAr: 'مطعم',
        nameEn: '',
      );
      expect(arabic.isPharmacy, isFalse);
    });
  });
}
