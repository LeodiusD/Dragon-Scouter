import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'profile_editor_screen.dart';
import '../models/configuration_profile.dart';
import '../providers/configuration_provider.dart';

class ProfilesScreen extends StatelessWidget {
  const ProfilesScreen({super.key});

  Future<void> _showCreateProfileDialog(
    BuildContext context,
    ConfigurationProvider provider,
  ) async {
    final nameController = TextEditingController();
    final descriptionController = TextEditingController();

    String sourceProfileId =
        provider.selectedProfileId ?? provider.profiles.first.id;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Crear perfil'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextField(
                      controller: nameController,
                      autofocus: true,
                      decoration: const InputDecoration(
                        labelText: 'Nombre del perfil',
                        hintText: 'Ej. Mi configuración',
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: descriptionController,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Descripción',
                        hintText: 'Descripción opcional',
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'COPIAR CONFIGURACIÓN DE',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      initialValue: sourceProfileId,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                      ),
                      items: provider.profiles.map((profile) {
                        return DropdownMenuItem(
                          value: profile.id,
                          child: Text(
                            profile.name,
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() {
                            sourceProfileId = value;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'El nuevo perfil heredará los personajes, '
                      'puntos y grupos de exclusión del perfil elegido. '
                      'Después podrás modificarlos independientemente.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('CANCELAR'),
                ),
                FilledButton(
                  onPressed: () async {
                    final name = nameController.text.trim();

                    if (name.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Introduce un nombre para el perfil.'),
                        ),
                      );
                      return;
                    }

                    try {
                      final newProfile = await provider.createCustomProfile(
                        sourceProfileId: sourceProfileId,
                        name: name,
                        description: descriptionController.text.trim(),
                      );

                      if (!context.mounted) return;

                      Navigator.pop(dialogContext);

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Perfil "${newProfile.name}" creado.'),
                        ),
                      );
                    } catch (error) {
                      if (!context.mounted) return;

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('No se pudo crear el perfil: $error'),
                        ),
                      );
                    }
                  },
                  child: const Text('CREAR'),
                ),
              ],
            );
          },
        );
      },
    );

    nameController.dispose();
    descriptionController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Perfiles')),
      body: Consumer<ConfigurationProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.error != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, size: 40),
                    const SizedBox(height: 12),
                    const Text('No se pudieron cargar los perfiles.'),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: provider.initialize,
                      child: const Text('REINTENTAR'),
                    ),
                  ],
                ),
              ),
            );
          }

          final profiles = provider.profiles;

          if (profiles.isEmpty) {
            return const Center(child: Text('No hay perfiles disponibles.'));
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'CONFIGURACIONES DISPONIBLES',
                          style: TextStyle(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text('Gestiona tus configuraciones de partida.'),
                      ],
                    ),
                  ),
                  FilledButton.icon(
                    onPressed: () {
                      _showCreateProfileDialog(context, provider);
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('CREAR PERFIL'),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                '${profiles.length} perfiles disponibles',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              for (final profile in profiles)
                _ProfileCard(
                  profile: profile,
                  isSelected: profile.id == provider.selectedProfileId,
                  onSelect: () => provider.selectProfile(profile.id),
                  onEdit: profile.isOriginal
                      ? null
                      : () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  ProfileEditorScreen(profile: profile),
                            ),
                          );
                        },
                ),
            ],
          );
        },
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  final ConfigurationProfile profile;
  final bool isSelected;
  final VoidCallback onSelect;
  final VoidCallback? onEdit;

  const _ProfileCard({
    required this.profile,
    required this.isSelected,
    required this.onSelect,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: isSelected ? colorScheme.primary.withValues(alpha: 0.08) : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isSelected
              ? colorScheme.primary
              : colorScheme.outline.withValues(alpha: 0.4),
          width: isSelected ? 1.5 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    profile.name,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                _ProfileBadge(
                  text: profile.isOriginal ? 'ORIGINAL' : 'PERSONALIZADO',
                  color: profile.isOriginal
                      ? colorScheme.secondary
                      : colorScheme.primary,
                ),
              ],
            ),
            if (profile.description.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                profile.description,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 16),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: [
                _ProfileDetail(
                  icon: Icons.stars,
                  text: '${profile.defaultPoints} puntos',
                ),
                _ProfileDetail(
                  icon: Icons.groups,
                  text: '${profile.maxCharactersPerTeam} personajes',
                ),
                _ProfileDetail(
                  icon: Icons.person,
                  text: '${profile.characters.length} disponibles',
                ),
                _ProfileDetail(
                  icon: Icons.link,
                  text: '${profile.exclusionGroups.length} grupos',
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                isSelected
                    ? Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.check_circle,
                            color: colorScheme.primary,
                            size: 18,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'SELECCIONADO',
                            style: TextStyle(
                              color: colorScheme.primary,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      )
                    : OutlinedButton(
                        onPressed: onSelect,
                        child: const Text('SELECCIONAR'),
                      ),
                if (onEdit != null)
                  OutlinedButton.icon(
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit_outlined, size: 16),
                    label: const Text('EDITAR'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileBadge extends StatelessWidget {
  final String text;
  final Color color;

  const _ProfileBadge({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        border: Border.all(color: color.withValues(alpha: 0.7)),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class _ProfileDetail extends StatelessWidget {
  final IconData icon;
  final String text;

  const _ProfileDetail({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 5),
        Text(text, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
