import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:life_os_finance/domain/usecases/create_asset.dart';
import 'package:life_os_finance/domain/usecases/get_assets_use_case.dart';
import 'package:life_os_finance/domain/usecases/delete_asset_use_case.dart';
import 'package:life_os_finance/domain/entities/financial_entities.dart';
import 'package:life_os_finance/presentation/bloc/asset/asset_state.dart';

/// Cubit para gestionar la lógica de presentación de activos patrimoniales.
class AssetCubit extends Cubit<AssetState> {
  final GetAssetsUseCase getAssets;
  final CreateAsset createAsset;
  final DeleteAssetUseCase deleteAsset;

  AssetCubit({
    required this.getAssets,
    required this.createAsset,
    required this.deleteAsset,
  }) : super(AssetInitial());

  /// Carga la lista de activos desde el repositorio.
  Future<void> loadAssets() async {
    emit(AssetLoading());
    final result = await getAssets();
    result.fold(
      (failure) => emit(const AssetError('Error al cargar activos')),
      (assets) => emit(AssetLoaded(assets)),
    );
  }

  /// Añade un nuevo activo y refresca la lista.
  Future<void> addAsset(Asset asset) async {
    emit(AssetLoading());
    final result = await createAsset(asset);
    result.fold(
      (failure) => emit(const AssetError('Error al registrar activo')),
      (_) {
        emit(AssetOperationSuccess());
        loadAssets();
      },
    );
  }

  /// Elimina un activo y refresca la lista.
  Future<void> removeAsset(String id) async {
    emit(AssetLoading());
    final result = await deleteAsset(id);
    result.fold(
      (failure) => emit(const AssetError('Error al eliminar activo')),
      (_) {
        emit(AssetOperationSuccess());
        loadAssets();
      },
    );
  }
}
