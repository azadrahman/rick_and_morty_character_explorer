/// Model for storing local edits to a character
/// All fields are nullable - only non-null values override the API data
class LocalEdit {
  final int characterId;
  final String? name;
  final String? status;
  final String? species;
  final String? type;
  final String? gender;
  final String? originName;
  final String? locationName;
  final DateTime editedAt;

  LocalEdit({
    required this.characterId,
    this.name,
    this.status,
    this.species,
    this.type,
    this.gender,
    this.originName,
    this.locationName,
    required this.editedAt,
  });

  /// Create from JSON for database storage
  Map<String, dynamic> toMap() {
    return {
      'character_id': characterId,
      'name': name,
      'status': status,
      'species': species,
      'type': type,
      'gender': gender,
      'origin_name': originName,
      'location_name': locationName,
      'edited_at': editedAt.toIso8601String(),
    };
  }

  /// Create from database map
  factory LocalEdit.fromMap(Map<String, dynamic> map) {
    return LocalEdit(
      characterId: map['character_id'] as int,
      name: map['name'] as String?,
      status: map['status'] as String?,
      species: map['species'] as String?,
      type: map['type'] as String?,
      gender: map['gender'] as String?,
      originName: map['origin_name'] as String?,
      locationName: map['location_name'] as String?,
      editedAt: DateTime.parse(map['edited_at'] as String),
    );
  }

  /// Check if this edit has any actual changes
  bool get hasEdits =>
      name != null ||
      status != null ||
      species != null ||
      type != null ||
      gender != null ||
      originName != null ||
      locationName != null;

  /// Create a copy with updated fields
  LocalEdit copyWith({
    String? name,
    String? status,
    String? species,
    String? type,
    String? gender,
    String? originName,
    String? locationName,
  }) {
    return LocalEdit(
      characterId: characterId,
      name: name ?? this.name,
      status: status ?? this.status,
      species: species ?? this.species,
      type: type ?? this.type,
      gender: gender ?? this.gender,
      originName: originName ?? this.originName,
      locationName: locationName ?? this.locationName,
      editedAt: DateTime.now(),
    );
  }

  @override
  String toString() {
    return 'LocalEdit(characterId: $characterId, name: $name, status: $status)';
  }
}
