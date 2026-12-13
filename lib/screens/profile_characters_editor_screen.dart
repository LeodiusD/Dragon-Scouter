import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/character.dart';
import '../models/configuration_profile.dart';
import '../providers/configuration_provider.dart';

class ProfileCharactersEditorScreen extends StatefulWidget {
  final ConfigurationProfile profile;

  const ProfileCharactersEditorScreen({super.key, required this.profile});

  @override
  State<ProfileCharactersEditorScreen> createState() =>
      _ProfileCharactersEditorScreenState();
}

class _ProfileCharactersEditorScreenState
    extends State<ProfileCharactersEditorScreen> {
  late List<Character> _characters;

  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _characters = widget.profile.characters.toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Character> get _filteredCharacters {
    final query = _searchQuery.trim().toLowerCase();

    if (query.isEmpty) {
      return _characters;
    }

    return _characters.where((character) {
      return character.name.toLowerCase().contains(query);
    }).toList();
  }

  List<int> get _pointValues {
    return _filteredCharacters
        .map((character) => character.points)
        .toSet()
        .toList()
      ..sort((a, b) => b.compareTo(a));
  }

  void _updateCharacter(Character updatedCharacter) {
    setState(() {
      final index = _characters.indexWhere(
        (character) => character.id == updatedCharacter.id,
      );

      if (index != -1) {
        _characters[index] = updatedCharacter;
      }
    });
  }

  Future<void> _editPoints(Character character) async {
    final newPoints = await showDialog<int>(
      context: context,
      builder: (dialogContext) {
        return _EditCharacterPointsDialog(character: character);
      },
    );

    if (newPoints == null || !mounted) return;

    _updateCharacter(character.copyWith(points: newPoints));
  }

  Future<void> _saveChanges() async {
    setState(() {
      _isSaving = true;
    });

    try {
      final updatedProfile = widget.profile.copyWith(
        characters: List<Character>.unmodifiable(_characters),
      );

      await context.read<ConfigurationProvider>().updateCustomProfile(
        updatedProfile,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Catálogo actualizado correctamente.')),
      );

      Navigator.pop(context);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo guardar el catálogo: $error')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final filteredCharacters = _filteredCharacters;

    return Scaffold(
      appBar: AppBar(title: const Text('Editar personajes')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.profile.name.toUpperCase(),
                  style: TextStyle(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Buscar personaje...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchQuery.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Limpiar búsqueda',
                            onPressed: () {
                              _searchController.clear();
                              setState(() {
                                _searchQuery = '';
                              });
                            },
                            icon: const Icon(Icons.close),
                          ),
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                ),
                const SizedBox(height: 8),
                Text(
                  '${filteredCharacters.length} de ${_characters.length} personajes',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: filteredCharacters.isEmpty
                ? const Center(child: Text('No se encontraron personajes.'))
                : ListView.builder(
                    padding: const EdgeInsets.only(top: 8, bottom: 8),
                    itemCount: _pointValues.length,
                    itemBuilder: (context, index) {
                      final points = _pointValues[index];

                      final charactersInRow = filteredCharacters
                          .where((character) => character.points == points)
                          .toList();

                      return _CharacterCostRow(
                        key: ValueKey(points),
                        points: points,
                        characters: charactersInRow,
                        onEditPoints: _editPoints,
                        onAvailabilityChanged: (character, value) {
                          _updateCharacter(
                            character.copyWith(isAvailable: value),
                          );
                        },
                      );
                    },
                  ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton.icon(
                  onPressed: _isSaving ? null : _saveChanges,
                  icon: _isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save_outlined),
                  label: Text(_isSaving ? 'GUARDANDO...' : 'GUARDAR CAMBIOS'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CharacterCostRow extends StatelessWidget {
  final int points;
  final List<Character> characters;
  final ValueChanged<Character> onEditPoints;
  final void Function(Character character, bool value) onAvailabilityChanged;

  const _CharacterCostRow({
    super.key,
    required this.points,
    required this.characters,
    required this.onEditPoints,
    required this.onAvailabilityChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Text(
                  '$points PUNTOS',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: colorScheme.secondary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(child: Divider(color: colorScheme.outline)),
                const SizedBox(width: 12),
                Text(
                  '${characters.length}',
                  style: TextStyle(color: colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 158,
            child: ScrollConfiguration(
              behavior: const MaterialScrollBehavior().copyWith(
                dragDevices: {
                  PointerDeviceKind.touch,
                  PointerDeviceKind.mouse,
                  PointerDeviceKind.trackpad,
                  PointerDeviceKind.stylus,
                },
              ),
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: characters.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final character = characters[index];

                  return SizedBox(
                    width: 190,
                    child: _CharacterEditorCard(
                      character: character,
                      onEditPoints: () => onEditPoints(character),
                      onAvailabilityChanged: (value) {
                        onAvailabilityChanged(character, value);
                      },
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CharacterEditorCard extends StatelessWidget {
  final Character character;
  final VoidCallback onEditPoints;
  final ValueChanged<bool> onAvailabilityChanged;

  const _CharacterEditorCard({
    required this.character,
    required this.onEditPoints,
    required this.onAvailabilityChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      color: colorScheme.surface,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Row(
          children: [
            SizedBox(
              width: 55,
              height: 110,
              child: ColorFiltered(
                colorFilter: character.isAvailable
                    ? const ColorFilter.mode(Colors.transparent, BlendMode.dst)
                    : ColorFilter.mode(
                        Colors.black.withValues(alpha: 0.65),
                        BlendMode.darken,
                      ),
                child: Image.asset(
                  character.imagePath,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) {
                    return Icon(
                      Icons.person,
                      color: colorScheme.onSurfaceVariant,
                    );
                  },
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    character.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 5),
                  InkWell(
                    onTap: onEditPoints,
                    borderRadius: BorderRadius.circular(4),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 3,
                        horizontal: 2,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${character.points} PTS',
                            style: TextStyle(
                              color: colorScheme.secondary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 5),
                          Icon(
                            Icons.edit,
                            size: 13,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          character.isAvailable ? 'Activo' : 'Desactivado',
                          style: TextStyle(
                            fontSize: 11,
                            color: character.isAvailable
                                ? colorScheme.primary
                                : colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      Switch(
                        value: character.isAvailable,
                        onChanged: onAvailabilityChanged,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EditCharacterPointsDialog extends StatefulWidget {
  final Character character;

  const _EditCharacterPointsDialog({required this.character});

  @override
  State<_EditCharacterPointsDialog> createState() =>
      _EditCharacterPointsDialogState();
}

class _EditCharacterPointsDialogState
    extends State<_EditCharacterPointsDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();

    _controller = TextEditingController(
      text: widget.character.points.toString(),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _confirm() {
    final points = int.tryParse(_controller.text.trim());

    if (points == null || points <= 0) {
      return;
    }

    Navigator.of(context).pop(points);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Coste de ${widget.character.name}'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.done,
        decoration: const InputDecoration(
          labelText: 'Puntos',
          suffixText: 'PTS',
          border: OutlineInputBorder(),
        ),
        onSubmitted: (_) => _confirm(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('CANCELAR'),
        ),
        FilledButton(onPressed: _confirm, child: const Text('ACEPTAR')),
      ],
    );
  }
}
