import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/usecases/create_account_use_case.dart';
import 'create_account_event.dart';
import 'create_account_state.dart';

class CreateAccountBloc extends Bloc<CreateAccountEvent, CreateAccountState> {
  final CreateAccountUseCase createAccountUseCase;

  CreateAccountBloc({required this.createAccountUseCase})
    : super(CreateAccountInitial()) {
    on<CreateAccountSubmitted>(_onSubmitted);
  }

  Future<void> _onSubmitted(
    CreateAccountSubmitted event,
    Emitter<CreateAccountState> emit,
  ) async {
    emit(CreateAccountLoading());
    final result = await createAccountUseCase(event.account);
    result.fold(
      (failure) => emit(
        const CreateAccountError(
          'Error al crear la cuenta. Inténtalo de nuevo.',
        ),
      ),
      (_) => emit(CreateAccountSuccess()),
    );
  }
}
