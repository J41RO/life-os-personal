import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../domain/usecases/get_financial_summary.dart';
import '../../../../core/usecases/usecase.dart';
import 'dashboard_event.dart';
import 'dashboard_state.dart';

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final GetFinancialSummary getFinancialSummary;

  DashboardBloc({required this.getFinancialSummary})
    : super(DashboardInitial()) {
    on<LoadDashboardData>(_onLoadDashboardData);
  }

  Future<void> _onLoadDashboardData(
    LoadDashboardData event,
    Emitter<DashboardState> emit,
  ) async {
    emit(DashboardLoading());
    final result = await getFinancialSummary(NoParams());
    result.fold(
      (failure) =>
          emit(const DashboardError('Error al cargar datos financieros')),
      (summary) => emit(DashboardLoaded(summary)),
    );
  }
}
