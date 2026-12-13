import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'profile_characters_editor_screen.dart';
import '../models/configuration_profile.dart';
import '../providers/configuration_provider.dart';

class ProfileEditorScreen extends StatefulWidget {
  final ConfigurationProfile profile;

  const ProfileEditorScreen({super.key, required this.profile});

  @override
  State<ProfileEditorScreen> createState() => _ProfileEditorScreenState();
}

class _ProfileEditorScreenState extends State<ProfileEditorScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _pointsController;
  late final TextEditingController _maxCharactersController;

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(text: widget.profile.name);
    _descriptionController = TextEditingController(
      text: widget.profile.description,
    );
    _pointsController = TextEditingController(
      text: widget.profile.defaultPoints.toString(),
    );
    _maxCharactersController = TextEditingController(
      text: widget.profile.maxCharactersPerTeam.toString(),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _pointsController.dispose();
    _maxCharactersController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    final name = _nameController.text.trim();
    final points = int.tryParse(_pointsController.text.trim());
    final maxCharacters = int.tryParse(_maxCharactersController.text.trim());

    if (name.isEmpty) {
      _showMessage('El nombre del perfil no puede estar vacío.');
      return;
    }

    if (points == null || points <= 0) {
      _showMessage('El presupuesto debe ser un número positivo.');
      return;
    }

    if (maxCharacters == null || maxCharacters <= 0) {
      _showMessage('El límite de personajes debe ser positivo.');
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final provider = context.read<ConfigurationProvider>();

      final latestProfile = provider.profiles.firstWhere(
        (profile) => profile.id == widget.profile.id,
      );

      final updatedProfile = latestProfile.copyWith(
        name: name,
        description: _descriptionController.text.trim(),
        defaultPoints: points,
        maxCharactersPerTeam: maxCharacters,
      );

      await provider.updateCustomProfile(updatedProfile);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Perfil actualizado correctamente.')),
      );

      Navigator.pop(context);
    } catch (error) {
      if (!mounted) return;
      _showMessage('No se pudo guardar el perfil: $error');
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Editar perfil')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              Icon(Icons.tune, color: colorScheme.primary, size: 28),
              const SizedBox(width: 12),
              Text(
                'CONFIGURACIÓN GENERAL',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _nameController,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              labelText: 'Nombre del perfil',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.badge_outlined),
            ),
          ),
          const SizedBox(height: 18),
          TextField(
            controller: _descriptionController,
            textCapitalization: TextCapitalization.sentences,
            minLines: 2,
            maxLines: 4,
            decoration: const InputDecoration(
              labelText: 'Descripción',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.description_outlined),
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 18),
          TextField(
            controller: _pointsController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Presupuesto inicial',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.stars_outlined),
              suffixText: 'puntos',
            ),
          ),
          const SizedBox(height: 18),
          TextField(
            controller: _maxCharactersController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Máximo de personajes por equipo',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.groups_outlined),
            ),
          ),
          const SizedBox(height: 28),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest.withValues(
                alpha: 0.35,
              ),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: colorScheme.outline.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: colorScheme.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Los cambios solo afectan a este perfil personalizado. '
                    'El catálogo de personajes y sus exclusiones '
                    'permanecerán sin cambios.',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: () {
              final latestProfile = context
                  .read<ConfigurationProvider>()
                  .profiles
                  .firstWhere((profile) => profile.id == widget.profile.id);

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      ProfileCharactersEditorScreen(profile: latestProfile),
                ),
              );
            },
            icon: const Icon(Icons.groups_outlined),
            label: const Text('EDITAR PERSONAJES'),
          ),
          const SizedBox(height: 28),
          FilledButton.icon(
            onPressed: _isSaving ? null : _saveProfile,
            icon: _isSaving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.save_outlined),
            label: Text(_isSaving ? 'GUARDANDO...' : 'GUARDAR CAMBIOS'),
          ),
        ],
      ),
    );
  }
}
