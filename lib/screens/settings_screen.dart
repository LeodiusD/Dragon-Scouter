import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app/app_theme.dart';
import '../providers/settings_provider.dart';
import '../providers/competition_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _playerAController = TextEditingController();
  final _playerBController = TextEditingController();

  bool _isSavingA = false;
  bool _isSavingB = false;

  @override
  void dispose() {
    _playerAController.dispose();
    _playerBController.dispose();
    super.dispose();
  }

  Future<void> _renamePlayer({
    required String playerId,
    required TextEditingController controller,
    required bool isPlayerA,
  }) async {
    final name = controller.text.trim();

    if (name.isEmpty) {
      _showMessage('El nombre no puede estar vacío.');
      return;
    }

    setState(() {
      if (isPlayerA) {
        _isSavingA = true;
      } else {
        _isSavingB = true;
      }
    });

    try {
      await context.read<CompetitionProvider>().renamePlayer(playerId, name);

      if (!mounted) return;

      controller.text = name;
      _showMessage('Nombre actualizado correctamente.');
    } catch (error) {
      if (!mounted) return;
      _showMessage('No se pudo guardar el nombre: $error');
    } finally {
      if (mounted) {
        setState(() {
          if (isPlayerA) {
            _isSavingA = false;
          } else {
            _isSavingB = false;
          }
        });
      }
    }
  }

  Future<void> _resetScoreboard() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('REINICIAR MARCADOR'),
          content: const Text(
            'Se eliminarán todas las victorias, los empates y el '
            'historial de resultados.\n\n'
            'Los nombres de los jugadores se conservarán.\n\n'
            'Esta acción no se puede deshacer.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('CANCELAR'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.secondary,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('REINICIAR'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    try {
      await context.read<CompetitionProvider>().resetScoreboard();

      if (!mounted) return;

      _showMessage('Marcador reiniciado correctamente.');
    } catch (error) {
      if (!mounted) return;

      _showMessage('No se pudo reiniciar el marcador: $error');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final competition = context.watch<CompetitionProvider>();
    final colors = Theme.of(context).colorScheme;

    if (!competition.isInitialized) {
      return Scaffold(
        appBar: AppBar(title: const Text('Ajustes')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final playerA = competition.playerById('participant_a');
    final playerB = competition.playerById('participant_b');

    return Scaffold(
      appBar: AppBar(title: const Text('Ajustes')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSectionTitle(context, 'APARIENCIA'),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Selecciona el tema de la aplicación.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                  _buildThemeOption(
                    context: context,
                    option: AppThemeOption.dark,
                    title: 'Oscuro',
                    description: 'Interfaz oscura con detalles verdes.',
                    icon: Icons.dark_mode,
                    selected: settings.themeOption == AppThemeOption.dark,
                    onTap: () => settings.setThemeOption(AppThemeOption.dark),
                  ),
                  const SizedBox(height: 8),
                  _buildThemeOption(
                    context: context,
                    option: AppThemeOption.light,
                    title: 'Claro',
                    description: 'Fondos claros y colores naranjas.',
                    icon: Icons.light_mode,
                    selected: settings.themeOption == AppThemeOption.light,
                    onTap: () => settings.setThemeOption(AppThemeOption.light),
                  ),
                  const SizedBox(height: 8),
                  _buildThemeOption(
                    context: context,
                    option: AppThemeOption.classic,
                    title: 'Clásico',
                    description: 'Inspirado en Budokai Tenkaichi 2 Wii.',
                    icon: Icons.videogame_asset,
                    selected: false,
                    enabled: false,
                    trailing: const Text(
                      'PRÓXIMAMENTE',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          _buildSectionTitle(context, 'JUGADORES DE LA COMPETICIÓN'),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildPlayerNameField(
                    title: 'JUGADOR A',
                    name: playerA.name,
                    controller: _playerAController,
                    isSaving: _isSavingA,
                    onSave: () => _renamePlayer(
                      playerId: playerA.id,
                      controller: _playerAController,
                      isPlayerA: true,
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildPlayerNameField(
                    title: 'JUGADOR B',
                    name: playerB.name,
                    controller: _playerBController,
                    isSaving: _isSavingB,
                    onSave: () => _renamePlayer(
                      playerId: playerB.id,
                      controller: _playerBController,
                      isPlayerA: false,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Los cambios no afectan a las victorias ni '
                    'a los resultados anteriores.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          _buildSectionTitle(context, 'MARCADOR DE COMPETICIÓN'),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _buildScoreColumn(
                          name: playerA.name,
                          wins: playerA.wins,
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 65,
                        color: colors.outlineVariant,
                      ),
                      Expanded(
                        child: _buildScoreColumn(
                          name: playerB.name,
                          wins: playerB.wins,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: colors.outlineVariant),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.handshake, color: colors.secondary),
                        const SizedBox(width: 10),
                        const Text('EMPATES'),
                        const SizedBox(width: 12),
                        Text(
                          '${competition.draws}',
                          style: TextStyle(
                            color: colors.secondary,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: colors.secondary,
                        foregroundColor: colors.onSecondary,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: _resetScoreboard,
                      icon: const Icon(Icons.restart_alt),
                      label: const Text(
                        'REINICIAR MARCADOR',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          _buildSectionTitle(context, 'GALERÍA DE PERSONAJES'),

          _buildSliderSetting(
            minValue: 0.15,
            divisions: 27,
            context: context,
            icon: Icons.zoom_in,
            title: 'Zoom inicial',
            description: 'Tamaño inicial de los personajes en la galería.',
            value: settings.galleryZoom,
            onChanged: settings.setGalleryZoom,
          ),

          const SizedBox(height: 16),

          Card(
            child: SwitchListTile(
              secondary: Icon(Icons.visibility, color: colors.primary),
              title: const Text('Ayuda visual de la galería'),
              subtitle: const Text(
                'Muestra los nombres y puntuaciones debajo de los retratos.',
              ),
              value: settings.galleryVisualHelp,
              onChanged: settings.setGalleryVisualHelp,
            ),
          ),

          const SizedBox(height: 16),

          _buildSectionTitle(context, 'PANELES DE JUGADORES'),

          _buildSliderSetting(
            context: context,
            icon: Icons.dashboard_customize,
            title: 'Tamaño inicial de los paneles',
            description: 'Tamaño de los indicadores de los dos equipos.',
            value: settings.teamPanelScale,
            onChanged: settings.setTeamPanelScale,
          ),

          const SizedBox(height: 16),

          Card(
            child: SwitchListTile(
              title: const Text('Ayuda visual de los paneles'),
              subtitle: const Text(
                'Distribuye los datos a un lado y amplía los retratos del equipo.',
              ),
              value: settings.teamPanelVisualHelp,
              onChanged: settings.setTeamPanelVisualHelp,
            ),
          ),

          _buildSectionTitle(context, 'PARTIDA'),

          Card(
            child: SwitchListTile(
              secondary: Icon(Icons.search, color: colors.primary),
              title: const Text('Mostrar buscador en la partida'),
              subtitle: const Text(
                'Permite buscar personajes por su nombre durante el draft.',
              ),
              value: settings.showDraftSearch,
              onChanged: settings.setShowDraftSearch,
            ),
          ),

          const SizedBox(height: 16),

          _buildSectionTitle(context, 'COMPORTAMIENTO'),

          Card(
            child: SwitchListTile(
              secondary: Icon(Icons.help_outline, color: colors.primary),
              title: const Text('Confirmar cancelación'),
              subtitle: const Text(
                'Solicitar confirmación antes de retirar un personaje.',
              ),
              value: settings.confirmCancellation,
              onChanged: settings.setConfirmCancellation,
            ),
          ),

          const SizedBox(height: 24),

          _buildSectionTitle(context, 'RESTABLECER'),

          Card(
            child: ListTile(
              leading: Icon(Icons.restart_alt, color: colors.secondary),
              title: const Text('Restablecer ajustes visuales'),
              subtitle: const Text(
                'Devuelve el zoom y el tamaño de los paneles al 100 %.',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () async {
                await settings.resetVisualSettings();

                if (!context.mounted) return;

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Ajustes visuales restablecidos.'),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 32),

          Center(
            child: Column(
              children: [
                Icon(Icons.radar, size: 36, color: colors.primary),
                const SizedBox(height: 8),
                const Text(
                  'DRAGON SCOUTER',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Herramienta de creación de equipos',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildThemeOption({
    required BuildContext context,
    required AppThemeOption option,
    required String title,
    required String description,
    required IconData icon,
    required bool selected,
    VoidCallback? onTap,
    bool enabled = true,
    Widget? trailing,
  }) {
    final colors = Theme.of(context).colorScheme;

    return Material(
      color: selected
          ? colors.primary.withValues(alpha: 0.10)
          : colors.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: selected ? colors.primary : colors.outlineVariant,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: enabled ? colors.primary : colors.onSurfaceVariant,
                size: 26,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: enabled
                            ? colors.onSurface
                            : colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      description,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: enabled ? null : colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (trailing != null)
                DefaultTextStyle(
                  style: TextStyle(color: colors.onSurfaceVariant),
                  child: trailing,
                )
              else if (selected)
                Icon(Icons.check_circle, color: colors.primary)
              else if (enabled)
                Icon(Icons.circle_outlined, color: colors.outline),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlayerNameField({
    required String title,
    required String name,
    required TextEditingController controller,
    required bool isSaving,
    required VoidCallback onSave,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                decoration: InputDecoration(
                  hintText: name,
                  labelText: 'Nombre del jugador',
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              onPressed: isSaving ? null : onSave,
              icon: isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save),
              tooltip: 'Guardar nombre',
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 8, top: 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildSliderSetting({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String description,
    required double value,
    required ValueChanged<double> onChanged,
    double minValue = 0.65,
    int divisions = 17,
  }) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                Icon(icon, color: colors.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        description,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Text(
                  '${(value * 100).round()}%',
                  style: TextStyle(
                    color: colors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            Slider(
              value: value,
              min: minValue,
              max: 1.50,
              divisions: divisions,
              onChanged: onChanged,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScoreColumn({required String name, required int wins}) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      children: [
        Text(
          name.toUpperCase(),
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: colors.primary,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '$wins',
          style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
        ),
        Text(
          'VICTORIAS',
          style: TextStyle(
            fontSize: 11,
            color: colors.onSurfaceVariant,
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }
}
