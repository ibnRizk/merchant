import 'package:equatable/equatable.dart';

/// How customers order from a category (`category.ordering_mode`).
enum StoreOrderingMode {
  /// Customers pick catalog items: orders arrive on `current-orders`.
  catalog,

  /// Customers write what they want (text or a photo); the store prices it
  /// before it becomes an order.
  request,

  /// Not sent, or a value this app doesn't know.
  unknown;

  static StoreOrderingMode fromApi(String? value) =>
      switch (value?.trim().toLowerCase()) {
        'catalog' => catalog,
        'request' || 'requests' => request,
        _ => unknown,
      };
}

/// Merchant category (e.g. Restaurant, Pharmacy) managed by the admin.
/// Chosen at registration and shown read-only on the profile.
class StoreCategory extends Equatable {
  final int id;

  /// Name in the language the request was made in.
  final String name;
  final String nameAr;
  final String nameEn;

  /// Machine name (e.g. `pharmacy`) when the API sends one.
  final String slug;

  final StoreOrderingMode orderingMode;

  const StoreCategory({
    required this.id,
    required this.name,
    required this.nameAr,
    required this.nameEn,
    this.slug = '',
    this.orderingMode = StoreOrderingMode.unknown,
  });

  /// Pharmacies also handle prescription requests. Matched on the slug,
  /// else the English name, else the Arabic one (a category sent with only
  /// Arabic text must not hide the prescription requests).
  bool get isPharmacy {
    final String key = (slug.isNotEmpty
            ? slug
            : nameEn.isNotEmpty
            ? nameEn
            : '$nameAr $name')
        .toLowerCase();
    return key.contains('pharmac') || key.contains('صيدل');
  }

  /// Priced customer requests (`/vendor/store-requests`). Pharmacies keep
  /// their own prescription requests, whatever their mode.
  bool get usesStoreRequests =>
      !isPharmacy && orderingMode == StoreOrderingMode.request;

  /// Name for [languageCode] (`ar`/`en`), so a language switch doesn't need
  /// a refetch. Falls back to [name] when that translation is missing.
  String localizedName(String languageCode) {
    final String localized = languageCode == 'ar' ? nameAr : nameEn;
    return localized.isEmpty ? name : localized;
  }

  @override
  List<Object?> get props => [id, name, nameAr, nameEn, slug, orderingMode];
}
