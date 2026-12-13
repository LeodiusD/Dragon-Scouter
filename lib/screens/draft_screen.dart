import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter/gestures.dart';

import '../providers/competition_provider.dart';
import '../providers/settings_provider.dart';
import '../models/character.dart';
import '../models/game_session.dart';
import '../models/player_team.dart';
import '../providers/draft_provider.dart';
import '../models/competition_player.dart';
import '../models/competition_result.dart';

enum CharacterSelectionStatus {
  available,
  selected,
  incompatible,
  unaffordable,
  unavailable,
}

class DraftScreen extends StatefulWidget {
  final WidgetBuilder? newSelectionBuilder;
  const DraftScreen({super.key, this.newSelectionBuilder});

  @override
  State<DraftScreen> createState() => _DraftScreenState();
}

class _DraftScreenState extends State<DraftScreen> {
  late final TextEditingController _searchController;
  bool _wasSearchEnabled = true;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _confirmCancelCharacter(Character character) async {
    final settings = context.read<SettingsProvider>();

    if (!settings.confirmCancellation) {
      _cancelCharacter(character);
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('CANCELAR SELECCIÓN'),
          content: Text(
            '¿Quieres retirar a ${character.name} de tu equipo?\n\n'
            'Recuperarás sus ${character.points} puntos.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('VOLVER'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('CANCELAR PERSONAJE'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    _cancelCharacter(character);
  }

  void _cancelCharacter(Character character) {
    try {
      context.read<DraftProvider>().cancelCharacter(character.id);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${character.name} retirado. '
            'Has recuperado ${character.points} puntos.',
          ),
        ),
      );
    } catch (error) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  Future<bool> _confirmGameAction({
    required String title,
    required String message,
    required String confirmLabel,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('VOLVER'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.secondary,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(confirmLabel),
            ),
          ],
        );
      },
    );

    return confirmed == true;
  }

  Future<void> _restartGame() async {
    if (widget.newSelectionBuilder == null) return;

    final confirmed = await _confirmGameAction(
      title: 'REINICIAR PARTIDA',
      message:
          'Se perderán todas las selecciones realizadas y se comenzará '
          'una nueva partida con los mismos ajustes.\n\n'
          'Esta acción no modificará el marcador.',
      confirmLabel: 'REINICIAR',
    );

    if (!confirmed || !mounted) return;

    final selectionBuilder = widget.newSelectionBuilder!;

    context.read<DraftProvider>().clearSession();

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: selectionBuilder),
    );
  }

  Future<void> _abandonGame() async {
    final confirmed = await _confirmGameAction(
      title: 'ABANDONAR PARTIDA',
      message:
          'Se perderán todas las selecciones realizadas y volverás '
          'al menú principal.\n\n'
          'Esta acción no modificará el marcador.',
      confirmLabel: 'ABANDONAR',
    );

    if (!confirmed || !mounted) return;

    context.read<DraftProvider>().clearSession();

    Navigator.popUntil(context, (route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DraftProvider>();
    final settings = context.watch<SettingsProvider>();

    final zoom = settings.galleryZoom;
    final teamPanelScale = settings.teamPanelScale;
    final galleryVisualHelp = settings.galleryVisualHelp;
    final session = provider.session;

    final showDraftSearch = settings.showDraftSearch;
    final colorScheme = Theme.of(context).colorScheme;

    if (!showDraftSearch && _wasSearchEnabled) {
      _wasSearchEnabled = false;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _searchController.clear();
        }
      });
    } else if (showDraftSearch) {
      _wasSearchEnabled = true;
    }

    if (session == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Partida')),
        body: const Center(child: Text('No hay ninguna partida activa.')),
      );
    }

    if (session.isFinished) {
      return _buildFinishedScreen(session);
    }

    final currentPlayerId = session.currentPlayerId;

    if (currentPlayerId == null) {
      return const Scaffold(
        body: Center(child: Text('No hay ningún jugador activo.')),
      );
    }

    final currentTeam = currentPlayerId == session.player1.id
        ? session.player1
        : session.player2;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 44 * teamPanelScale,
        leadingWidth: 40 * teamPanelScale,
        titleSpacing: 4 * teamPanelScale,
        iconTheme: IconThemeData(size: 20 * teamPanelScale),
        title: Text(
          'SELECCIÓN DE EQUIPOS',
          style: TextStyle(
            fontSize: 15 * teamPanelScale,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Gestionar partida',
            icon: const Icon(Icons.more_vert),
            onSelected: (value) {
              switch (value) {
                case 'restart':
                  _restartGame();
                  break;
                case 'abandon':
                  _abandonGame();
                  break;
              }
            },
            itemBuilder: (context) => [
              if (widget.newSelectionBuilder != null)
                const PopupMenuItem<String>(
                  value: 'restart',
                  child: Row(
                    children: [
                      Icon(Icons.refresh),
                      SizedBox(width: 12),
                      Text('Reiniciar partida'),
                    ],
                  ),
                ),
              const PopupMenuItem<String>(
                value: 'abandon',
                child: Row(
                  children: [
                    Icon(Icons.exit_to_app),
                    SizedBox(width: 12),
                    Text('Abandonar partida'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),

      body: SafeArea(
        child: Column(
          children: [
            _buildPlayerInformation(
              context,
              session,
              currentTeam,
              teamPanelScale,
              settings,
            ),

            const Divider(),

            if (showDraftSearch)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Buscar personaje...',
                    prefixIcon: Icon(Icons.search, color: colorScheme.primary),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            tooltip: 'Borrar búsqueda',
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              _searchController.clear();
                              setState(() {});
                            },
                          )
                        : null,
                    border: const OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
              ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'PERSONAJES DISPONIBLES',
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(color: colorScheme.primary),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Alejar',
                    onPressed: zoom > 0.15
                        ? () {
                            settings.setGalleryZoom(
                              (zoom - 0.15).clamp(0.15, 1.50),
                            );
                          }
                        : null,
                    icon: const Icon(Icons.remove),
                  ),
                  GestureDetector(
                    onTap: () {
                      settings.setGalleryZoom(1.0);
                    },
                    child: Text(
                      '${(zoom * 100).round()}%',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.primary,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Acercar',
                    onPressed: zoom < 1.50
                        ? () {
                            settings.setGalleryZoom(
                              (zoom + 0.15).clamp(0.15, 1.50),
                            );
                          }
                        : null,
                    icon: const Icon(Icons.add),
                  ),
                  Text(
                    '${currentTeam.characters.length}'
                    '/${session.maxCharactersPerTeam}',
                  ),
                ],
              ),
            ),

            Expanded(
              child: session.characterPool.isEmpty
                  ? const Center(
                      child: Text('No hay personajes en el catálogo.'),
                    )
                  : _buildCharacterGallery(
                      context,
                      session,
                      currentTeam,
                      zoom,
                      galleryVisualHelp,
                      _searchController.text,
                    ),
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton.icon(
                  onPressed: () {
                    try {
                      context.read<DraftProvider>().finishCurrentPlayer();
                    } catch (error) {
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text(error.toString())));
                    }
                  },
                  icon: const Icon(Icons.flag),
                  label: const Text('FINALIZAR MI EQUIPO'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCharacterGallery(
    BuildContext context,
    GameSession session,
    PlayerTeam currentTeam,
    double zoom,
    bool galleryVisualHelp,
    String searchQuery,
  ) {
    final normalizedQuery = searchQuery.trim().toLowerCase();

    final characters = session.characterPool.where((character) {
      return character.name.toLowerCase().contains(normalizedQuery);
    }).toList();

    if (characters.isEmpty) {
      return const Center(child: Text('No se han encontrado personajes.'));
    }

    final pointValues =
        characters.map((character) => character.points).toSet().toList()
          ..sort((a, b) => b.compareTo(a));

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: pointValues.length,
      itemBuilder: (context, index) {
        final points = pointValues[index];

        final charactersInRow = characters
            .where((character) => character.points == points)
            .toList();

        return _CharacterCostRow(
          key: ValueKey(points),
          points: points,
          zoom: zoom,
          galleryVisualHelp: galleryVisualHelp,
          characters: charactersInRow,
          getCharacterStatus: (character) =>
              _getCharacterStatus(character, session, currentTeam),
          onCharacterSelected: (character) {
            final status = _getCharacterStatus(character, session, currentTeam);

            if (status != CharacterSelectionStatus.available) {
              return;
            }

            try {
              context.read<DraftProvider>().selectCharacter(character.id);
            } catch (error) {
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(error.toString())));
            }
          },
        );
      },
    );
  }

  CharacterSelectionStatus _getCharacterStatus(
    Character character,
    GameSession session,
    PlayerTeam currentTeam,
  ) {
    // Personajes ya seleccionados por cualquiera de los jugadores.
    final isSelected = session.selectedCharacters.any(
      (selected) => selected.id == character.id,
    );

    if (isSelected) {
      return CharacterSelectionStatus.selected;
    }

    // Personajes deshabilitados en el perfil.
    if (!character.isAvailable) {
      return CharacterSelectionStatus.unavailable;
    }

    // Comprobar incompatibilidades con ambos equipos.
    final isIncompatible = session.selectedCharacters.any((selected) {
      return character.exclusionGroupIds
          .intersection(selected.exclusionGroupIds)
          .isNotEmpty;
    });

    if (isIncompatible) {
      return CharacterSelectionStatus.incompatible;
    }

    // Comprobar si el jugador activo puede pagar el personaje.
    if (character.points > currentTeam.remainingPoints) {
      return CharacterSelectionStatus.unaffordable;
    }

    return CharacterSelectionStatus.available;
  }

  Widget _buildPlayerInformation(
    BuildContext context,
    GameSession session,
    PlayerTeam currentTeam,
    double teamPanelScale,
    SettingsProvider settings,
  ) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.all(8),
      child: Column(
        children: [
          Text(
            'TURNO DE ${currentTeam.name.toUpperCase()}',
            style: TextStyle(
              color: colorScheme.primary,
              fontSize: 16 * teamPanelScale,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 6 * teamPanelScale),
          const SizedBox(height: 6),

          Row(
            children: [
              Expanded(
                child: _buildTeamInfo(
                  session.player1,
                  session.maxCharactersPerTeam,
                  panelScale: teamPanelScale,
                  onCharacterCancel: _confirmCancelCharacter,
                  horizontalLayout: settings.teamPanelVisualHelp,
                  dataOnLeft: true,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildTeamInfo(
                  session.player2,
                  session.maxCharactersPerTeam,
                  panelScale: teamPanelScale,
                  onCharacterCancel: _confirmCancelCharacter,
                  horizontalLayout: settings.teamPanelVisualHelp,
                  dataOnLeft: false,
                ),
              ),
            ],
          ),

          const SizedBox(height: 4),

          Row(
            children: [
              Icon(
                Icons.dashboard_customize,
                color: colorScheme.onSurfaceVariant,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(
                'TAMAÑO DEL PANEL',
                style: TextStyle(
                  color: colorScheme.onSurfaceVariant,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Expanded(
                child: Slider(
                  value: teamPanelScale,
                  min: 0.65,
                  max: 1.50,
                  divisions: 17,
                  label: '${(teamPanelScale * 100).round()}%',
                  onChanged: settings.setTeamPanelScale,
                ),
              ),
              SizedBox(
                width: 42,
                child: Text(
                  '${(teamPanelScale * 100).round()}%',
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTeamInfo(
    PlayerTeam team,
    int maxCharacters, {
    double panelScale = 1.0,
    ValueChanged<Character>? onCharacterCancel,
    bool horizontalLayout = false,
    bool dataOnLeft = true,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    if (horizontalLayout) {
      return _buildHorizontalTeamInfo(
        team,
        maxCharacters,
        panelScale: panelScale,
        onCharacterCancel: onCharacterCancel,
        dataOnLeft: dataOnLeft,
      );
    }

    return Card(
      child: Padding(
        padding: EdgeInsets.all(8 * panelScale),
        child: Column(
          children: [
            Text(
              team.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 4 * panelScale),

            Text(
              '${team.remainingPoints} PTS',
              style: TextStyle(
                color: colorScheme.primary,
                fontSize: 18 * panelScale,
                fontWeight: FontWeight.bold,
              ),
            ),

            Text(
              '${team.characters.length} personajes',
              style: TextStyle(fontSize: 12 * panelScale),
            ),

            SizedBox(height: 6 * panelScale),

            Row(
              children: List.generate(maxCharacters, (index) {
                final hasCharacter = index < team.characters.length;

                final character = hasCharacter ? team.characters[index] : null;

                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Tooltip(
                      message: character == null
                          ? 'Espacio vacío'
                          : onCharacterCancel != null
                          ? '${character.name}\nPulsa para cancelar'
                          : character.name,
                      child: InkWell(
                        onTap: character != null && onCharacterCancel != null
                            ? () => onCharacterCancel(character)
                            : null,
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          height: 56 * panelScale,
                          decoration: BoxDecoration(
                            color: colorScheme.surface,
                            border: Border.all(
                              color: hasCharacter
                                  ? colorScheme.primary
                                  : colorScheme.outline,
                            ),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          alignment: Alignment.center,
                          child: character != null
                              ? Padding(
                                  padding: const EdgeInsets.all(3),
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      Image.asset(
                                        character.imagePath,
                                        fit: BoxFit.contain,
                                        errorBuilder: (_, _, _) {
                                          return Icon(
                                            Icons.person,
                                            color: colorScheme.onSurfaceVariant,
                                          );
                                        },
                                      ),
                                      if (onCharacterCancel != null)
                                        Align(
                                          alignment: Alignment.topRight,
                                          child: Icon(
                                            Icons.cancel,
                                            size: 15,
                                            color: colorScheme.secondary,
                                          ),
                                        ),
                                    ],
                                  ),
                                )
                              : Icon(
                                  Icons.add,
                                  color: colorScheme.onSurfaceVariant,
                                  size: 20,
                                ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),

            if (team.isFinished)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'FINALIZADO',
                  style: TextStyle(color: colorScheme.secondary),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildHorizontalTeamInfo(
    PlayerTeam team,
    int maxCharacters, {
    required double panelScale,
    required bool dataOnLeft,
    ValueChanged<Character>? onCharacterCancel,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final dataPanel = SizedBox(
      width: 100 * panelScale,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            team.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13 * panelScale,
            ),
          ),
          SizedBox(height: 4 * panelScale),
          Text(
            '${team.remainingPoints} PTS',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colorScheme.primary,
              fontSize: 17 * panelScale,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            '${team.characters.length}/$maxCharacters',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colorScheme.onSurfaceVariant,
              fontSize: 11 * panelScale,
            ),
          ),
          if (team.isFinished)
            Padding(
              padding: EdgeInsets.only(top: 4 * panelScale),
              child: Text(
                'FINALIZADO',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: colorScheme.secondary,
                  fontSize: 10 * panelScale,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
    );

    final characterSlots = Expanded(
      child: Row(
        children: List.generate(maxCharacters, (visualIndex) {
          // El jugador 1 rellena desde la izquierda.
          // El jugador 2 rellena desde la derecha.
          final characterIndex = dataOnLeft
              ? visualIndex
              : maxCharacters - 1 - visualIndex;

          final hasCharacter = characterIndex < team.characters.length;

          final character = hasCharacter
              ? team.characters[characterIndex]
              : null;

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Tooltip(
                message: character == null
                    ? 'Espacio vacío'
                    : onCharacterCancel != null
                    ? '${character.name}\nPulsa para cancelar'
                    : character.name,
                child: InkWell(
                  onTap: character != null && onCharacterCancel != null
                      ? () => onCharacterCancel(character)
                      : null,
                  borderRadius: BorderRadius.circular(6),
                  child: Container(
                    height: 66 * panelScale,
                    decoration: BoxDecoration(
                      color: colorScheme.surface,
                      border: Border.all(
                        color: hasCharacter
                            ? colorScheme.primary
                            : colorScheme.outline,
                      ),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    alignment: Alignment.center,
                    child: character != null
                        ? Padding(
                            padding: const EdgeInsets.all(3),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                Image.asset(
                                  character.imagePath,
                                  fit: BoxFit.contain,
                                  errorBuilder: (_, _, _) {
                                    return Icon(
                                      Icons.person,
                                      color: colorScheme.onSurfaceVariant,
                                    );
                                  },
                                ),
                                if (onCharacterCancel != null)
                                  Align(
                                    alignment: Alignment.topRight,
                                    child: Icon(
                                      Icons.cancel,
                                      size: 15,
                                      color: colorScheme.secondary,
                                    ),
                                  ),
                              ],
                            ),
                          )
                        : Icon(
                            Icons.add,
                            color: colorScheme.onSurfaceVariant,
                            size: 20,
                          ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );

    return Card(
      child: Padding(
        padding: EdgeInsets.all(6 * panelScale),
        child: Row(
          children: dataOnLeft
              ? [dataPanel, SizedBox(width: 4 * panelScale), characterSlots]
              : [characterSlots, SizedBox(width: 4 * panelScale), dataPanel],
        ),
      ),
    );
  }

  Future<void> _recordCompetitionResult({
    required String sessionId,
    required String? winnerParticipantId,
  }) async {
    try {
      final competition = context.read<CompetitionProvider>();

      final recorded = await competition.recordResult(
        sessionId: sessionId,
        winnerParticipantId: winnerParticipantId,
      );

      if (!mounted) return;

      if (!recorded) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('El resultado de esta partida ya está registrado.'),
          ),
        );
      }
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo registrar el resultado: $error')),
      );
    }
  }

  Widget _buildFinishedScreen(GameSession session) {
    final competition = context.watch<CompetitionProvider>();
    final colorScheme = Theme.of(context).colorScheme;
    final participant1 = competition.playerById(session.participant1Id);
    final participant2 = competition.playerById(session.participant2Id);

    CompetitionResult? recordedResult;

    for (final result in competition.results) {
      if (result.sessionId == session.id) {
        recordedResult = result;
        break;
      }
    }

    CompetitionPlayer? winner;

    if (recordedResult != null && recordedResult.winnerParticipantId != null) {
      winner = competition.playerById(recordedResult.winnerParticipantId!);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('PARTIDA FINALIZADA')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 650),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.emoji_events,
                  size: 72,
                  color: colorScheme.secondary,
                ),
                const SizedBox(height: 24),

                Text(
                  '¡EQUIPOS COMPLETADOS!',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.primary,
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 32),

                Text(
                  'EQUIPO 1 · ${participant1.name}',
                  style: TextStyle(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                _buildTeamInfo(session.player1, session.maxCharactersPerTeam),

                const SizedBox(height: 12),

                Text(
                  'EQUIPO 2 · ${participant2.name}',
                  style: TextStyle(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                _buildTeamInfo(session.player2, session.maxCharactersPerTeam),

                const SizedBox(height: 24),

                // MARCADOR ACUMULADO
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Text(
                          'MARCADOR DE COMPETICIÓN',
                          style: TextStyle(
                            color: colorScheme.secondary,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 16),

                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                children: [
                                  Text(
                                    participant1.name,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    '${participant1.wins}',
                                    style: TextStyle(
                                      color: colorScheme.primary,
                                      fontSize: 30,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const Text('VICTORIAS'),
                                ],
                              ),
                            ),

                            Text(
                              'VS',
                              style: TextStyle(
                                color: colorScheme.secondary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            Expanded(
                              child: Column(
                                children: [
                                  Text(
                                    participant2.name,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    '${participant2.wins}',
                                    style: TextStyle(
                                      color: colorScheme.primary,
                                      fontSize: 30,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const Text('VICTORIAS'),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const Divider(height: 28),

                        Text(
                          'EMPATES: ${competition.draws}',
                          style: TextStyle(
                            color: colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // RESULTADO DE ESTA PARTIDA
                if (recordedResult != null) ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Icon(
                            Icons.check_circle,
                            color: colorScheme.primary,
                            size: 36,
                          ),
                          const SizedBox(height: 12),

                          Text(
                            recordedResult.isDraw
                                ? 'PARTIDA REGISTRADA: EMPATE'
                                : 'GANADOR: ${winner!.name.toUpperCase()}',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: colorScheme.secondary,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'El resultado ya está guardado.',
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                ] else ...[
                  Text(
                    '¿QUIÉN HA GANADO?',
                    style: TextStyle(
                      color: colorScheme.secondary,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),

                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton.icon(
                      onPressed: () => _recordCompetitionResult(
                        sessionId: session.id,
                        winnerParticipantId: session.participant1Id,
                      ),
                      icon: const Icon(Icons.emoji_events),
                      label: Text(
                        'VICTORIA DE ${participant1.name.toUpperCase()}',
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton.icon(
                      onPressed: () => _recordCompetitionResult(
                        sessionId: session.id,
                        winnerParticipantId: session.participant2Id,
                      ),
                      icon: const Icon(Icons.emoji_events),
                      label: Text(
                        'VICTORIA DE ${participant2.name.toUpperCase()}',
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: OutlinedButton.icon(
                      onPressed: () => _recordCompetitionResult(
                        sessionId: session.id,
                        winnerParticipantId: null,
                      ),
                      icon: const Icon(Icons.handshake),
                      label: const Text('EMPATE'),
                    ),
                  ),
                ],

                const SizedBox(height: 32),

                if (widget.newSelectionBuilder != null)
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton.icon(
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: widget.newSelectionBuilder!,
                          ),
                        );
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('MISMOS AJUSTES'),
                    ),
                  ),

                const SizedBox(height: 12),

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.popUntil(context, (route) => route.isFirst);
                    },
                    icon: const Icon(Icons.home),
                    label: const Text('VOLVER AL MENÚ'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CharacterCard extends StatelessWidget {
  final Character character;
  final CharacterSelectionStatus status;
  final VoidCallback onTap;
  final bool galleryVisualHelp;

  const _CharacterCard({
    required this.character,
    required this.status,
    required this.onTap,
    required this.galleryVisualHelp,
  });

  bool get _isAvailable => status == CharacterSelectionStatus.available;

  String get _statusLabel {
    switch (status) {
      case CharacterSelectionStatus.available:
        return 'DISPONIBLE';
      case CharacterSelectionStatus.selected:
        return 'SELECCIONADO';
      case CharacterSelectionStatus.incompatible:
        return 'INCOMPATIBLE';
      case CharacterSelectionStatus.unaffordable:
        return 'COSTE EXCESIVO';
      case CharacterSelectionStatus.unavailable:
        return 'DESHABILITADO';
    }
  }

  IconData get _statusIcon {
    switch (status) {
      case CharacterSelectionStatus.available:
        return Icons.check_circle;
      case CharacterSelectionStatus.selected:
        return Icons.lock;
      case CharacterSelectionStatus.incompatible:
        return Icons.block;
      case CharacterSelectionStatus.unaffordable:
        return Icons.money_off;
      case CharacterSelectionStatus.unavailable:
        return Icons.visibility_off;
    }
  }

  Color _statusColor(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    switch (status) {
      case CharacterSelectionStatus.available:
        return colorScheme.primary;
      case CharacterSelectionStatus.selected:
        return colorScheme.onSurfaceVariant;
      case CharacterSelectionStatus.incompatible:
        return colorScheme.secondary;
      case CharacterSelectionStatus.unaffordable:
        return colorScheme.tertiary;
      case CharacterSelectionStatus.unavailable:
        return colorScheme.onSurfaceVariant;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isAvailable = _isAvailable;
    final statusColor = _statusColor(context);

    return Card(
      margin: EdgeInsets.zero,
      elevation: galleryVisualHelp ? null : 0,
      color: galleryVisualHelp ? colorScheme.surface : Colors.transparent,
      shape: galleryVisualHelp
          ? null
          : const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: isAvailable ? onTap : null,
        child: Column(
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Padding(
                    padding: EdgeInsets.all(galleryVisualHelp ? 4 : 0),
                    child: ColorFiltered(
                      colorFilter: isAvailable
                          ? const ColorFilter.mode(
                              Colors.transparent,
                              BlendMode.dst,
                            )
                          : ColorFilter.mode(
                              Colors.black.withValues(alpha: 0.65),
                              BlendMode.darken,
                            ),
                      child: Image.asset(
                        character.imagePath,
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) {
                          return const Icon(Icons.person, size: 48);
                        },
                      ),
                    ),
                  ),
                  if (!isAvailable)
                    Container(
                      color: Colors.black.withValues(alpha: 0.20),
                      alignment: Alignment.center,
                      child: Icon(_statusIcon, color: statusColor, size: 32),
                    ),
                ],
              ),
            ),

            if (galleryVisualHelp) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  character.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: isAvailable
                        ? colorScheme.onSurface
                        : colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
                child: Text(
                  isAvailable ? '${character.points} PTS' : _statusLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CharacterCostRow extends StatelessWidget {
  final int points;
  final List<Character> characters;
  final ValueChanged<Character> onCharacterSelected;
  final CharacterSelectionStatus Function(Character character)
  getCharacterStatus;
  final double zoom;
  final bool galleryVisualHelp;

  const _CharacterCostRow({
    super.key,
    required this.points,
    required this.characters,
    required this.onCharacterSelected,
    required this.getCharacterStatus,
    required this.zoom,
    required this.galleryVisualHelp,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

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
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: colorScheme.secondary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(height: 1, color: colorScheme.outline),
                ),
                const SizedBox(width: 12),
                Text(
                  '${characters.length}',
                  style: TextStyle(color: colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ),

          SizedBox(
            height: 190 * zoom,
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
                physics: const ClampingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: characters.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, index) {
                  final character = characters[index];
                  final status = getCharacterStatus(character);

                  return SizedBox(
                    width: 116 * zoom,
                    child: _CharacterCard(
                      character: character,
                      status: status,
                      galleryVisualHelp: galleryVisualHelp,
                      onTap: () {
                        onCharacterSelected(character);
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
