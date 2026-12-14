import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/error/failures.dart';
import '../../../../../core/utils/log_utils.dart';
import '../../../domain/notification_failures.dart';
import '../../../domain/repos/push_token_repository.dart';
import '../../../domain/repos/realtime_repository.dart';
import 'live_updates_state.dart';

export 'live_updates_state.dart';

/// Owns the signed-in session's live channels: the FCM token on the server
/// and the realtime socket. Provided at the home route, so it starts when
/// the merchant reaches home and closes (disconnecting the socket) when
/// the session ends there: logout, a 401 or a suspension.
///
/// Logout removes the FCM token itself (`LogoutCubit`), because that has to
/// happen while the session token is still valid.
class LiveUpdatesCubit extends Cubit<LiveUpdatesState> {
  final PushTokenRepository _pushTokens;
  final RealtimeRepository _realtime;
  final List<Duration> _retryDelays;
  StreamSubscription<String>? _tokenRefreshes;

  static const List<Duration> defaultRetryDelays = <Duration>[
    Duration(seconds: 15),
    Duration(seconds: 60),
    Duration(minutes: 5),
  ];

  LiveUpdatesCubit({
    required PushTokenRepository pushTokens,
    required RealtimeRepository realtime,
    List<Duration> retryDelays = defaultRetryDelays,
  }) : _pushTokens = pushTokens,
       _realtime = realtime,
       _retryDelays = retryDelays,
       super(const LiveUpdatesState());

  Future<void> start() async {
    if (state.started) return;
    emit(state.copyWith(started: true));

    _tokenRefreshes = _pushTokens.tokenRefreshes.listen(
      (String token) async =>
          _report('FCM token refresh', await _pushTokens.registerToken(token)),
    );

    final (Either<Failure, Unit> push, Either<Failure, Unit> realtime) = await (
      _pushTokens.registerDevice(),
      _realtime.connect(),
    ).wait;
    if (isClosed) return;

    _report('FCM token registration', push);
    _report('Realtime connection', realtime);
    emit(
      state.copyWith(
        pushRegistered: push.isRight(),
        realtimeConnected: realtime.isRight(),
      ),
    );
    if (_shouldRetry(push)) unawaited(_retryRegistration());
  }

  /// A failed registration (offline at launch, a server hiccup) would leave
  /// this device without pushes for the whole session, so it is retried.
  /// "Not configured" is final and not retried.
  bool _shouldRetry(Either<Failure, Unit> result) => result.fold(
    (Failure failure) => failure is! PushUnavailableFailure,
    (_) => false,
  );

  Future<void> _retryRegistration() async {
    for (final Duration delay in _retryDelays) {
      await Future<void>.delayed(delay);
      if (isClosed) return;
      final Either<Failure, Unit> result = await _pushTokens.registerDevice();
      if (isClosed) return;
      _report('FCM token registration retry', result);
      if (result.isRight()) {
        emit(state.copyWith(pushRegistered: true));
        return;
      }
      if (!_shouldRetry(result)) return;
    }
  }

  /// Neither channel is essential (screens still poll), so failures are
  /// logged, not shown. "Not configured" is expected until the config lands.
  void _report(String what, Either<Failure, Unit> result) =>
      result.fold((Failure failure) {
        if (failure is PushUnavailableFailure ||
            failure is RealtimeUnavailableFailure) {
          Log.i('$what skipped: not configured on this build/device');
        } else {
          Log.w('$what failed: ${failure.message}');
        }
      }, (_) {});

  @override
  Future<void> close() async {
    await _tokenRefreshes?.cancel();
    await _realtime.disconnect();
    return super.close();
  }
}
