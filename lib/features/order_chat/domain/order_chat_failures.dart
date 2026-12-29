import '../../../core/error/failures.dart';

/// Too many messages in a minute (HTTP 429; the limit is 30).
class ChatRateLimitedFailure extends Failure {
  @override
  final String? message;

  const ChatRateLimitedFailure({this.message});
}

/// The photo is over the API's 5 MB; it was not uploaded.
class ChatImageTooLargeFailure extends Failure {
  @override
  final String? message;

  const ChatImageTooLargeFailure({this.message});
}
