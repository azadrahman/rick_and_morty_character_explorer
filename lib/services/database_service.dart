import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/models.dart';

/// Local database service using SQLite
/// Handles caching of characters, favorites, and local edits
class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  Database? _database;

  /// Get the database instance, creating it if necessary
  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  /// Initialize the database
  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'character_explorer.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  /// Create database tables
  Future<void> _onCreate(Database db, int version) async {
    // Table for caching API character data
    await db.execute('''
      CREATE TABLE characters (
        id INTEGER PRIMARY KEY,
        name TEXT NOT NULL,
        status TEXT,
        species TEXT,
        type TEXT,
        gender TEXT,
        origin_name TEXT,
        origin_url TEXT,
        location_name TEXT,
        location_url TEXT,
        image TEXT,
        episode TEXT,
        url TEXT,
        created TEXT,
        cached_at TEXT
      )
    ''');

    // Table for storing user favorites
    await db.execute('''
      CREATE TABLE favorites (
        character_id INTEGER PRIMARY KEY,
        added_at TEXT NOT NULL
      )
    ''');

    // Table for storing local edits
    await db.execute('''
      CREATE TABLE local_edits (
        character_id INTEGER PRIMARY KEY,
        name TEXT,
        status TEXT,
        species TEXT,
        type TEXT,
        gender TEXT,
        origin_name TEXT,
        location_name TEXT,
        edited_at TEXT NOT NULL
      )
    ''');
  }

  // ==================== CHARACTER CACHE ====================

  /// Cache a list of characters
  Future<void> cacheCharacters(List<Character> characters) async {
    final db = await database;
    final batch = db.batch();

    for (final character in characters) {
      batch.insert(
        'characters',
        {
          'id': character.id,
          'name': character.name,
          'status': character.status,
          'species': character.species,
          'type': character.type,
          'gender': character.gender,
          'origin_name': character.origin.name,
          'origin_url': character.origin.url,
          'location_name': character.location.name,
          'location_url': character.location.url,
          'image': character.image,
          'episode': jsonEncode(character.episode),
          'url': character.url,
          'created': character.created.toIso8601String(),
          'cached_at': DateTime.now().toIso8601String(),
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    await batch.commit(noResult: true);
  }

  /// Get cached characters (all)
  Future<List<Character>> getCachedCharacters() async {
    final db = await database;
    final maps = await db.query('characters');
    return maps.map((map) => _characterFromMap(map)).toList();
  }

  /// Get a single cached character by ID
  Future<Character?> getCachedCharacter(int id) async {
    final db = await database;
    final maps = await db.query('characters', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return _characterFromMap(maps.first);
  }

  /// Clear all cached characters
  Future<void> clearCachedCharacters() async {
    final db = await database;
    await db.delete('characters');
  }

  // ==================== FAVORITES ====================

  /// Add a character to favorites
  Future<void> addFavorite(int characterId) async {
    final db = await database;
    await db.insert(
      'favorites',
      {
        'character_id': characterId,
        'added_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  /// Remove a character from favorites
  Future<void> removeFavorite(int characterId) async {
    final db = await database;
    await db.delete('favorites', where: 'character_id = ?', whereArgs: [characterId]);
  }

  /// Check if a character is a favorite
  Future<bool> isFavorite(int characterId) async {
    final db = await database;
    final maps = await db.query(
      'favorites',
      where: 'character_id = ?',
      whereArgs: [characterId],
    );
    return maps.isNotEmpty;
  }

  /// Get all favorite character IDs
  Future<List<int>> getFavoriteIds() async {
    final db = await database;
    final maps = await db.query('favorites');
    return maps.map((map) => map['character_id'] as int).toList();
  }

  // ==================== LOCAL EDITS ====================

  /// Save or update a local edit for a character
  Future<void> saveLocalEdit(LocalEdit edit) async {
    final db = await database;
    await db.insert(
      'local_edits',
      edit.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Get a local edit for a character
  Future<LocalEdit?> getLocalEdit(int characterId) async {
    final db = await database;
    final maps = await db.query(
      'local_edits',
      where: 'character_id = ?',
      whereArgs: [characterId],
    );
    if (maps.isEmpty) return null;
    return LocalEdit.fromMap(maps.first);
  }

  /// Get all local edits
  Future<List<LocalEdit>> getAllLocalEdits() async {
    final db = await database;
    final maps = await db.query('local_edits');
    return maps.map((map) => LocalEdit.fromMap(map)).toList();
  }

  /// Remove a local edit (reset to API data)
  Future<void> removeLocalEdit(int characterId) async {
    final db = await database;
    await db.delete('local_edits', where: 'character_id = ?', whereArgs: [characterId]);
  }

  /// Clear all local edits
  Future<void> clearAllLocalEdits() async {
    final db = await database;
    await db.delete('local_edits');
  }

  // ==================== HELPERS ====================

  /// Convert a database map to a Character object
  Character _characterFromMap(Map<String, dynamic> map) {
    return Character(
      id: map['id'] as int,
      name: map['name'] as String,
      status: map['status'] as String? ?? 'Unknown',
      species: map['species'] as String? ?? 'Unknown',
      type: map['type'] as String? ?? '',
      gender: map['gender'] as String? ?? 'Unknown',
      origin: LocationInfo(
        name: map['origin_name'] as String? ?? 'Unknown',
        url: map['origin_url'] as String? ?? '',
      ),
      location: LocationInfo(
        name: map['location_name'] as String? ?? 'Unknown',
        url: map['location_url'] as String? ?? '',
      ),
      image: map['image'] as String? ?? '',
      episode: map['episode'] != null
          ? List<String>.from(jsonDecode(map['episode'] as String))
          : [],
      url: map['url'] as String? ?? '',
      created: DateTime.parse(map['created'] as String),
    );
  }
}
