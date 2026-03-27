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
            // Character Image
            Center(
              child: Hero(
                tag: 'character_${character.id}',
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.network(
                    character.image,
                    width: 200,
                    height: 200,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: 200,
                        height: 200,
                        color: Colors.grey[300],
                        child: const Icon(Icons.person, size: 100),
                      );
                    },
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name
                  Text(
                    character.name,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  // Status and Species
                  Row(
                    children: [
                      _buildStatusChip(character.status),
                      const SizedBox(width: 8),
                      Chip(
                        label: Text(character.species),
                        backgroundColor: Colors.blue[100],
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  // Details Section
                  _buildSectionTitle('Details'),
                  const SizedBox(height: 8),
                  _buildDetailRow('Gender', character.gender),
                  _buildDetailRow('Type', character.type.isEmpty ? 'Unknown' : character.type),
                  const Divider(height: 32),
                  // Origin Section
                  _buildSectionTitle('Origin'),
                  const SizedBox(height: 8),
                  _buildDetailRow('Name', character.origin.name),
                  const Divider(height: 32),
                  // Location Section
                  _buildSectionTitle('Location'),
                  const SizedBox(height: 8),
                  _buildDetailRow('Name', character.location.name),
                  const Divider(height: 32),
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

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: Colors.grey[700],
          ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color backgroundColor;
    Color textColor;

    switch (status.toLowerCase()) {
      case 'alive':
        backgroundColor = Colors.green[100]!;
        textColor = Colors.green[800]!;
        break;
      case 'dead':
        backgroundColor = Colors.red[100]!;
        textColor = Colors.red[800]!;
        break;
      default:
        backgroundColor = Colors.grey[300]!;
        textColor = Colors.grey[800]!;
    }

    return Chip(
      label: Text(status),
      backgroundColor: backgroundColor,
      labelStyle: TextStyle(color: textColor, fontWeight: FontWeight.bold),
    );
  }
}
