import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/character_provider.dart';

/// Screen for editing character details locally
class EditCharacterScreen extends StatefulWidget {
  final int characterId;
  final Character? character;

  const EditCharacterScreen({
    super.key,
    required this.characterId,
    this.character,
  });

  @override
  State<EditCharacterScreen> createState() => _EditCharacterScreenState();
}

class _EditCharacterScreenState extends State<EditCharacterScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _statusController;
  late TextEditingController _speciesController;
  late TextEditingController _typeController;
  late TextEditingController _genderController;
  late TextEditingController _originController;
  late TextEditingController _locationController;

  bool _hasChanges = false;

  @override
  void initState() {
    super.initState();
    final character = widget.character;
    _nameController = TextEditingController(text: character?.name ?? '');
    _statusController = TextEditingController(text: character?.status ?? '');
    _speciesController = TextEditingController(text: character?.species ?? '');
    _typeController = TextEditingController(text: character?.type ?? '');
    _genderController = TextEditingController(text: character?.gender ?? '');
    _originController = TextEditingController(text: character?.origin.name ?? '');
    _locationController = TextEditingController(text: character?.location.name ?? '');

    // Listen for changes
    _setupListeners();
  }

  void _setupListeners() {
    void onChanged() => setState(() => _hasChanges = true);
    
    _nameController.addListener(onChanged);
    _statusController.addListener(onChanged);
    _speciesController.addListener(onChanged);
    _typeController.addListener(onChanged);
    _genderController.addListener(onChanged);
    _originController.addListener(onChanged);
    _locationController.addListener(onChanged);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _statusController.dispose();
    _speciesController.dispose();
    _typeController.dispose();
    _genderController.dispose();
    _originController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  Future<void> _saveEdit() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<CharacterProvider>();
    
    final edit = LocalEdit(
      characterId: widget.characterId,
      name: _nameController.text.trim(),
      status: _statusController.text.trim(),
      species: _speciesController.text.trim(),
      type: _typeController.text.trim(),
      gender: _genderController.text.trim(),
      originName: _originController.text.trim(),
      locationName: _locationController.text.trim(),
      editedAt: DateTime.now(),
    );

    await provider.saveEdit(edit);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Changes saved successfully'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    }
  }

  Future<void> _resetToOriginal() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset to Original'),
        content: const Text(
          'Are you sure you want to discard all changes and reset to the original data?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Reset'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final provider = context.read<CharacterProvider>();
      await provider.resetEdit(widget.characterId);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Reset to original data'),
          ),
        );
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Character'),
        actions: [
          if (widget.character != null)
            IconButton(
              icon: const Icon(Icons.undo),
              onPressed: _resetToOriginal,
              tooltip: 'Reset to original',
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildTextField(
              controller: _nameController,
              label: 'Name',
              icon: Icons.person,
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _statusController,
              label: 'Status',
              icon: Icons.health_and_safety,
              helperText: 'e.g., Alive, Dead, Unknown',
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _speciesController,
              label: 'Species',
              icon: Icons.pets,
              helperText: 'e.g., Human, Alien, Robot',
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _typeController,
              label: 'Type',
              icon: Icons.category,
              helperText: 'e.g., Humanoid, Mythological (optional)',
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _genderController,
              label: 'Gender',
              icon: Icons.wc,
              helperText: 'e.g., Male, Female, Other',
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _originController,
              label: 'Origin Name',
              icon: Icons.public,
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _locationController,
              label: 'Location Name',
              icon: Icons.place,
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: _hasChanges ? _saveEdit : null,
              icon: const Icon(Icons.save),
              label: const Text('Save Changes'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Note: Changes are stored locally and will override the API data.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey[600],
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? helperText,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        helperText: helperText,
        border: const OutlineInputBorder(),
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Please enter $label';
        }
        return null;
      },
    );
  }
}
