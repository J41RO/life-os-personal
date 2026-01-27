import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../domain/usecases/settings/get_exchange_rates_usecase.dart';
import '../../../../domain/usecases/settings/save_exchange_rate_usecase.dart';
import 'exchange_rate_event.dart';
import 'exchange_rate_state.dart';

class ExchangeRateBloc extends Bloc<ExchangeRateEvent, ExchangeRateState> {
  final GetExchangeRatesUseCase getExchangeRates;
  final SaveExchangeRateUseCase saveExchangeRate;

  ExchangeRateBloc({
    required this.getExchangeRates,
    required this.saveExchangeRate,
  }) : super(ExchangeRateInitial()) {
    on<GetExchangeRatesHistoryEvent>(_onGetHistory);
    on<SaveExchangeRateEvent>(_onSaveRate);
  }

  Future<void> _onGetHistory(
    GetExchangeRatesHistoryEvent event,
    Emitter<ExchangeRateState> emit,
  ) async {
    emit(ExchangeRateLoading());
    final result = await getExchangeRates();
    result.fold(
      (failure) => emit(ExchangeRateError(failure.message)),
      (history) => emit(ExchangeRateLoaded(history)),
    );
  }

  Future<void> _onSaveRate(
    SaveExchangeRateEvent event,
    Emitter<ExchangeRateState> emit,
  ) async {
    emit(ExchangeRateLoading());
    final result = await saveExchangeRate(
      fromCurrency: event.fromCurrency,
      toCurrency: event.toCurrency,
      rate: event.rate,
      date: event.date,
    );
    result.fold(
      (failure) => emit(ExchangeRateError(failure.message)),
      (_) {
        emit(ExchangeRateSaved());
        add(GetExchangeRatesHistoryEvent()); // Refresh history
      },
    );
  }
}
