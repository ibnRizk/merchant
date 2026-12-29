import 'package:equatable/equatable.dart';

import 'catalog_metadata.dart';
import 'product_offer.dart';
import 'product_options.dart';

/// A product in the merchant's catalog.
class Product extends Equatable {
  final int id;
  final String name;
  final String description;
  final double price;
  final String? imageUrl;

  /// Whether customers can order it (`status` on the API).
  final bool isActive;
  final CatalogOption? category;

  /// Variations and add-ons; empty when the product has none.
  final ProductOptions options;

  /// Active, scheduled or ended; `null` when it has none.
  final ProductOffer? offer;

  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.isActive,
    this.imageUrl,
    this.category,
    this.options = ProductOptions.none,
    this.offer,
  });

  Product copyWith({bool? isActive}) => Product(
    id: id,
    name: name,
    description: description,
    price: price,
    isActive: isActive ?? this.isActive,
    imageUrl: imageUrl,
    category: category,
    options: options,
    offer: offer,
  );

  @override
  List<Object?> get props => [
    id,
    name,
    description,
    price,
    imageUrl,
    isActive,
    category,
    options,
    offer,
  ];
}

/// One page of `GET /vendor/catalog/items`.
class ProductPage extends Equatable {
  final List<Product> products;
  final int currentPage;
  final int lastPage;

  const ProductPage({
    required this.products,
    required this.currentPage,
    required this.lastPage,
  });

  bool get hasMore => currentPage < lastPage;

  @override
  List<Object?> get props => [products, currentPage, lastPage];
}
