import '../../../../../core/network/dio_client.dart';
import '../../../../../core/constants/api_constants.dart';
import '../models/recipe.dart';

class RecipeRemoteDatasource {
  final DioClient _dioClient;

  RecipeRemoteDatasource({DioClient? dioClient})
      : _dioClient = dioClient ?? DioClient();

  /// Fetch all recipes from the API using Dio
  Future<List<Recipe>> getRecipes({int limit = 20, int skip = 0}) async {
    final path = '${ApiConstants.recipesEndpoint}?limit=$limit&skip=$skip';
    final response = await _dioClient.get(path);

    if (response.statusCode == 200) {
      final data = response.data;
      final List<dynamic> recipesJson = data['recipes'] ?? [];
      return recipesJson.map((json) => Recipe.fromJson(json)).toList();
    } else {
      throw Exception(
        'Failed to load recipes. Status: ${response.statusCode}',
      );
    }
  }

  /// Fetch a single recipe by ID using Dio
  Future<Recipe> getRecipeById(int id) async {
    final path = '${ApiConstants.recipesEndpoint}/$id';
    final response = await _dioClient.get(path);

    if (response.statusCode == 200) {
      return Recipe.fromJson(response.data);
    } else {
      throw Exception(
        'Failed to load recipe #$id. Status: ${response.statusCode}',
      );
    }
  }

  /// Add a new recipe using Dio
  Future<Recipe> addRecipe(Map<String, dynamic> recipeData) async {
    const path = '${ApiConstants.recipesEndpoint}/add';
    final response = await _dioClient.post(
      path,
      data: recipeData,
    );

    if (response.statusCode == 201 || response.statusCode == 200) {
      return Recipe.fromJson(response.data);
    } else {
      throw Exception(
        'Failed to create recipe. Status: ${response.statusCode}',
      );
    }
  }

  /// Update an existing recipe using Dio
  Future<Recipe> updateRecipe(int id, Map<String, dynamic> recipeData) async {
    if (id > 100) {
      // Mock response for locally created recipes as they don't exist on DummyJSON server
      return Recipe.fromJson({
        'id': id,
        ...recipeData,
      });
    }
    final path = '${ApiConstants.recipesEndpoint}/$id';
    final response = await _dioClient.put(
      path,
      data: recipeData,
    );

    if (response.statusCode == 200) {
      return Recipe.fromJson(response.data);
    } else {
      throw Exception(
        'Failed to update recipe #$id. Status: ${response.statusCode}',
      );
    }
  }

  /// Delete a recipe by ID using Dio
  Future<bool> deleteRecipe(int id) async {
    if (id > 100) {
      // Mock response for locally created recipes as they don't exist on DummyJSON server
      return true;
    }
    final path = '${ApiConstants.recipesEndpoint}/$id';
    final response = await _dioClient.delete(path);

    if (response.statusCode == 200) {
      return true;
    } else {
      throw Exception(
        'Failed to delete recipe #$id. Status: ${response.statusCode}',
      );
    }
  }
}
