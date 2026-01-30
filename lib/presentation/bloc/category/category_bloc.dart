import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../domain/entities/financial_entities.dart';
import '../../../domain/repositories/i_category_repository.dart';

part 'category_event.dart';
part 'category_state.dart';

class CategoryBloc extends Bloc<CategoryEvent, CategoryState> {
  final ICategoryRepository repository;

  CategoryBloc({required this.repository}) : super(CategoryInitial()) {
    on<LoadCategories>(_onLoadCategories);
    on<SaveCategory>(_onSaveCategory);
    on<DeleteCategory>(_onDeleteCategory);
  }

  Future<void> _onLoadCategories(
    LoadCategories event,
    Emitter<CategoryState> emit,
  ) async {
    if (state is! CategoryLoaded) {
      emit(CategoryLoading());
    }

    final result = await repository.getCategories(event.type);
    result.fold(
      (failure) => emit(const CategoryError('Error al cargar categorías')),
      (newCategories) {
        // Obtenemos las categorías actuales del estado más reciente justo antes de emitir
        List<Category> latestCategories = [];
        if (state is CategoryLoaded) {
          latestCategories = (state as CategoryLoaded).categories;
        }

        final otherCategories = latestCategories
            .where((c) => c.type != event.type)
            .toList();
        final allCategories = [...otherCategories, ...newCategories];
        emit(CategoryLoaded(allCategories));
      },
    );
  }

  Future<void> _onSaveCategory(
    SaveCategory event,
    Emitter<CategoryState> emit,
  ) async {
    emit(CategoryLoading());
    final result = await repository.saveCategory(event.category);
    result.fold(
      (failure) => emit(const CategoryError('Error al guardar categoría')),
      (_) {
        emit(CategoryOperationSuccess());
        add(LoadCategories(event.category.type));
      },
    );
  }

  Future<void> _onDeleteCategory(
    DeleteCategory event,
    Emitter<CategoryState> emit,
  ) async {
    emit(CategoryLoading());
    final result = await repository.deleteCategory(event.id);
    result.fold(
      (failure) => emit(const CategoryError('Error al eliminar categoría')),
      (_) {
        emit(CategoryOperationSuccess());
        add(LoadCategories(event.type));
      },
    );
  }
}
