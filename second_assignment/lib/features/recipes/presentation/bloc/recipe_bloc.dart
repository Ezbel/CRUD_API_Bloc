import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/recipe_repository.dart';
import 'recipe_event.dart';
import 'recipe_state.dart';

class RecipeBloc extends Bloc<RecipeEvent, RecipeState> {
  final RecipeRepository _repository;

  RecipeBloc({required RecipeRepository repository})
      : _repository = repository,
        super(const RecipeInitial()) {
    on<FetchRecipes>(_onFetchRecipes);
    on<AddRecipe>(_onAddRecipe);
    on<UpdateRecipe>(_onUpdateRecipe);
    on<DeleteRecipe>(_onDeleteRecipe);
    on<ToggleSaveRecipe>(_onToggleSaveRecipe);
    on<SetCategory>(_onSetCategory);
    on<SetSearchQuery>(_onSetSearchQuery);
  }

  Future<void> _onFetchRecipes(
    FetchRecipes event,
    Emitter<RecipeState> emit,
  ) async {
    emit(const RecipeLoading());
    try {
      final recipes = await _repository.getRecipes();
      emit(RecipeLoaded(allRecipes: recipes));
    } catch (e) {
      emit(RecipeError(e.toString()));
    }
  }

  Future<void> _onAddRecipe(
    AddRecipe event,
    Emitter<RecipeState> emit,
  ) async {
    if (state is RecipeLoaded) {
      final loadedState = state as RecipeLoaded;
      try {
        final newRecipe = await _repository.addRecipe(event.recipeData);
        // Make the ID unique locally to prevent duplicate IDs in DummyJSON mock response
        // Preserve the submitted image/path since remote may not echo back local file paths
        final uniqueRecipe = newRecipe.copyWith(
          id: DateTime.now().millisecondsSinceEpoch,
          image: event.recipeData['image'] ?? newRecipe.image,
        );
        final updatedRecipes = [uniqueRecipe, ...loadedState.allRecipes];
        emit(loadedState.copyWith(allRecipes: updatedRecipes));
      } catch (e) {
        emit(RecipeError('Failed to create recipe: $e'));
      }
    }
  }

  Future<void> _onUpdateRecipe(
    UpdateRecipe event,
    Emitter<RecipeState> emit,
  ) async {
    if (state is RecipeLoaded) {
      final loadedState = state as RecipeLoaded;
      try {
        await _repository.updateRecipe(event.id, event.recipeData);
        
        final updatedRecipes = loadedState.allRecipes.map((r) {
          if (r.id == event.id) {
            // Apply mock updates locally since backend won't persist
            return r.copyWith(
              name: event.recipeData['name'] ?? r.name,
              ingredients: List<String>.from(event.recipeData['ingredients'] ?? r.ingredients),
              instructions: List<String>.from(event.recipeData['instructions'] ?? r.instructions),
              prepTimeMinutes: event.recipeData['prepTimeMinutes'] ?? r.prepTimeMinutes,
              cookTimeMinutes: event.recipeData['cookTimeMinutes'] ?? r.cookTimeMinutes,
              servings: event.recipeData['servings'] ?? r.servings,
              difficulty: event.recipeData['difficulty'] ?? r.difficulty,
              cuisine: event.recipeData['cuisine'] ?? r.cuisine,
              caloriesPerServing: (event.recipeData['caloriesPerServing'] ?? r.caloriesPerServing).toDouble(),
              image: event.recipeData['image'] ?? r.image,
              mealType: List<String>.from(event.recipeData['mealType'] ?? r.mealType),
            );
          }
          return r;
        }).toList();

        emit(loadedState.copyWith(allRecipes: updatedRecipes));
      } catch (e) {
        emit(RecipeError('Failed to update recipe: $e'));
      }
    }
  }

  Future<void> _onDeleteRecipe(
    DeleteRecipe event,
    Emitter<RecipeState> emit,
  ) async {
    if (state is RecipeLoaded) {
      final loadedState = state as RecipeLoaded;
      try {
        await _repository.deleteRecipe(event.id);
        
        final updatedRecipes = loadedState.allRecipes
            .where((r) => r.id != event.id)
            .toList();
        
        final updatedSavedIds = Set<int>.from(loadedState.savedRecipeIds)
          ..remove(event.id);

        emit(loadedState.copyWith(
          allRecipes: updatedRecipes,
          savedRecipeIds: updatedSavedIds,
        ));
      } catch (e) {
        emit(RecipeError('Failed to delete recipe: $e'));
      }
    }
  }

  void _onToggleSaveRecipe(
    ToggleSaveRecipe event,
    Emitter<RecipeState> emit,
  ) {
    if (state is RecipeLoaded) {
      final loadedState = state as RecipeLoaded;
      final updatedSavedIds = Set<int>.from(loadedState.savedRecipeIds);
      
      if (updatedSavedIds.contains(event.recipe.id)) {
        updatedSavedIds.remove(event.recipe.id);
      } else {
        updatedSavedIds.add(event.recipe.id);
      }

      emit(loadedState.copyWith(savedRecipeIds: updatedSavedIds));
    }
  }

  void _onSetCategory(
    SetCategory event,
    Emitter<RecipeState> emit,
  ) {
    if (state is RecipeLoaded) {
      final loadedState = state as RecipeLoaded;
      emit(loadedState.copyWith(selectedCategory: event.category));
    }
  }

  void _onSetSearchQuery(
    SetSearchQuery event,
    Emitter<RecipeState> emit,
  ) {
    if (state is RecipeLoaded) {
      final loadedState = state as RecipeLoaded;
      emit(loadedState.copyWith(searchQuery: event.query));
    }
  }
}
