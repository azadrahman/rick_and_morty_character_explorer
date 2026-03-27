import 'package:flutter/material.dart';
import '../utils/constant_values.dart';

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
    return Dialog(
      backgroundColor: MyColors.darkCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 400),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Icon(Icons.filter_list, color: MyColors.primary),
                const SizedBox(width: 12),
                const Text(
                  'Search & Filter',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: MyColors.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            // Name search
            const Text(
              'Name',
              style: TextStyle(
                color: MyColors.textSecondary,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _nameController,
              style: const TextStyle(color: MyColors.textPrimary),
              decoration: InputDecoration(
                hintText: 'Search by name...',
                prefixIcon: const Icon(Icons.search, color: MyColors.primary),
                filled: true,
                fillColor: MyColors.darkSurface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 20),
            // Status filter
            const Text(
              'Status',
              style: TextStyle(
                color: MyColors.textSecondary,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildFilterChip('All', _selectedStatus == null, () {
                  setState(() {
                    _selectedStatus = null;
                  });
                }),
                ..._statuses.map((status) => _buildFilterChip(
                  status,
                  _selectedStatus == status,
                  () {
                    setState(() {
                      _selectedStatus = status;
                    });
                  },
                )),
              ],
            ),
            const SizedBox(height: 20),
            // Species filter
            const Text(
              'Species',
              style: TextStyle(
                color: MyColors.textSecondary,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildFilterChip('All', _selectedSpecies == null, () {
                  setState(() {
                    _selectedSpecies = null;
                  });
                }),
                ..._species.map((sp) => _buildFilterChip(
                  sp,
                  _selectedSpecies == sp,
                  () {
                    setState(() {
                      _selectedSpecies = sp;
                    });
                  },
                )),
              ],
            ),
            const SizedBox(height: 24),
            // Actions
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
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
                const SizedBox(width: 8),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                const SizedBox(width: 8),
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
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? MyColors.primary.withOpacity(0.3) : MyColors.darkSurface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? MyColors.primary : MyColors.darkSurface,
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? MyColors.textPrimary : MyColors.textSecondary,
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
