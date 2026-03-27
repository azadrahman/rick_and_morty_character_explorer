import 'package:character_explorer/utils/constant_values.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/character.dart';
import '../providers/character_provider.dart';
import '../widgets/widgets.dart' as widgets;
import 'character_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CharacterProvider>().initialize();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200 &&
        !_scrollController.position.outOfRange) {
      final provider = context.read<CharacterProvider>();
      if (!provider.isLoading &&
          provider.hasMore &&
          !provider.isOffline &&
          !provider.isSearching) {
        provider.loadMore();
      }
    }
  }

  void _onCharacterTap(Character character) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CharacterDetailScreen(characterId: character.id),
      ),
    );
  }

  Future<void> _openSearchFilterDialog() async {
    final provider = context.read<CharacterProvider>();
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => widgets.SearchFilterDialog(
        initialName: provider.searchQuery,
        initialStatus: provider.filterStatus,
        initialSpecies: provider.filterSpecies,
      ),
    );

    if (result != null && mounted) {
      await provider.searchCharacters(
        name: result['name'],
        status: result['status'],
        species: result['species'],
      );
    }
  }

  void _clearFilters() {
    _searchController.clear();
    context.read<CharacterProvider>().resetSearch();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MyColors.darkBg,
      appBar: AppBar(
        centerTitle: false,
        title: const Text('Rick & Morty Characters'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _openSearchFilterDialog,
            tooltip: 'Search & Filter',
          ),
          IconButton(
            icon: const Icon(Icons.favorite),
            onPressed: () => Navigator.pushNamed(context, '/favorites'),
            tooltip: 'Favorites',
          ),
        ],
      ),
      body: Consumer<CharacterProvider>(
        builder: (context, provider, child) {
          return Column(
            children: [
              // Filter chips row
              if (provider.hasActiveFilters)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: MyColors.darkSurface,
                    border: Border(
                      bottom: BorderSide(
                        color: MyColors.primary.withValues(alpha: 0.3),
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              if (provider.searchQuery != null)
                                _buildFilterChip(
                                  label: 'Name: ${provider.searchQuery}',
                                  onRemoved: () => _removeFilter(name: null),
                                ),
                              if (provider.filterStatus != null)
                                _buildFilterChip(
                                  label: 'Status: ${provider.filterStatus}',
                                  onRemoved: () => _removeFilter(status: null),
                                ),
                              if (provider.filterSpecies != null)
                                _buildFilterChip(
                                  label: 'Species: ${provider.filterSpecies}',
                                  onRemoved: () => _removeFilter(species: null),
                                ),
                            ],
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.clear_all, size: 20),
                        onPressed: _clearFilters,
                        tooltip: 'Clear all filters',
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                    ],
                  ),
                ),
              // Main content
              SizedBox(height: 16),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () async {
                    if (provider.hasActiveFilters) {
                      await provider.searchCharacters(
                        name: provider.searchQuery,
                        status: provider.filterStatus,
                        species: provider.filterSpecies,
                      );
                    } else {
                      await provider.loadCharacters();
                    }
                  },
                  color: MyColors.primary,
                  backgroundColor: MyColors.darkSurface,
                  child: _buildCharacterList(provider),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required VoidCallback onRemoved,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Chip(
        label: Text(
          label,
          style: const TextStyle(fontSize: 12, color: MyColors.textPrimary),
        ),
        deleteIcon: const Icon(
          Icons.close,
          size: 16,
          color: MyColors.textSecondary,
        ),
        onDeleted: onRemoved,
        backgroundColor: MyColors.primary.withValues(alpha: 0.3),
        side: BorderSide(color: MyColors.primary.withValues(alpha: 0.5)),
      ),
    );
  }

  void _removeFilter({String? name, String? status, String? species}) {
    final provider = context.read<CharacterProvider>();

    if (name != null) {
      provider.searchCharacters(
        name: null,
        status: provider.filterStatus,
        species: provider.filterSpecies,
      );
    } else if (status != null) {
      provider.searchCharacters(
        name: provider.searchQuery,
        status: null,
        species: provider.filterSpecies,
      );
    } else if (species != null) {
      provider.searchCharacters(
        name: provider.searchQuery,
        status: provider.filterStatus,
        species: null,
      );
    }
  }

  Widget _buildCharacterList(CharacterProvider provider) {
    // Handle different states
    if (provider.state == LoadState.initial ||
        provider.state == LoadState.loading) {
      return const widgets.LoadingWidget(message: 'Loading characters...');
    }

    if (provider.state == LoadState.error && provider.characters.isEmpty) {
      return widgets.ErrorWidget(
        message: provider.errorMessage ?? 'An error occurred',
        onRetry: () {
          if (provider.hasActiveFilters) {
            provider.searchCharacters(
              name: provider.searchQuery,
              status: provider.filterStatus,
              species: provider.filterSpecies,
            );
          } else {
            provider.loadCharacters();
          }
        },
      );
    }

    if (provider.characters.isEmpty) {
      return widgets.EmptyStateWidget(
        title: provider.hasActiveFilters
            ? 'No characters found'
            : 'No characters available',
        subtitle: provider.hasActiveFilters
            ? 'Try adjusting your search or filters'
            : 'Pull down to refresh',
        icon: Icons.search_off,
        actionLabel: provider.hasActiveFilters ? 'Clear filters' : null,
        onAction: provider.hasActiveFilters ? _clearFilters : null,
      );
    }

    return Stack(
      children: [
        ListView.builder(
          controller: _scrollController,
          padding: provider.isOffline
              ? const EdgeInsets.only(top: 50)
              : EdgeInsets.zero,
          itemCount: provider.characters.length + 1,
          itemBuilder: (context, index) {
            if (index == provider.characters.length) {
              if (provider.isLoading && !provider.hasActiveFilters) {
                return const widgets.PaginationLoadingWidget();
              } else if (!provider.hasMore && !provider.hasActiveFilters) {
                return const widgets.PaginationEndWidget();
              }
              return const SizedBox.shrink();
            }

            final character = provider.characters[index];
            return widgets.CharacterCard(
              character: character,
              onTap: () => _onCharacterTap(character),
              isFavorite: false,
            );
          },
        ),
        // Show offline indicator
        if (provider.isOffline)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Material(
              elevation: 4,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: MyColors.darkSurface,
                  border: Border(
                    bottom: BorderSide(
                      color: Colors.orange.withValues(alpha: 0.5),
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(Icons.wifi_off, color: Colors.orange[400], size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        provider.errorMessage ?? 'Offline mode',
                        style: const TextStyle(
                          color: MyColors.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
