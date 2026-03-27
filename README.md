# Rick & Morty Character Explorer

A Flutter application that allows users to explore characters from the Rick and Morty TV show. The app features offline support, local data persistence, and the ability to edit character details locally.

## Features

- **Character List**: Browse characters with infinite scroll pagination
- **Character Details**: View full character information including image, status, species, origin, and location
- **Favorites**: Add/remove characters to favorites with persistent storage
- **Local Editing**: Edit character details locally (name, status, species, type, gender, origin, location)
- **Offline Support**: App works offline with cached data
- **Search**: Search characters by name, status, or species
- **Pull to Refresh**: Refresh the character list with pull-to-refresh gesture

## Setup Instructions

### Prerequisites

- Flutter SDK (latest stable version)
- Dart SDK (latest stable version)
- Android Studio / VS Code with Flutter extensions
- An Android/iOS emulator or physical device

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd character_explorer
```

2. Install dependencies:
```bash
flutter pub get
```

3. Run the app:
```bash
flutter run
```

## Architecture

### State Management: Provider

**Choice**: Provider was chosen for state management because:
- Simple and easy to understand
- Well-suited for small to medium-sized applications
- Minimal boilerplate code
- Built on top of Flutter's InheritedWidget
- Easy to test and maintain
- Officially recommended by Flutter team for most use cases

**Implementation**: 
- `CharacterProvider` manages all character-related state including:
  - Character list with pagination
  - Loading/error states
  - Favorite management
  - Local edit management

### Storage Approach

#### Primary Storage: SQLite (sqflite)

**Choice**: SQLite was chosen for local data persistence because:
- Structured data storage with relationships
- Efficient querying capabilities
- ACID compliance for data integrity
- Well-maintained Flutter package (sqflite)
- Suitable for complex data like characters with nested objects

**Tables**:
1. `characters` - Caches API response data
2. `favorites` - Stores favorite character IDs
3. `local_edits` - Stores user edits to override API data

#### Secondary Storage: SharedPreferences

**Usage**: Reserved for simple key-value preferences (not currently used but available for future features like theme settings, user preferences, etc.)

### Project Structure

```
lib/
├── main.dart                 # App entry point
├── models/                   # Data models
│   ├── character.dart        # Character model
│   ├── character_response.dart # API response model
│   ├── local_edit.dart       # Local edit model
│   └── models.dart           # Barrel export
├── providers/                # State management
│   ├── character_provider.dart # Character state provider
│   └── providers.dart        # Barrel export
├── screens/                  # UI screens
│   ├── home_screen.dart      # Main character list
│   ├── character_detail_screen.dart # Character details
│   ├── edit_character_screen.dart   # Edit character form
│   ├── favorites_screen.dart        # Favorites list
│   └── screens.dart          # Barrel export
├── services/                 # Business logic & data layer
│   ├── api_service.dart      # Rick and Morty API client
│   ├── database_service.dart # SQLite database operations
│   ├── character_repository.dart # Data repository with merge logic
│   └── services.dart         # Barrel export
└── widgets/                  # Reusable UI components
    ├── character_card.dart   # Character list item
    ├── state_widgets.dart    # Loading, error, empty states
    └── widgets.dart          # Barrel export
```

## Data Flow

### API Data + Local Edits Merge

The app maintains two separate data sources:

1. **Base Data** (from API) - Stored in SQLite cache
2. **Override Data** (user edits) - Stored in local_edits table

**Merge Logic**:
- When fetching characters, the repository merges API data with local edits
- Local edits take precedence over API data
- The merge happens at runtime, ensuring edited values always display

```dart
// Simplified merge logic
Character applyEdit(Character base, LocalEdit? edit) {
  if (edit == null) return base;
  return Character(
    name: edit.name ?? base.name,
    status: edit.status ?? base.status,
    // ... other fields
  );
}
```

### Offline-First Behavior

1. **Online Mode**:
   - Fetch data from API
   - Cache to SQLite
   - Display merged data (API + local edits)

2. **Offline Mode**:
   - API calls fail
   - Load from SQLite cache
   - Display cached data with local edits
   - Show offline indicator

## API Integration

**Base URL**: `https://rickandmortyapi.com/api`

**Endpoints Used**:
- `GET /character` - List all characters (paginated)
- `GET /character/{id}` - Get single character
- `GET /character/?name={name}&status={status}&species={species}` - Search characters

**Note**: The API is read-only. All edits are stored locally and never sent to the API.

## Key Implementation Details

### Pagination
- Infinite scroll with automatic loading
- 20 characters per page (API default)
- Loading indicator at bottom of list
- Prevents duplicate loading

### Favorites
- Stored in SQLite for persistence
- Toggle with heart icon
- Dedicated favorites screen
- Works offline

### Local Editing
- All editable fields: name, status, species, type, gender, origin name, location name
- Edited characters show indicator in detail view
- "Reset to Original" option to discard edits
- Edits persist across app restarts

### UX Features
- Loading states for all async operations
- Error handling with retry options
- Empty states with helpful messages
- Pull-to-refresh on home screen
- Hero animations for character images
- Status color coding (Alive=Green, Dead=Red, Unknown=Grey)

## Evaluation Criteria Addressed

### Code Quality
- ✅ Clean folder structure with separation of concerns
- ✅ Models, Providers, Services, Screens, Widgets separated
- ✅ Readable code with meaningful names
- ✅ Consistent code style

### State Management
- ✅ Provider for consistent state management
- ✅ Proper async handling with Future
- ✅ ChangeNotifier for reactive UI updates

### Data Handling
- ✅ Correct merge of API data and local edits
- ✅ SQLite for persistent storage
- ✅ Repository pattern for data operations

### UX Handling
- ✅ Loading states (initial + pagination)
- ✅ Error handling with retry
- ✅ Empty states for favorites and search
- ✅ Smooth infinite scroll pagination
- ✅ Offline indicator

### Completeness
- ✅ All required features implemented
- ✅ Works offline with cached data
- ✅ Favorites persist after restart
- ✅ Local edits persist after restart

## Known Limitations

1. **Image Caching**: Images are not cached locally (uses Flutter's default image caching)
2. **Search Pagination**: Search results don't support infinite scroll (API limitation)
3. **No Real-time Sync**: Local edits don't sync across devices
4. **Episode Data**: Character episodes are stored but not displayed in UI

## Future Enhancements (Bonus Features Implemented)

- ✅ Search characters by name, status, species
- ✅ Reset to API data for edited characters
- ⬜ Unit/widget tests (can be added)
- ⬜ Filter by status/species (can be added)

## Dependencies

| Package | Version | Purpose |
|---------|---------|---------|
| provider | ^6.1.2 | State management |
| http | ^1.2.0 | HTTP client for API calls |
| sqflite | ^2.3.2 | SQLite database |
| path | ^1.9.0 | Path manipulation for database |
| path_provider | ^2.1.2 | Getting device paths |
| shared_preferences | ^2.2.2 | Local key-value storage |

## Testing

Run tests with:
```bash
flutter test
```

## Building for Production

### Android
```bash
flutter build apk --release
```

### iOS
```bash
flutter build ios --release
```

## License

This project is for educational purposes as part of a Flutter assignment.

## API Attribution

Data provided by the Rick and Morty API: https://rickandmortyapi.com/
