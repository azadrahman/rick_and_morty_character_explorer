import 'package:character_explorer/utils/constant_values.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/character_provider.dart';
import '../widgets/widgets.dart' as widgets;
import 'edit_character_screen.dart';

/// Character detail screen showing full character information
class CharacterDetailScreen extends StatefulWidget {
  final int characterId;

  const CharacterDetailScreen({super.key, required this.characterId});

  @override
  State<CharacterDetailScreen> createState() => _CharacterDetailScreenState();
}

class _CharacterDetailScreenState extends State<CharacterDetailScreen> {
  Character? _character;
  bool _isLoading = true;
  bool _isFavorite = false;
  LocalEdit? _localEdit;

  @override
  void initState() {
    super.initState();
    _loadCharacter();
    _checkFavorite();
    _loadLocalEdit();
  }

  Future<void> _loadCharacter() async {
    final provider = context.read<CharacterProvider>();
    final character = await provider.getCharacter(widget.characterId);
    setState(() {
      _character = character;
      _isLoading = false;
    });
  }

  Future<void> _checkFavorite() async {
    final provider = context.read<CharacterProvider>();
    final isFav = await provider.isFavorite(widget.characterId);
    setState(() {
      _isFavorite = isFav;
    });
  }

  Future<void> _loadLocalEdit() async {
    final provider = context.read<CharacterProvider>();
    final edit = await provider.getLocalEdit(widget.characterId);
    setState(() {
      _localEdit = edit;
    });
  }

  Future<void> _toggleFavorite() async {
    final provider = context.read<CharacterProvider>();
    await provider.toggleFavorite(widget.characterId);
    setState(() {
      _isFavorite = !_isFavorite;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isFavorite ? 'Added to favorites' : 'Removed from favorites',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  void _editCharacter() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditCharacterScreen(
          characterId: widget.characterId,
          character: _character,
        ),
      ),
    ).then((_) {
      // Reload character after edit
      _loadCharacter();
      _loadLocalEdit();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: MyColors.darkBg,
        body: widgets.LoadingWidget(message: 'Loading character...'),
      );
    }

    if (_character == null) {
      return Scaffold(
        backgroundColor: MyColors.darkBg,
        appBar: AppBar(title: const Text('Character Details')),
        body: widgets.ErrorWidget(
          message: 'Character not found',
          onRetry: _loadCharacter,
        ),
      );
    }

    final character = _character!;

    return Scaffold(
      backgroundColor: MyColors.darkBg,
      appBar: AppBar(
        title: Text(character.name),
        actions: [
          IconButton(
            icon: Icon(
              _isFavorite ? Icons.favorite : Icons.favorite_border,
              color: _isFavorite ? MyColors.accent : MyColors.textPrimary,
            ),
            onPressed: _toggleFavorite,
            tooltip: _isFavorite ? 'Remove from favorites' : 'Add to favorites',
          ),
          IconButton(
            icon: const Icon(Icons.edit, color: MyColors.textPrimary),
            onPressed: _editCharacter,
            tooltip: 'Edit character',
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image with gradient overlay
            Stack(
              children: [
                Hero(
                  tag: 'character_${character.id}',
                  child: Image.network(
                    character.image,
                    width: double.infinity,
                    height: 350,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: double.infinity,
                        height: 350,
                        color: MyColors.darkSurface,
                        child: const Icon(
                          Icons.person,
                          size: 100,
                          color: MyColors.textMuted,
                        ),
                      );
                    },
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Container(
                        width: double.infinity,
                        height: 350,
                        color: MyColors.darkSurface,
                        child: Center(
                          child: CircularProgressIndicator(
                            value: loadingProgress.expectedTotalBytes != null
                                ? loadingProgress.cumulativeBytesLoaded /
                                      loadingProgress.expectedTotalBytes!
                                : null,
                            strokeWidth: 2,
                            color: MyColors.primary,
                          ),
                        ),
                      );
                    },
                  ),
                ),
                // Gradient overlay at bottom of image
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    height: 100,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          MyColors.darkBg.withOpacity(0.9),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name
                  Center(
                    child: Column(
                      children: [
                        Text(
                          character.name,
                          style: const TextStyle(
                            color: MyColors.textPrimary,
                            fontWeight: FontWeight.bold,
                            fontSize: 28,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _buildStatusDot(character.status),
                            const SizedBox(width: 8),
                            Text(
                              character.status,
                              style: const TextStyle(
                                color: MyColors.textSecondary,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),
                  // Details Section
                  _buildSection(
                    title: 'Details',
                    icon: Icons.info_outline,
                    rows: [
                      _buildDetailRow(
                        'Species',
                        character.species.isEmpty
                            ? 'Unknown'
                            : character.species,
                      ),
                      _buildDetailRow('Gender', character.gender),
                    ],
                  ),

                  const SizedBox(height: 16),
                  // Origin Section
                  _buildSection(
                    title: 'Origin',
                    icon: Icons.public,
                    rows: [_buildDetailRow(character.origin.name, '')],
                  ),

                  const SizedBox(height: 16),
                  // Location Section
                  _buildSection(
                    title: 'Location',
                    icon: Icons.place,
                    rows: [_buildDetailRow(character.location.name, '')],
                  ),
                  const SizedBox(height: 16),
                  // Local Edit Indicator
                  if (_localEdit != null && _localEdit!.hasEdits) ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: MyColors.darkSurface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.amber.withOpacity(0.5),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.edit_note, color: Colors.amber[400]),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'This character has been edited locally',
                              style: const TextStyle(
                                color: MyColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required List<Widget> rows,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: MyColors.primary, size: 20),
            const SizedBox(width: 8),
            Text(
              title.toUpperCase(),
              style: const TextStyle(
                color: MyColors.textPrimary,
                fontWeight: FontWeight.bold,
                fontSize: 14,
                letterSpacing: 1,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: MyColors.darkCard,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: MyColors.primary.withOpacity(0.2)),
            boxShadow: [
              BoxShadow(
                color: MyColors.primary.withOpacity(0.1),
                blurRadius: 8,
              ),
            ],
          ),
          child: Column(children: rows),
        ),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: MyColors.textMuted,
              fontSize: 14,
            ),
          ),
          Flexible(
            child: Text(
              value.isEmpty ? 'Unknown' : value,
              style: const TextStyle(color: MyColors.textPrimary, fontSize: 14),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusDot(String status) {
    Color color;
    switch (status.toLowerCase()) {
      case 'alive':
        color = MyColors.alive;
        break;
      case 'dead':
        color = MyColors.dead;
        break;
      default:
        color = MyColors.unknown;
    }
    return Container(
      width: 14,
      height: 14,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.6),
            blurRadius: 6,
            spreadRadius: 2,
          ),
        ],
      ),
    );
  }
}
