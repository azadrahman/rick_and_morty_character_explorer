import 'character.dart';

/// Response model for the Rick and Morty API character list
class CharacterResponse {
  final List<Character> results;
  final PageInfo info;

  CharacterResponse({
    required this.results,
    required this.info,
  });

  factory CharacterResponse.fromJson(Map<String, dynamic> json) {
    return CharacterResponse(
      results: (json['results'] as List<dynamic>?)
              ?.map((e) => Character.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      info: PageInfo.fromJson(json['info'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'results': results.map((c) => c.toJson()).toList(),
      'info': info.toJson(),
    };
  }
}

/// Pagination info from the API
class PageInfo {
  final int count;
  final int pages;
  final String? next;
  final String? prev;

  PageInfo({
    required this.count,
    required this.pages,
    this.next,
    this.prev,
  });

  factory PageInfo.fromJson(Map<String, dynamic> json) {
    return PageInfo(
      count: json['count'] ?? 0,
      pages: json['pages'] ?? 0,
      next: json['next'],
      prev: json['prev'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'count': count,
      'pages': pages,
      'next': next,
      'prev': prev,
    };
  }
}
