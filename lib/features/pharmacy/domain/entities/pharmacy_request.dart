import 'package:equatable/equatable.dart';

/// Where a customer's prescription request stands.
enum PharmacyRequestStatus {
  /// New: waiting for the pharmacy's price.
  submitted,

  /// Priced; waiting for the customer to accept or reject.
  quoted,

  /// The customer accepted: it became a COD order.
  converted,
  rejected,
  cancelled,
  unknown;

  static PharmacyRequestStatus fromApi(String? value) =>
      switch (value?.trim().toLowerCase()) {
        'submitted' || 'pending' => submitted,
        'quoted' || 'priced' => quoted,
        'converted' || 'accepted' || 'ordered' => converted,
        'rejected' || 'declined' => rejected,
        'cancelled' || 'canceled' || 'expired' => cancelled,
        _ => unknown,
      };

  /// Still waiting for the pharmacy's first price: what the pharmacist has
  /// to act on.
  bool get awaitsPrice => this == submitted;

  /// Only these can be (re-)quoted; anything else gets HTTP 422
  /// `pharmacy_request_not_actionable`.
  bool get canQuote => this == submitted || this == quoted;

  /// The pharmacy can decline while the customer hasn't accepted yet; the
  /// server answers 422 `pharmacy_request_not_actionable` otherwise.
  bool get canReject => canQuote;
}

/// The price a pharmacy sends for a request.
class PharmacyQuote extends Equatable {
  /// Total for the medicines, in the store currency.
  final double amount;

  /// What is included, e.g. "Panadol Extra 24 tablets x 1".
  final String summary;

  /// Optional note to the customer (substitutions, availability...).
  final String note;

  const PharmacyQuote({
    required this.amount,
    required this.summary,
    this.note = '',
  });

  /// Why this quote can't be sent, or `null` when it can.
  PharmacyQuoteError? get validationError {
    if (amount <= 0) return PharmacyQuoteError.invalidAmount;
    if (summary.trim().isEmpty) return PharmacyQuoteError.missingSummary;
    return null;
  }

  @override
  List<Object?> get props => [amount, summary, note];
}

enum PharmacyQuoteError { invalidAmount, missingSummary }

/// A customer's medicine request sent to this pharmacy.
class PharmacyRequest extends Equatable {
  final int id;
  final PharmacyRequestStatus status;
  final String customerName;

  /// What the customer wrote (medicines, dosage...).
  final String customerNote;

  /// A prescription image is attached; fetch it with
  /// `PharmacyRepository.getPrescription`.
  final bool hasPrescription;
  final DateTime? createdAt;

  /// The last price sent, if any.
  final PharmacyQuote? quote;

  /// What the customer pays for delivery, set by the server from the
  /// distance; `null` when it sent none.
  final double? deliveryFee;

  /// Medicines + delivery as the server computed it (sent while quoted and
  /// after conversion); `null` before a quote.
  final double? totalAmount;

  /// The COD order the request became once the customer accepted.
  final int? orderId;

  const PharmacyRequest({
    required this.id,
    required this.status,
    this.customerName = '',
    this.customerNote = '',
    this.hasPrescription = false,
    this.createdAt,
    this.quote,
    this.deliveryFee,
    this.totalAmount,
    this.orderId,
  });

  /// What the customer is asked to pay: the server's total, else the quote
  /// plus the delivery fee. `null` until both parts are known.
  double? get customerTotal {
    final double? total = totalAmount;
    if (total != null) return total;
    final PharmacyQuote? price = quote;
    final double? fee = deliveryFee;
    return price == null || fee == null ? null : price.amount + fee;
  }

  /// This request after [quote] was accepted by the server. The old total
  /// belonged to the old price, so it is dropped and [customerTotal]
  /// recomputes it.
  PharmacyRequest quoted(PharmacyQuote quote) => _copy(
    status: PharmacyRequestStatus.quoted,
    quote: quote,
    totalAmount: null,
  );

  /// This request after the server accepted the pharmacy's rejection.
  PharmacyRequest rejected() => _copy(
    status: PharmacyRequestStatus.rejected,
    quote: quote,
    totalAmount: totalAmount,
  );

  PharmacyRequest _copy({
    required PharmacyRequestStatus status,
    required PharmacyQuote? quote,
    required double? totalAmount,
  }) => PharmacyRequest(
    id: id,
    status: status,
    customerName: customerName,
    customerNote: customerNote,
    hasPrescription: hasPrescription,
    createdAt: createdAt,
    quote: quote,
    deliveryFee: deliveryFee,
    totalAmount: totalAmount,
    orderId: orderId,
  );

  @override
  List<Object?> get props => [
    id,
    status,
    customerName,
    customerNote,
    hasPrescription,
    createdAt,
    quote,
    deliveryFee,
    totalAmount,
    orderId,
  ];
}
