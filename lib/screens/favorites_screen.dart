import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/character.dart';
import '../providers/character_provider.dart';
import '../utils/constant_values.dart';
import '../widgets/widgets.dart' as widgets;
import 'character_detail_screen.dart';

/// Favorites screen showing all favorited characters
class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadFavorites());
  }

  Future<void> _loadFavorites() async {
    setState(() => _isLoading = true);
    final provider = context.read<CharacterProvider>();
    await provider.getFavoriteIds();
    setState(() => _isLoading = false);
  }

  void _onCharacterTap(int characterId) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CharacterDetailScreen(characterId: characterId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MyColors.darkBg,
      appBar: AppBar(
        title: const Text('Favorites'),
      ),
      body: _isLoading
          ? const widgets.LoadingWidget(message: 'Loading favorites...')
          : FutureBuilder<List<int>>(
              future: context.read<CharacterProvider>().getFavoriteIds(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const widgets.LoadingWidget();
                }

                if (snapshot.hasError) {
                  return widgets.ErrorWidget(
                    message: 'Failed to load favorites',
                    onRetry: _loadFavorites,
                  );
                }

                final favoriteIds = snapshot.data ?? [];

                if (favoriteIds.isEmpty) {
                  return const widgets.EmptyStateWidget(
                    title: 'No favorites yet',
                    subtitle: 'Add characters to your favorites to see them here',
                    icon: Icons.favorite_border,
                  );
                }

                return FutureBuilder<List<Character>>(
                  future: _loadCharactersWithEdits(favoriteIds),
                  builder: (context, charactersSnapshot) {
                    if (charactersSnapshot.connectionState ==
                        ConnectionState.waiting) {
                      return const widgets.LoadingWidget();
                    }

                    if (charactersSnapshot.hasError) {
                      return widgets.ErrorWidget(
                        message: 'Failed to load characters',
                        onRetry: _loadFavorites,
                      );
                    }

                    final characters = charactersSnapshot.data ?? [];

                    if (characters.isEmpty) {
                      return const widgets.EmptyStateWidget(
                        title: 'No favorites yet',
                        subtitle: 'Add characters to your favorites to see them here',
                        icon: Icons.favorite_border,
                      );
                    }

                    return ListView.builder(
                      itemCount: characters.length,
                      itemBuilder: (context, index) {
                        final character = characters[index];
                        return widgets.CharacterCard(
                          character: character,
                          onTap: () => _onCharacterTap(character.id),
                          onFavoriteToggle: () async {
                            await context.read<CharacterProvider>().toggleFavorite(character.id);
                            _loadFavorites();
                          },
                          isFavorite: true,
                        );
                      },
                    );
                  },
                );
              },
            ),
    );
  }

  Future<List<Character>> _loadCharactersWithEdits(List<int> favoriteIds) async {
    final provider = context.read<CharacterProvider>();
    final List<Character> characters = [];

    for (final id in favoriteIds) {
      final character = await provider.getCharacter(id);
      if (character != null) {
        characters.add(character);
      }
    }

    return characters;
  }
}
