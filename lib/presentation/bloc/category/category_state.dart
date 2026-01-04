import 'package:equatable/equatable.dart';
import '../../../domain/entities/category_entity.dart';

/// Base class for all category states.
abstract class CategoryState extends Equatable {
  /// Base constructor for [CategoryState].
  const CategoryState();

  @override
  List<Object?> get props => [];
}

/// Initial state of the category BLoC.
class CategoryInitial extends CategoryState {
  /// Creates a [CategoryInitial] state.
  const CategoryInitial();
}

/// State indicating that an operation is in progress.
class CategoryLoading extends CategoryState {
  /// Creates a [CategoryLoading] state.
  const CategoryLoading();
}

/// State indicating that categories have been successfully loaded.
class CategoriesLoaded extends CategoryState {
  /// The list of loaded categories.
  final List<CategoryEntity> categories;

  /// Creates a [CategoriesLoaded] state.
  const CategoriesLoaded(this.categories);

  @override
  List<Object?> get props => [categories];
}

/// State indicating that a category has been successfully created.
class CategoryCreated extends CategoryState {
  /// The created category.
  final CategoryEntity category;

  /// Creates a [CategoryCreated] state.
  const CategoryCreated(this.category);

  @override
  List<Object?> get props => [category];
}

/// State indicating that a category has been successfully deactivated.
class CategoryDeactivated extends CategoryState {
  /// The deactivated category.
  final CategoryEntity category;

  /// Creates a [CategoryDeactivated] state.
  const CategoryDeactivated(this.category);

  @override
  List<Object?> get props => [category];
}

/// State indicating that an error occurred.
class CategoryError extends CategoryState {
  /// The error message.
  final String message;

  /// Creates a [CategoryError] state.
  const CategoryError(this.message);

  @override
  List<Object?> get props => [message];
}
