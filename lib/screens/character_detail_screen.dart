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
        body: widgets.LoadingWidget(message: 'Loading character...'),
      );
    }

    if (_character == null) {
      return Scaffold(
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
              color: _isFavorite ? Colors.red : null,
            ),
            onPressed: _toggleFavorite,
            tooltip: _isFavorite ? 'Remove from favorites' : 'Add to favorites',
          ),
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: _editCharacter,
            tooltip: 'Edit character',
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Hero(
              tag: 'character_${character.id}',
              child: Image.network(
                character.image,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: double.infinity,
                    height: 300,
                    color: Colors.grey[300],
                    child: const Icon(Icons.person, size: 100),
                  );
                },
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Container(
                    width: double.infinity,
                    height: 300,
                    color: Colors.grey[300],
                    child: Center(
                      child: CircularProgressIndicator(
                        value: loadingProgress.expectedTotalBytes != null
                            ? loadingProgress.cumulativeBytesLoaded /
                                  loadingProgress.expectedTotalBytes!
                            : null,
                        strokeWidth: 2,
                      ),
                    ),
                  );
                },
              ),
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
                          style: TextStyle(
                            color: Colors.grey[400],
                            fontWeight: FontWeight.bold,
                            fontSize: 24,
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
                              style: TextStyle(color: Colors.green),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),
                  // Details Section
                  _buildSection(
                    title: 'Details',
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
                    rows: [_buildDetailRow('🌍 ${character.origin.name}', '')],
                  ),

                  const SizedBox(height: 16),
                  // Location Section
                  _buildSection(
                    title: 'Location',
                    rows: [
                      _buildDetailRow('🌍 ${character.location.name}', ''),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Local Edit Indicator
                  if (_localEdit != null && _localEdit!.hasEdits) ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.amber[100],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.edit_note, color: Colors.amber[800]),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'This character has been edited locally',
                              style: TextStyle(color: Colors.amber[900]),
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

  Widget _buildSection({required String title, required List<Widget> rows}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title.toUpperCase(),
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: Colors.grey[500],
          ),
        ),
        SizedBox(height: 8),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: MyColors.darkBody,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(children: rows),
        ),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),

          Flexible(
            child: Text(value, style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusDot(String status) {
    Color color;
    switch (status.toLowerCase()) {
      case 'alive':
        color = Colors.green;
        break;
      case 'dead':
        color = Colors.red;
        break;
      default:
        color = Colors.grey;
    }
    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
