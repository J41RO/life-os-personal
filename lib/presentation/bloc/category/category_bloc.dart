import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/seed_data/default_categories.dart';
import '../../../domain/usecases/category/create_category_usecase.dart';
import '../../../domain/usecases/category/deactivate_category_usecase.dart';
import '../../../domain/usecases/category/get_user_categories_usecase.dart';
import '../../../domain/usecases/category/get_category_hierarchy_usecase.dart';
import '../../../domain/usecases/category/reorder_categories_usecase.dart';
import '../../../domain/usecases/category/update_category_usecase.dart';
import '../../../domain/usecases/category/merge_categories_usecase.dart';
import 'category_event.dart';
import 'category_state.dart';

/// BLoC for managing category states and events.
class CategoryBloc extends Bloc<CategoryEvent, CategoryState> {
  /// Use case for creating a category.
  final CreateCategoryUseCase createCategory;

  /// Use case for retrieving user categories.
  final GetUserCategoriesUseCase getUserCategories;

  /// Use case for getting the category hierarchy.
  final GetCategoryHierarchyUseCase getCategoryHierarchy;

  /// Use case for deactivating a category.
  final DeactivateCategoryUseCase deactivateCategory;

  /// Use case for reordering categories.
  final ReorderCategoriesUseCase reorderCategories;

  /// Use case for updating a category.
  final UpdateCategoryUseCase updateCategory;

  /// Use case for merging categories.
  final MergeCategoriesUseCase mergeCategories;

  /// Creates a [CategoryBloc].
  CategoryBloc({
    required this.createCategory,
    required this.getUserCategories,
    required this.getCategoryHierarchy,
    required this.deactivateCategory,
    required this.reorderCategories,
    required this.updateCategory,
    required this.mergeCategories,
  }) : super(const CategoryInitial()) {
    on<GetUserCategoriesEvent>(_onGetUserCategories);
    on<CreateCategoryEvent>(_onCreateCategory);
    on<DeactivateCategoryEvent>(_onDeactivateCategory);
    on<SeedCategoriesEvent>(_onSeedCategories);
    on<ReorderCategoriesEvent>(_onReorderCategories);
    on<UpdateCategoryEvent>(_onUpdateCategory);
    on<MergeCategoriesEvent>(_onMergeCategories);
  }

  Future<void> _onSeedCategories(
    SeedCategoriesEvent event,
    Emitter<CategoryState> emit,
  ) async {
    emit(const CategoryLoading());

    final defaults = DefaultCategories.getDefaultCategories();

    for (final catData in defaults) {
      // 1. Crear categoría padre
      final parentResult = await createCategory(
        userId: event.userId,
        name: catData['name'] as String,
        type: catData['type'] as String,
        icon: catData['icon'] as String,
        color: catData['color'] as String,
        parentId: null,
      );

      // 2. Si se creó exitosamente, crear subcategorías
      await parentResult.fold(
        (failure) async {
          // Ignoramos fallo de padre y seguimos
        },
        (parent) async {
          final subcategories = catData['subcategories'] as List<dynamic>?;
          if (subcategories != null) {
            for (final sub in subcategories) {
              await createCategory(
                userId: event.userId,
                name: sub['name'] as String,
                type: parent.type, // Hereda tipo
                icon: sub['icon'] as String,
                color: parent.color, // Hereda color
                parentId: parent.id,
              );
            }
          }
        },
      );
    }

    // Al finalizar, recargamos
    add(GetUserCategoriesEvent(userId: event.userId));
  }

  Future<void> _onGetUserCategories(
    GetUserCategoriesEvent event,
    Emitter<CategoryState> emit,
  ) async {
    emit(const CategoryLoading());

    // We fetch all categories. The UI handles hierarchy logic.
    final result = await getUserCategories(
      userId: event.userId,
      activeOnly: true,
    );

    result.fold(
      (failure) => emit(CategoryError(failure.message)),
      (categories) {
        if (categories.isEmpty) {
          // AUTO-SEEDING: Si no hay categorías, las sembramos automáticamente
          add(SeedCategoriesEvent(userId: event.userId));
        } else {
          emit(CategoriesLoaded(categories));
        }
      },
    );
  }

