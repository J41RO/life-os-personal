import 'package:equatable/equatable.dart';
import '../../../domain/entities/category_entity.dart';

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

/// Evento para reordenar categorías
class ReorderCategoriesEvent extends CategoryEvent {
  /// Lista de categorías en el nuevo orden
  final List<CategoryEntity> categories;

  /// Creates a [ReorderCategoriesEvent]
  const ReorderCategoriesEvent({required this.categories});

  @override
  List<Object?> get props => [categories];
}

/// Evento para actualizar una categoría existente
class UpdateCategoryEvent extends CategoryEvent {
  /// La categoría con los datos actualizados
  final CategoryEntity category;

  /// Creates a [UpdateCategoryEvent]
  const UpdateCategoryEvent({required this.category});

  @override
  List<Object?> get props => [category];
}

/// Evento para fusionar dos categorías
class MergeCategoriesEvent extends CategoryEvent {
  /// ID de la categoría origen (será eliminada)
  final int sourceId;

  /// ID de la categoría destino (recibirá los datos)
  final int destinationId;

  /// ID del usuario (para recargar categorías)
  final int userId;

  /// Creates a [MergeCategoriesEvent]
  const MergeCategoriesEvent({
    required this.sourceId,
    required this.destinationId,
    required this.userId,
  });

  @override
  List<Object?> get props => [sourceId, destinationId, userId];
}
