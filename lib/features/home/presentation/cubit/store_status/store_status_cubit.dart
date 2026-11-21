import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/entities/store_availability.dart';
import '../../../../../core/error/failure_message.dart';
import '../../../domain/repos/store_status_repository.dart';
import 'store_status_state.dart';

export 'store_status_state.dart';

/// Reads and sets the availability button (`/vendor/availability`). A
/// change shows right away and reverts if the server refuses.
class StoreStatusCubit extends Cubit<StoreStatusState> {
  final StoreStatusRepository _repository;

  /// Bumped by every load and change, so an older answer (a poll that
  /// started before a change) can't overwrite a newer one.
  int _generation = 0;

  StoreStatusCubit({required StoreStatusRepository repository})
    : _repository = repository,
      super(const StoreStatusState());

  /// Also the refresh: in `schedule` mode, whether orders are accepted
  /// changes with the clock. A failed refresh keeps what is on screen.
  Future<void> load() async {
    if (state.isUpdating) return;
    final int generation = ++_generation;
    final result = await _repository.getAvailability();
    if (isClosed || generation != _generation) return;

    result.fold(
      (_) {
        if (state.availability == null) {
          emit(const StoreStatusState(loadFailed: true));
        }
      },
      (StoreAvailability availability) =>
          emit(StoreStatusState(availability: availability)),
    );
  }

  Future<void> setMode(AvailabilityMode mode) async {
    final StoreAvailability? previous = state.availability;
    if (previous == null ||
        state.isUpdating ||
        mode == AvailabilityMode.unknown ||
        mode == previous.mode) {
      return;
    }

    final int generation = ++_generation;
    emit(
      StoreStatusState(
        availability: previous.expecting(mode),
        pendingMode: mode,
      ),
    );
    final result = await _repository.setMode(mode);
    if (isClosed || generation != _generation) return;

    emit(
      result.fold(
        (failure) => StoreStatusState(
          availability: previous,
          failure: StoreStatusFailure(failure.displayMessage),
        ),
        (StoreAvailability applied) => StoreStatusState(availability: applied),
      ),
    );
  }
}
