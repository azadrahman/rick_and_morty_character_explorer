import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/models.dart';

/// Service for interacting with the Rick and Morty API
class ApiService {
  static const String _baseUrl = 'https://rickandmortyapi.com/api';
  
  final http.Client _client;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  /// Fetch characters from the API with pagination
  /// page starts from 1
  Future<CharacterResponse> getCharacters({int page = 1}) async {
    try {
      final response = await _client.get(
        Uri.parse('$_baseUrl/character?page=$page'),
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        return CharacterResponse.fromJson(json);
      } else {
        throw ApiException('Failed to fetch characters: ${response.statusCode}');
      }
    } on http.ClientException catch (e) {
      throw ApiException('Network error: ${e.message}');
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Unexpected error: $e');
    }
  }

  /// Fetch a single character by ID
  Future<Character> getCharacter(int id) async {
    try {
      final response = await _client.get(
        Uri.parse('$_baseUrl/character/$id'),
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        return Character.fromJson(json);
      } else if (response.statusCode == 404) {
        throw ApiException('Character not found');
      } else {
        throw ApiException('Failed to fetch character: ${response.statusCode}');
      }
    } on http.ClientException catch (e) {
      throw ApiException('Network error: ${e.message}');
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Unexpected error: $e');
    }
  }

  /// Search characters by name
  Future<CharacterResponse> searchCharacters({
    String? name,
    String? status,
    String? species,
    int page = 1,
  }) async {
    try {
      final queryParams = <String, String>{'page': page.toString()};
      if (name != null && name.isNotEmpty) queryParams['name'] = name;
      if (status != null && status.isNotEmpty) queryParams['status'] = status;
      if (species != null && species.isNotEmpty) queryParams['species'] = species;

      final uri = Uri.parse('$_baseUrl/character').replace(queryParameters: queryParams);
      final response = await _client.get(uri);

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body) as Map<String, dynamic>;
        return CharacterResponse.fromJson(json);
      } else {
        throw ApiException('Failed to search characters: ${response.statusCode}');
      }
    } on http.ClientException catch (e) {
      throw ApiException('Network error: ${e.message}');
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Unexpected error: $e');
    }
  }

  /// Dispose the HTTP client
  void dispose() {
    _client.close();
  }
}

/// Custom exception for API errors
class ApiException implements Exception {
  final String message;
  
  ApiException(this.message);
  
  @override
  String toString() => 'ApiException: $message';
}
