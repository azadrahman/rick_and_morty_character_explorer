import 'package:flutter/material.dart';

/// Dialog for searching and filtering characters
class SearchFilterDialog extends StatefulWidget {
  final String? initialName;
  final String? initialStatus;
  final String? initialSpecies;

  const SearchFilterDialog({
    super.key,
    this.initialName,
    this.initialStatus,
    this.initialSpecies,
  });

  @override
  State<SearchFilterDialog> createState() => _SearchFilterDialogState();
}

class _SearchFilterDialogState extends State<SearchFilterDialog> {
  late TextEditingController _nameController;
  String? _selectedStatus;
  String? _selectedSpecies;

  // Common statuses from the API
  static const List<String> _statuses = ['Alive', 'Dead', 'Unknown'];
  
  // Common species from the API
  static const List<String> _species = [
    'Human',
    'Alien',
    'Robot',
    'Animal',
    'Mythological',
    'Disease',
    'Humanoid',
    'Parasite',
    'Unknown',
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName ?? '');
    _selectedStatus = widget.initialStatus;
    _selectedSpecies = widget.initialSpecies;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Search & Filter'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Name search
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Name',
                hintText: 'Search by name...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 16),
            // Status filter
            const Text('Status', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilterChip(
                  label: const Text('All'),
                  selected: _selectedStatus == null,
                  onSelected: (selected) {
                    setState(() {
                      _selectedStatus = null;
                    });
                  },
                ),
                ..._statuses.map((status) => FilterChip(
                  label: Text(status),
                  selected: _selectedStatus == status,
                  onSelected: (selected) {
                    setState(() {
                      _selectedStatus = selected ? status : null;
                    });
                  },
                )),
              ],
            ),
            const SizedBox(height: 16),
            // Species filter
            const Text('Species', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilterChip(
                  label: const Text('All'),
                  selected: _selectedSpecies == null,
                  onSelected: (selected) {
                    setState(() {
                      _selectedSpecies = null;
                    });
                  },
                ),
                ..._species.map((sp) => FilterChip(
                  label: Text(sp),
                  selected: _selectedSpecies == sp,
                  onSelected: (selected) {
                    setState(() {
                      _selectedSpecies = selected ? sp : null;
                    });
                  },
                )),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            _nameController.clear();
            setState(() {
              _selectedStatus = null;
              _selectedSpecies = null;
            });
          },
          child: const Text('Clear'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            Navigator.pop(context, {
              'name': _nameController.text.trim().isEmpty 
                  ? null 
                  : _nameController.text.trim(),
              'status': _selectedStatus,
              'species': _selectedSpecies,
            });
          },
          child: const Text('Apply'),
        ),
      ],
    );
  }
}
