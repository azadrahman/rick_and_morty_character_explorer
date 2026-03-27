import 'package:character_explorer/utils/app_theme.dart';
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
      providers: [ChangeNotifierProvider(create: (_) => CharacterProvider())],
      child: MaterialApp(
        title: 'Rick & Morty Character Explorer',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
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
                builder: (context) =>
                    CharacterDetailScreen(characterId: characterId),
              );
            default:
              return null;
          }
        },
      ),
    );
  }
}
