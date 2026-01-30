part of 'category_bloc.dart';

abstract class CategoryEvent extends Equatable {
  const CategoryEvent();

  @override
  List<Object?> get props => [];
}

class LoadCategories extends CategoryEvent {
  final CategoryType type;
  const LoadCategories(this.type);

  @override
  List<Object?> get props => [type];
}

class SaveCategory extends CategoryEvent {
  final Category category;
  const SaveCategory(this.category);

  @override
  List<Object?> get props => [category];
}

class DeleteCategory extends CategoryEvent {
  final String id;
  final CategoryType type;
  const DeleteCategory(this.id, this.type);

  @override
  List<Object?> get props => [id, type];
}
