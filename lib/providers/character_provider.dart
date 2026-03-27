import 'package:flutter/foundation.dart';
import '../models/models.dart';
import '../services/services.dart';

/// Load state enumeration
enum LoadState {
  initial,
  loading,
  refreshing,
  loaded,
  error,
  offline,
}

/// Provider for managing character state
class CharacterProvider extends ChangeNotifier {
  final CharacterRepository _repository;

  CharacterProvider({CharacterRepository? repository})
      : _repository = repository ?? CharacterRepository();

  // State variables
  List<Character> _characters = [];
  LoadState _state = LoadState.initial;
  String? _errorMessage;
  int _currentPage = 1;
  final int _totalPages = 0;
  bool _hasMore = true;
  bool _isOffline = false;
  
  // Search and filter state
  String? _searchQuery;
  String? _filterStatus;
  String? _filterSpecies;
  bool _isSearching = false;

  // Getters
  List<Character> get characters => _characters;
  LoadState get state => _state;
  String? get errorMessage => _errorMessage;
  int get currentPage => _currentPage;
  int get totalPages => _totalPages;
  bool get hasMore => _hasMore;
  bool get isOffline => _isOffline;
  bool get isLoading => _state == LoadState.loading || _state == LoadState.refreshing;
  bool get isSearching => _isSearching;
  String? get searchQuery => _searchQuery;
  String? get filterStatus => _filterStatus;
  String? get filterSpecies => _filterSpecies;
  bool get hasActiveFilters => _searchQuery != null || _filterStatus != null || _filterSpecies != null;

  /// Initialize and load first page
  Future<void> initialize() async {
    await loadCharacters();
  }

  /// Load characters (first page or refresh)
  Future<void> loadCharacters() async {
    if (_state == LoadState.loading) return;

    _state = _characters.isEmpty ? LoadState.loading : LoadState.refreshing;
    _errorMessage = null;
    _currentPage = 1;
    notifyListeners();

    try {
      final result = await _repository.fetchCharacters(page: 1);
      _characters = result;
      _hasMore = true;
      _currentPage = 1;
      _state = LoadState.loaded;
      _isOffline = false;
    } catch (e) {
      // Try to load from cache
      try {
        _characters = await _repository.getCachedCharacters();
        _state = LoadState.offline;
        _isOffline = true;
        _errorMessage = 'You are offline. Showing cached data.';
      } catch (cacheError) {
        _state = LoadState.error;
        _errorMessage = 'Failed to load characters: $e';
      }
    }

    notifyListeners();
  }

  /// Load more characters (pagination)
  Future<void> loadMore() async {
    if (_state == LoadState.loading || !_hasMore || _isOffline) return;

    _state = LoadState.loading;
    notifyListeners();

    try {
      final nextPage = _currentPage + 1;
      final result = await _repository.fetchCharacters(page: nextPage);
      
      if (result.isEmpty) {
        _hasMore = false;
      } else {
        _characters = [..._characters, ...result];
        _currentPage = nextPage;
      }
      
      _state = LoadState.loaded;
    } catch (e) {
      _state = LoadState.loaded; // Stay on current state
      _errorMessage = 'Failed to load more: $e';
    }

    notifyListeners();
  }

  /// Search characters
  Future<void> searchCharacters({
    String? name,
    String? status,
    String? species,
  }) async {
    _state = LoadState.loading;
    _errorMessage = null;
    _searchQuery = name;
    _filterStatus = status;
    _filterSpecies = species;
    _isSearching = name != null || status != null || species != null;
    notifyListeners();

    try {
      final result = await _repository.searchCharacters(
        name: name,
        status: status,
        species: species,
        page: 1,
      );

      _characters = result;
      _currentPage = 1;
      _hasMore = result.isNotEmpty;
      _state = LoadState.loaded;
    } catch (e) {
      _state = LoadState.error;
      _errorMessage = 'Search failed: $e';
    }

    notifyListeners();
  }

  /// Reset search and reload all characters
  Future<void> resetSearch() async {
    _searchQuery = null;
    _filterStatus = null;
    _filterSpecies = null;
    _isSearching = false;
    await loadCharacters();
  }

  /// Apply filters to current search
  Future<void> applyFilters({
    String? name,
    String? status,
    String? species,
  }) async {
    await searchCharacters(
      name: name,
      status: status,
      species: species,
    );
  }

  /// Toggle favorite status for a character
  Future<void> toggleFavorite(int characterId) async {
    final isFav = await _repository.isFavorite(characterId);
    
    if (isFav) {
      await _repository.removeFavorite(characterId);
    } else {
      await _repository.addFavorite(characterId);
    }
    
    notifyListeners();
  }

  /// Check if a character is a favorite
  Future<bool> isFavorite(int characterId) async {
    return await _repository.isFavorite(characterId);
  }

  /// Get favorite IDs
  Future<List<int>> getFavoriteIds() async {
    return await _repository.getFavoriteIds();
  }

  /// Save a local edit for a character
  Future<void> saveEdit(LocalEdit edit) async {
    await _repository.saveLocalEdit(edit);
    
    // Update the character in the list
    final index = _characters.indexWhere((c) => c.id == edit.characterId);
    if (index != -1) {
      final updatedCharacter = _characters[index].copyWithLocalEdit(edit);
      _characters[index] = updatedCharacter;
      notifyListeners();
    }
  }

  /// Remove a local edit (reset to API data)
  Future<void> resetEdit(int characterId) async {
    await _repository.removeLocalEdit(characterId);
    
    // Reload the character from cache/API
    final character = await _repository.getCharacter(characterId);
    if (character != null) {
      final index = _characters.indexWhere((c) => c.id == characterId);
      if (index != -1) {
        _characters[index] = character;
        notifyListeners();
      }
    }
  }

  /// Get a character by ID with edits applied
  Future<Character?> getCharacter(int id) async {
    return await _repository.getCharacter(id);
  }

  /// Get local edit for a character
  Future<LocalEdit?> getLocalEdit(int characterId) async {
    return await _repository.getLocalEdit(characterId);
  }

  @override
  void dispose() {
    _repository.dispose();
    super.dispose();
  }
}
