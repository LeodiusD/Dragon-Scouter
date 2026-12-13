import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../models/configuration_profile.dart';
import '../models/game_session.dart';
import '../models/player_team.dart';
import '../providers/competition_provider.dart';
import '../providers/configuration_provider.dart';
import '../providers/draft_provider.dart';
import 'draft_screen.dart';

class GameSetupScreen extends StatefulWidget {
  final String? initialProfileId;
  final int? initialPlayer1Points;
  final int? initialPlayer2Points;
  final int? initialMaxCharacters;
  final String? initialFirstPlayerId;
  final String? initialParticipant1Id;

  const GameSetupScreen({
    super.key,
    this.initialProfileId,
    this.initialPlayer1Points,
    this.initialPlayer2Points,
    this.initialMaxCharacters,
    this.initialFirstPlayerId,
    this.initialParticipant1Id,
  });

  @override
  State<GameSetupScreen> createState() => _GameSetupScreenState();
}

class _GameSetupScreenState extends State<GameSetupScreen> {
  final _player1PointsController = TextEditingController();
  final _player2PointsController = TextEditingController();
  final _maxCharactersController = TextEditingController();

  String? _selectedProfileId;
  String _firstPlayerId = 'player1';
  String _participant1Id = 'participant_a';

  @override
  void initState() {
    super.initState();

    _selectedProfileId = widget.initialProfileId;
    _participant1Id = widget.initialParticipant1Id ?? 'participant_a';
    _firstPlayerId = widget.initialFirstPlayerId ?? 'player1';

    if (widget.initialPlayer1Points != null) {
      _player1PointsController.text = widget.initialPlayer1Points.toString();
    }

    if (widget.initialPlayer2Points != null) {
      _player2PointsController.text = widget.initialPlayer2Points.toString();
    }

    if (widget.initialMaxCharacters != null) {
      _maxCharactersController.text = widget.initialMaxCharacters.toString();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_selectedProfileId != null) return;

    final provider = context.read<ConfigurationProvider>();
    final profile = provider.selectedProfile;

    if (profile != null) {
      _applyProfile(profile);
    }
  }

  void _applyProfile(ConfigurationProfile profile) {
    _selectedProfileId = profile.id;
    _player1PointsController.text = profile.defaultPoints.toString();
    _player2PointsController.text = profile.defaultPoints.toString();
    _maxCharactersController.text = profile.maxCharactersPerTeam.toString();
  }

  void _onProfileChanged(String? profileId) {
    if (profileId == null) return;

    final provider = context.read<ConfigurationProvider>();
    final profile = provider.profiles.firstWhere(
      (profile) => profile.id == profileId,
    );

    setState(() {
      _selectedProfileId = profileId;
      _applyProfile(profile);
    });
  }

  void _onParticipant1Changed(String? participantId) {
    if (participantId == null) return;

    setState(() {
      _participant1Id = participantId;
    });
  }

  int _readNumber(TextEditingController controller, int fallback) {
    return int.tryParse(controller.text) ?? fallback;
  }

  @override
  void dispose() {
    _player1PointsController.dispose();
    _player2PointsController.dispose();
    _maxCharactersController.dispose();
    super.dispose();
  }

  void _startGame(
    ConfigurationProfile profile,
    String participant1Id,
    String participant2Id,
    String participant1Name,
    String participant2Name,
  ) {
    final player1Points = int.tryParse(_player1PointsController.text);

    final player2Points = int.tryParse(_player2PointsController.text);

    final maxCharacters = int.tryParse(_maxCharactersController.text);

    if (player1Points == null ||
        player2Points == null ||
        player1Points <= 0 ||
        player2Points <= 0) {
      _showError('Los presupuestos deben ser mayores que cero.');
      return;
    }

    if (maxCharacters == null || maxCharacters <= 0) {
      _showError('El límite de personajes debe ser mayor que cero.');
      return;
    }

    final session = GameSession(
      id: const Uuid().v4(),
      player1: PlayerTeam(
        id: 'player1',
        name: participant1Name,
        initialPoints: player1Points,
      ),
      player2: PlayerTeam(
        id: 'player2',
        name: participant2Name,
        initialPoints: player2Points,
      ),
      characterPool: profile.characters,
      maxCharactersPerTeam: maxCharacters,
      participant1Id: participant1Id,
      participant2Id: participant2Id,
    );

    try {
      context.read<DraftProvider>().startGame(
        session: session,
        firstPlayerId: _firstPlayerId,
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => DraftScreen(
            newSelectionBuilder: (_) => GameSetupScreen(
              initialProfileId: profile.id,
              initialPlayer1Points: player1Points,
              initialPlayer2Points: player2Points,
              initialMaxCharacters: maxCharacters,
              initialFirstPlayerId: _firstPlayerId,
              initialParticipant1Id: participant1Id,
            ),
          ),
        ),
      );
    } catch (error) {
      _showError('No se pudo iniciar la partida: $error');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final configurationProvider = context.watch<ConfigurationProvider>();
    final competitionProvider = context.watch<CompetitionProvider>();

    if (!competitionProvider.isInitialized) {
      return Scaffold(
        appBar: AppBar(title: const Text('Nueva partida')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final profiles = configurationProvider.profiles;
    final participants = competitionProvider.players;

    if (profiles.isEmpty || participants.length < 2) {
      return Scaffold(
        appBar: AppBar(title: const Text('Nueva partida')),
        body: const Center(
          child: Text('No hay perfiles o participantes disponibles.'),
        ),
      );
    }

    final selectedProfile = profiles.firstWhere(
      (profile) => profile.id == _selectedProfileId,
      orElse: () => profiles.first,
    );

    final participant1 = participants.firstWhere(
      (player) => player.id == _participant1Id,
      orElse: () => participants.first,
    );

    final participant2 = participants.firstWhere(
      (player) => player.id != participant1.id,
    );

    if (_participant1Id != participant1.id) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        setState(() {
          _participant1Id = participant1.id;
        });
      });
    }

    final player1Name = participant1.name;
    final player2Name = participant2.name;

    final firstPlayerName = _firstPlayerId == 'player1'
        ? player1Name
        : player2Name;

    return Scaffold(
      appBar: AppBar(title: const Text('Nueva partida')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 850),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'CONFIGURACIÓN DE PARTIDA',
                    style: theme.textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Prepara las reglas y los participantes '
                    'de la batalla.',
                  ),
                  const SizedBox(height: 32),

                  _buildSectionTitle(context, '01 / PERFIL DE CONFIGURACIÓN'),
                  const SizedBox(height: 12),

                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          DropdownButtonFormField<String>(
                            initialValue: selectedProfile.id,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: 'Perfil',
                              border: OutlineInputBorder(),
                            ),
                            items: profiles.map((profile) {
                              return DropdownMenuItem<String>(
                                value: profile.id,
                                child: Text(profile.name),
                              );
                            }).toList(),
                            onChanged: _onProfileChanged,
                          ),
                          const SizedBox(height: 12),
                          Text(selectedProfile.description),
                          const SizedBox(height: 8),
                          Text(
                            '${selectedProfile.characters.length} '
                            'personajes disponibles',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 32),

