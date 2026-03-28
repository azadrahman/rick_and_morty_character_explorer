# Rick & Morty Character Explorer

A Flutter application that allows users to explore characters from the Rick and Morty TV show. The app features offline support, local data persistence, and the ability to edit character details locally.

## Features

- **Character List**: Browse characters with infinite scroll pagination
- **Character Details**: View full character information including image, status, species, origin, and location
- **Favorites**: Add/remove characters to favorites with persistent storage
- **Local Editing**: Edit character details locally (name, status, species, type, gender, origin, location)
- **Offline Support**: App works offline with cached data
- **Search & Filter**: Search & filter characters by name, status, or species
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
git clone https://github.com/azadrahman/rick_and_morty_character_explorer.git
cd rick_and_morty_character_explorer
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

## Known Limitations

1. **Image Caching**: Images are not cached locally (uses Flutter's default image caching)
2. **Search Pagination**: Search results don't support infinite scroll (API limitation)
3. **No Real-time Sync**: Local edits don't sync across devices

## Testing

Run tests with:

```bash
flutter test
```
