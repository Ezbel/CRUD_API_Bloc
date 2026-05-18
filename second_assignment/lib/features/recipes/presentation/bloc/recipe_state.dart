import 'package:equatable/equatable.dart';
import '../../data/models/recipe.dart';

abstract class RecipeState extends Equatable {
  const RecipeState();

  @override
  List<Object?> get props => [];
}

class RecipeInitial extends RecipeState {
  const RecipeInitial();
}

class RecipeLoading extends RecipeState {
  const RecipeLoading();
}

class RecipeLoaded extends RecipeState {
  final List<Recipe> allRecipes;
  final String selectedCategory;
  final String searchQuery;
  final Set<int> savedRecipeIds;

  const RecipeLoaded({
    required this.allRecipes,
    this.selectedCategory = 'All',
    this.searchQuery = '',
    this.savedRecipeIds = const {},
  });

  List<Recipe> get recipes {
    return allRecipes.where((r) {
      final matchesSearch = r.name.toLowerCase().contains(searchQuery.toLowerCase()) ||
          r.cuisine.toLowerCase().contains(searchQuery.toLowerCase()) ||
          r.tags.any((t) => t.toLowerCase().contains(searchQuery.toLowerCase()));
      
      final matchesCategory = selectedCategory == 'All' ||
          r.mealType.any((m) => m.toLowerCase() == selectedCategory.toLowerCase());
      
      return matchesSearch && matchesCategory;
    }).toList();
  }

  List<Recipe> get popularRecipes {
    return allRecipes.where((r) => r.rating >= 4.8).toList();
  }

  List<String> get categories => const ['All', 'Breakfast', 'Lunch', 'Dinner', 'Snack', 'Dessert'];

  bool isSaved(int id) => savedRecipeIds.contains(id);

  @override
  List<Object?> get props => [allRecipes, selectedCategory, searchQuery, savedRecipeIds];

  RecipeLoaded copyWith({
    List<Recipe>? allRecipes,
    String? selectedCategory,
    String? searchQuery,
    Set<int>? savedRecipeIds,
  }) {
    return RecipeLoaded(
      allRecipes: allRecipes ?? this.allRecipes,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      searchQuery: searchQuery ?? this.searchQuery,
      savedRecipeIds: savedRecipeIds ?? this.savedRecipeIds,
    );
  }
}

class RecipeError extends RecipeState {
  final String message;

  const RecipeError(this.message);

  @override
  List<Object?> get props => [message];
}
