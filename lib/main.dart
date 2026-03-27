import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/character_provider.dart';
import 'screens/screens.dart';

void main() {
  runApp(const CharacterExplorerApp());
}

class CharacterExplorerApp extends StatelessWidget {
  const CharacterExplorerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => CharacterProvider(),
        ),
      ],
      child: MaterialApp(
        title: 'Rick & Morty Character Explorer',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.green,
            brightness: Brightness.light,
          ),
          useMaterial3: true,
          appBarTheme: const AppBarTheme(
            centerTitle: true,
            elevation: 0,
          ),
          cardTheme: CardThemeData(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
          ),
        ),
        home: const HomeScreen(),
        onGenerateRoute: (settings) {
          switch (settings.name) {
            case '/favorites':
              return MaterialPageRoute(
                builder: (context) => const FavoritesScreen(),
              );
            case '/character':
              final characterId = settings.arguments as int;
              return MaterialPageRoute(
                builder: (context) => CharacterDetailScreen(characterId: characterId),
              );
            default:
              return null;
          }
        },
      ),
    );
  }
}