  Future<void> _onCreateCategory(
    CreateCategoryEvent event,
    Emitter<CategoryState> emit,
  ) async {
    emit(const CategoryLoading());

    final result = await createCategory(
      userId: event.userId,
      name: event.name,
      type: event.type,
      icon: event.icon,
      color: event.color,
      parentId: event.parentId,
    );

    result.fold(
      (failure) => emit(CategoryError(failure.message)),
      (category) {
        emit(CategoryCreated(category));
        // Auto-refresh categories
        add(GetUserCategoriesEvent(userId: event.userId));
      },
    );
  }

  Future<void> _onDeactivateCategory(
    DeactivateCategoryEvent event,
    Emitter<CategoryState> emit,
  ) async {
    emit(const CategoryLoading());

    final result = await deactivateCategory(categoryId: event.categoryId);

    result.fold(
      (failure) => emit(CategoryError(failure.message)),
      (category) {
        emit(CategoryDeactivated(category));
        // Note: We don't auto-refresh here because we might strictly wait for UI to handle it,
        // but typically we should. However, CreateCategoryEvent does it.
        // Let's rely on UI to trigger refresh or we can add it here if we know userId.
        // We don't have userId in this event.
      },
    );
  }

  Future<void> _onReorderCategories(
    ReorderCategoriesEvent event,
    Emitter<CategoryState> emit,
  ) async {
    // Optimistic update logic could go here, but for now we just process logic.
    // Actually, ReorderableListView updates UI instantly. We just sync backend.
    final result = await reorderCategories(event.categories);

    result.fold(
      (failure) => emit(CategoryError(failure.message)),
      (_) {
        // Success. We might want to re-fetch to ensure consistency,
        // but since we updated display_order, the current list in UI is technically correct regarding order.
        // However, IDs might be needed or simple confirmation.
        // Let's just emit Loaded with the new list if we want to be safe,
        // or just ignore if UI is already updated.
        // The safest is to silence or emit nothing if we don't want to rebuild.
        // But to be consistent with state, we should probably keep current state or re-emit loaded.
        // For now, let's assume UI handles optimistic update and we just check for error.
      },
    );
  }

  Future<void> _onUpdateCategory(
    UpdateCategoryEvent event,
    Emitter<CategoryState> emit,
  ) async {
    emit(const CategoryLoading());

    final result = await updateCategory(event.category);

    result.fold(
      (failure) => emit(CategoryError(failure.message)),
      (category) {
        emit(CategoryCreated(
            category)); // Re-use Created state or create Updated state?
        // Let's use CategoryCreated for now as it probably triggers a snackbar and pop.
        // Wait, CategoryCreated might be confusing. Is there a generic "OperationSuccess"?
        // CategoriesListScreen listens to CategoryCreated to show snackbar and pop.
        // So reusing it is convenient if the UI behavior is the same.
        // Yes, reusing it is fine for MVP.
        add(GetUserCategoriesEvent(userId: event.category.userId));
      },
    );
  }

  Future<void> _onMergeCategories(
    MergeCategoriesEvent event,
    Emitter<CategoryState> emit,
  ) async {
    // Note: We don't emit Loading here if we want to handle it in UI with a dialog loader,
    // but standard pattern is emit Loading.
    // However, after merge, we must reload categories.
    emit(const CategoryLoading());

    final result = await mergeCategories(
      event.sourceId,
      event.destinationId,
    );

    result.fold(
      (failure) => emit(CategoryError(failure.message)),
      (_) {
        // Reload all categories to reflect changes
        add(GetUserCategoriesEvent(userId: event.userId));
      },
    );
  }
}
