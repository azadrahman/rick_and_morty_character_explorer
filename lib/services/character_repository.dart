import '../models/models.dart';
import 'api_service.dart';
import 'database_service.dart';

/// Repository that handles data operations
/// Merges API data with local edits and manages caching
class CharacterRepository {
  final ApiService _apiService;
  final DatabaseService _databaseService;

  CharacterRepository({
    ApiService? apiService,
    DatabaseService? databaseService,
  })  : _apiService = apiService ?? ApiService(),
        _databaseService = databaseService ?? DatabaseService();

  /// Fetch characters from API and cache them
  /// Returns merged data with local edits applied
  Future<List<Character>> fetchCharacters({int page = 1}) async {
    // Fetch from API
    final response = await _apiService.getCharacters(page: page);
    
    // Cache the characters
    await _databaseService.cacheCharacters(response.results);
    
    // Get all local edits and merge
    return await _mergeWithLocalEdits(response.results);
  }

  /// Get a character by ID (with local edits applied)
  Future<Character?> getCharacter(int id) async {
    // Try to get from cache first
    Character? character = await _databaseService.getCachedCharacter(id);

    // If not in cache, fetch from API
    if (character == null) {
      try {
        final fetched = await _apiService.getCharacter(id);
        await _databaseService.cacheCharacters([fetched]);
        character = fetched;
      } catch (e) {
        // If API fails, return null (offline mode)
        return null;
      }
    }

    // Apply local edits if any
    return await _applyLocalEdit(character);
  }

  /// Search characters
  Future<List<Character>> searchCharacters({
    String? name,
    String? status,
    String? species,
    int page = 1,
  }) async {
    final response = await _apiService.searchCharacters(
      name: name,
      status: status,
      species: species,
      page: page,
    );
    
    await _databaseService.cacheCharacters(response.results);
    return await _mergeWithLocalEdits(response.results);
  }

  /// Get cached characters (for offline mode)
  Future<List<Character>> getCachedCharacters() async {
    final cached = await _databaseService.getCachedCharacters();
    return await _mergeWithLocalEdits(cached);
  }

  /// Get all favorite character IDs
  Future<List<int>> getFavoriteIds() async {
    return await _databaseService.getFavoriteIds();
  }

  /// Check if a character is a favorite
  Future<bool> isFavorite(int characterId) async {
    return await _databaseService.isFavorite(characterId);
  }

  /// Add a character to favorites
  Future<void> addFavorite(int characterId) async {
    await _databaseService.addFavorite(characterId);
  }

  /// Remove a character from favorites
  Future<void> removeFavorite(int characterId) async {
    await _databaseService.removeFavorite(characterId);
  }

  /// Save a local edit for a character
  Future<void> saveLocalEdit(LocalEdit edit) async {
    await _databaseService.saveLocalEdit(edit);
  }

  /// Get a local edit for a character
  Future<LocalEdit?> getLocalEdit(int characterId) async {
    return await _databaseService.getLocalEdit(characterId);
  }

  /// Remove a local edit (reset to API data)
  Future<void> removeLocalEdit(int characterId) async {
    await _databaseService.removeLocalEdit(characterId);
  }

  /// Get all characters with local edits (for favorites screen)
  Future<List<Character>> getCharactersWithEdits(List<int> characterIds) async {
    final List<Character> characters = [];
    
    for (final id in characterIds) {
      Character? character = await _databaseService.getCachedCharacter(id);
      if (character != null) {
        character = await _applyLocalEdit(character);
        characters.add(character);
      }
    }
    
    return characters;
  }

  /// Merge a list of characters with their local edits
  Future<List<Character>> _mergeWithLocalEdits(List<Character> characters) async {
    final edits = await _databaseService.getAllLocalEdits();
    final editMap = {for (var edit in edits) edit.characterId: edit};
    
    return characters.map((character) {
      final edit = editMap[character.id];
      if (edit != null) {
        return character.copyWithLocalEdit(edit);
      }
      return character;
    }).toList();
  }

  /// Apply a local edit to a single character
  Future<Character> _applyLocalEdit(Character character) async {
    final edit = await _databaseService.getLocalEdit(character.id);
    if (edit != null && edit.hasEdits) {
      return character.copyWithLocalEdit(edit);
    }
    return character;
  }

  /// Dispose resources
  void dispose() {
    _apiService.dispose();
  }
}
