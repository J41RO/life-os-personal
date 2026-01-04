import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/seed_data/default_categories.dart';
import '../../../domain/usecases/category/create_category_usecase.dart';
import '../../../domain/usecases/category/deactivate_category_usecase.dart';
import '../../../domain/usecases/category/get_user_categories_usecase.dart';
import '../../../domain/usecases/category/get_category_hierarchy_usecase.dart';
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

  /// Creates a [CategoryBloc].
  CategoryBloc({
    required this.createCategory,
    required this.getUserCategories,
    required this.getCategoryHierarchy,
    required this.deactivateCategory,
  }) : super(const CategoryInitial()) {
    on<GetUserCategoriesEvent>(_onGetUserCategories);
    on<CreateCategoryEvent>(_onCreateCategory);
    on<DeactivateCategoryEvent>(_onDeactivateCategory);
    on<SeedCategoriesEvent>(_onSeedCategories);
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
      (categories) => emit(CategoriesLoaded(categories)),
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
}
