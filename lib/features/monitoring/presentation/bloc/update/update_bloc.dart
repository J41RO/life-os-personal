import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/usecases/check_update_usecase.dart';
import 'update_event.dart';
import 'update_state.dart';

class UpdateBloc extends Bloc<UpdateEvent, UpdateState> {
  final CheckUpdateUseCase checkUpdate;

  UpdateBloc({required this.checkUpdate}) : super(UpdateInitial()) {
    on<CheckForUpdateEvent>(_onCheckForUpdate);
  }

  Future<void> _onCheckForUpdate(
      CheckForUpdateEvent event, Emitter<UpdateState> emit) async {
    emit(UpdateChecking());
    final result = await checkUpdate(currentVersion: event.currentVersion);
    result.fold(
      (failure) => emit(UpdateError(failure.message)),
      (info) {
        if (info.updateAvailable) {
          emit(UpdateAvailable(info));
        } else {
          emit(NoUpdateAvailable());
        }
      },
    );
  }
}