                  _buildSectionTitle(context, '02 / PARTICIPANTES Y EQUIPOS'),
                  const SizedBox(height: 12),

                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            '¿QUIÉN CONTROLA EL EQUIPO 1?',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 16),
                          DropdownButtonFormField<String>(
                            initialValue: participant1.id,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: 'Participante del Equipo 1',
                              border: OutlineInputBorder(),
                            ),
                            items: participants.map((player) {
                              return DropdownMenuItem<String>(
                                value: player.id,
                                child: Text(player.name),
                              );
                            }).toList(),
                            onChanged: _onParticipant1Changed,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            '$player2Name controlará automáticamente '
                            'el Equipo 2.',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  LayoutBuilder(
                    builder: (context, constraints) {
                      final horizontal = constraints.maxWidth >= 600;

                      final team1 = _buildPlayerCard(
                        context,
                        title: 'EQUIPO 1',
                        participantName: player1Name,
                        pointsController: _player1PointsController,
                      );

                      final team2 = _buildPlayerCard(
                        context,
                        title: 'EQUIPO 2',
                        participantName: player2Name,
                        pointsController: _player2PointsController,
                      );

                      if (horizontal) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: team1),
                            const SizedBox(width: 16),
                            Expanded(child: team2),
                          ],
                        );
                      }

                      return Column(
                        children: [team1, const SizedBox(height: 16), team2],
                      );
                    },
                  ),

                  const SizedBox(height: 32),

                  _buildSectionTitle(context, '03 / REGLAS DE LA PARTIDA'),
                  const SizedBox(height: 12),

                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextFormField(
                            controller: _maxCharactersController,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            decoration: const InputDecoration(
                              labelText: 'Máximo de personajes por equipo',
                              border: OutlineInputBorder(),
                            ),
                          ),
                          const SizedBox(height: 20),
                          DropdownButtonFormField<String>(
                            initialValue: _firstPlayerId,
                            decoration: const InputDecoration(
                              labelText: 'Participante que comienza',
                              border: OutlineInputBorder(),
                            ),
                            items: [
                              DropdownMenuItem(
                                value: 'player1',
                                child: Text(player1Name),
                              ),
                              DropdownMenuItem(
                                value: 'player2',
                                child: Text(player2Name),
                              ),
                            ],
                            onChanged: (value) {
                              if (value == null) return;

                              setState(() {
                                _firstPlayerId = value;
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 32),

                  _buildSectionTitle(context, '04 / RESUMEN'),
                  const SizedBox(height: 12),

                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _summaryRow('Perfil', selectedProfile.name),
                          _summaryRow('Equipo 1', player1Name),
                          _summaryRow(
                            'Presupuesto Equipo 1',
                            _readNumber(
                              _player1PointsController,
                              selectedProfile.defaultPoints,
                            ).toString(),
                          ),
                          _summaryRow('Equipo 2', player2Name),
                          _summaryRow(
                            'Presupuesto Equipo 2',
                            _readNumber(
                              _player2PointsController,
                              selectedProfile.defaultPoints,
                            ).toString(),
                          ),
                          _summaryRow(
                            'Personajes por equipo',
                            _maxCharactersController.text,
                          ),
                          _summaryRow('Comienza', firstPlayerName),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 32),

                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: FilledButton.icon(
                      onPressed: () => _startGame(
                        selectedProfile,
                        participant1.id,
                        participant2.id,
                        player1Name,
                        player2Name,
                      ),
                      icon: const Icon(Icons.play_arrow),
                      label: const Text(
                        'INICIAR PARTIDA',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPlayerCard(
    BuildContext context, {
    required String title,
    required String participantName,
    required TextEditingController pointsController,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.titleLarge),
            const SizedBox(height: 12),
            Text(
              participantName,
              style: theme.textTheme.titleMedium?.copyWith(
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: pointsController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Presupuesto de puntos',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    final theme = Theme.of(context);

    return Text(
      title,
      style: theme.textTheme.titleLarge?.copyWith(
        color: theme.colorScheme.primary,
        letterSpacing: 1.2,
      ),
    );
  }

  Widget _summaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(label)),
          const SizedBox(width: 12),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
