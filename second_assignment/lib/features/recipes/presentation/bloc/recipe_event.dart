import 'package:equatable/equatable.dart';
import '../../data/models/recipe.dart';

abstract class RecipeEvent extends Equatable {
  const RecipeEvent();

  @override
  List<Object?> get props => [];
}

class FetchRecipes extends RecipeEvent {
  const FetchRecipes();
}

class AddRecipe extends RecipeEvent {
  final Map<String, dynamic> recipeData;

  const AddRecipe(this.recipeData);

  @override
  List<Object?> get props => [recipeData];
}

class UpdateRecipe extends RecipeEvent {
  final int id;
  final Map<String, dynamic> recipeData;

  const UpdateRecipe(this.id, this.recipeData);

  @override
  List<Object?> get props => [id, recipeData];
}

class DeleteRecipe extends RecipeEvent {
  final int id;

  const DeleteRecipe(this.id);

  @override
  List<Object?> get props => [id];
}

class ToggleSaveRecipe extends RecipeEvent {
  final Recipe recipe;

  const ToggleSaveRecipe(this.recipe);

  @override
  List<Object?> get props => [recipe];
}

class SetCategory extends RecipeEvent {
  final String category;

  const SetCategory(this.category);

  @override
  List<Object?> get props => [category];
}

class SetSearchQuery extends RecipeEvent {
  final String query;

  const SetSearchQuery(this.query);

  @override
  List<Object?> get props => [query];
}
