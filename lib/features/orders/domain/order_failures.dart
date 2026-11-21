import '../../../core/error/failures.dart';

/// An order command the server refused because the order is no longer in a
/// state that allows it: HTTP 422 `order_transition_invalid` (e.g. the
/// customer cancelled) or 404 (the order is gone or belongs to another
/// store). Like a 409 conflict, the local copy is stale and must be reloaded.
class TransitionRejectedFailure extends Failure {
  @override
  final String? message;

  /// HTTP 404 rather than a refused transition.
  final bool notFound;

  const TransitionRejectedFailure({this.message, this.notFound = false});

  @override
  List<Object?> get props => [message, notFound];
}

extension StaleOrderFailure on Failure {
  /// The order changed under the merchant (409, 422 transition, 404): show
  /// the conflict notice and reload instead of the raw error.
  bool get meansStaleOrder =>
      this is ConflictFailure || this is TransitionRejectedFailure;

  /// The server refused the transition itself (422
  /// `order_transition_invalid`), as opposed to not finding the order. On
  /// `accept` it means the order left `pending_merchant`: the customer
  /// cancelled, or it was accepted or rejected elsewhere (another device,
  /// the web panel).
  bool get meansTransitionRefused =>
      this is TransitionRejectedFailure &&
      !(this as TransitionRejectedFailure).notFound;
}
