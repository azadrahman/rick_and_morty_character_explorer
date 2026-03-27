import 'local_edit.dart';

/// Character model representing data from Rick and Morty API
class Character {
  final int id;
  final String name;
  final String status;
  final String species;
  final String type;
  final String gender;
  final LocationInfo origin;
  final LocationInfo location;
  final String image;
  final List<String> episode;
  final String url;
  final DateTime created;

  Character({
    required this.id,
    required this.name,
    required this.status,
    required this.species,
    required this.type,
    required this.gender,
    required this.origin,
    required this.location,
    required this.image,
    required this.episode,
    required this.url,
    required this.created,
  });

  factory Character.fromJson(Map<String, dynamic> json) {
    return Character(
      id: json['id'] ?? 0,
      name: json['name'] ?? 'Unknown',
      status: json['status'] ?? 'Unknown',
      species: json['species'] ?? 'Unknown',
      type: json['type'] ?? '',
      gender: json['gender'] ?? 'Unknown',
      origin: LocationInfo.fromJson(json['origin'] ?? {}),
      location: LocationInfo.fromJson(json['location'] ?? {}),
      image: json['image'] ?? '',
      episode: List<String>.from(json['episode'] ?? []),
      url: json['url'] ?? '',
      created: DateTime.parse(json['created'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'status': status,
      'species': species,
      'type': type,
      'gender': gender,
      'origin': origin.toJson(),
      'location': location.toJson(),
      'image': image,
      'episode': episode,
      'url': url,
      'created': created.toIso8601String(),
    };
  }

  /// Create a copy with local edits applied
  Character copyWithLocalEdit(LocalEdit edit) {
    return Character(
      id: id,
      name: edit.name ?? name,
      status: edit.status ?? status,
      species: edit.species ?? species,
      type: edit.type ?? type,
      gender: edit.gender ?? gender,
      origin: LocationInfo(
        name: edit.originName ?? origin.name,
        url: origin.url,
      ),
      location: LocationInfo(
        name: edit.locationName ?? location.name,
        url: location.url,
      ),
      image: image,
      episode: episode,
      url: url,
      created: created,
    );
  }

  @override
  String toString() {
    return 'Character(id: $id, name: $name, status: $status, species: $species)';
  }
}

/// Location info model
class LocationInfo {
  final String name;
  final String url;

  LocationInfo({
    required this.name,
    required this.url,
  });

  factory LocationInfo.fromJson(Map<String, dynamic> json) {
    return LocationInfo(
      name: json['name'] ?? 'Unknown',
      url: json['url'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'url': url,
    };
  }

  @override
  String toString() => 'LocationInfo(name: $name)';
}
