import 'dart:typed_data';

import '../../../domain/entities/store_request.dart';

sealed class StoreRequestState {
  const StoreRequestState();
}

final class StoreRequestLoading extends StoreRequestState {
  const StoreRequestLoading();
}

final class StoreRequestLoadFailure extends StoreRequestState {
  final String message;

  const StoreRequestLoadFailure(this.message);
}

/// Each photo loads on its own: a failed one must not hide the request or
/// block pricing.
enum RequestImageStatus { loading, loaded, failed }

final class RequestImageLoad {
  final RequestImageStatus status;
  final Uint8List? bytes;

  const RequestImageLoad(this.status, [this.bytes]);

  static const RequestImageLoad loading = RequestImageLoad(
    RequestImageStatus.loading,
  );
  static const RequestImageLoad failed = RequestImageLoad(
    RequestImageStatus.failed,
  );
}

final class StoreRequestLoaded extends StoreRequestState {
  final StoreRequest request;

  /// By [StoreRequestImage.key]; an image not in here hasn't started.
  final Map<String, RequestImageLoad> images;

  /// A price or a rejection is in flight.
  final bool isSending;

  /// Describes only the emit it came with (see [StoreRequestNotice]).
  final StoreRequestNotice? notice;

  const StoreRequestLoaded({
    required this.request,
    this.images = const <String, RequestImageLoad>{},
    this.isSending = false,
    this.notice,
  });

  RequestImageLoad? imageOf(StoreRequestImage image) => images[image.key];

  /// [notice] is not carried over.
  StoreRequestLoaded copyWith({
    StoreRequest? request,
    Map<String, RequestImageLoad>? images,
    bool? isSending,
    StoreRequestNotice? notice,
  }) => StoreRequestLoaded(
    request: request ?? this.request,
    images: images ?? this.images,
    isSending: isSending ?? this.isSending,
    notice: notice,
  );
}

/// A one-off outcome for the UI to announce. Never const, so a listener
/// can tell a fresh notice apart with `identical`.
sealed class StoreRequestNotice {
  const StoreRequestNotice();
}

final class StoreQuoteSentNotice extends StoreRequestNotice {
  // Not const: each notice must be a distinct instance.
  StoreQuoteSentNotice();
}

final class StoreRequestRejectedNotice extends StoreRequestNotice {
  StoreRequestRejectedNotice();
}

final class StoreQuoteInvalidNotice extends StoreRequestNotice {
  final StoreQuoteError error;

  StoreQuoteInvalidNotice(this.error);
}

/// The request moved on (the customer cancelled, or it closed) since it
/// was loaded: HTTP 422 `store_request_quote_not_actionable`. It is
/// reloaded.
final class StoreRequestNotActionableNotice extends StoreRequestNotice {
  StoreRequestNotActionableNotice();
}

final class StoreRequestFailureNotice extends StoreRequestNotice {
  final String message;

  StoreRequestFailureNotice(this.message);
}
