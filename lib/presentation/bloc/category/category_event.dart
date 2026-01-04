import 'package:equatable/equatable.dart';

/// Base class for all category events.
abstract class CategoryEvent extends Equatable {
  /// Base constructor for [CategoryEvent].
  const CategoryEvent();

  @override
  List<Object?> get props => [];
}

/// Event triggered to fetch categories for a specific user.
class GetUserCategoriesEvent extends CategoryEvent {
  /// The ID of the user to fetch categories for.
  final int userId;

  /// Creates a [GetUserCategoriesEvent].
  const GetUserCategoriesEvent({required this.userId});

  @override
  List<Object?> get props => [userId];
}

/// Event triggered to create a new category.
class CreateCategoryEvent extends CategoryEvent {
  /// The ID of the user.
  final int userId;

  /// The name of the category.
  final String name;

  /// The type of the category (e.g., 'expense', 'income').
  final String type;

  /// The icon for the category.
  final String icon;

  /// The color hex code for the category.
  final String color;

  /// The optional parent category ID.
  final int? parentId;

  /// Creates a [CreateCategoryEvent].
  const CreateCategoryEvent({
    required this.userId,
    required this.name,
    required this.type,
    required this.icon,
    required this.color,
    this.parentId,
  });

  @override
  List<Object?> get props => [userId, name, type, icon, color, parentId];
}

/// Event triggered to deactivate (soft delete) a category.
class DeactivateCategoryEvent extends CategoryEvent {
  /// The ID of the category to deactivate.
  final int categoryId;

  /// Creates a [DeactivateCategoryEvent].
  const DeactivateCategoryEvent({required this.categoryId});

  @override
  List<Object?> get props => [categoryId];
}

/// Event triggered to seed default categories for a user.
class SeedCategoriesEvent extends CategoryEvent {
  /// The user ID to seed categories for.
  final int userId;

  /// Creates a [SeedCategoriesEvent].
  const SeedCategoriesEvent({required this.userId});

  @override
  List<Object?> get props => [userId];
}
