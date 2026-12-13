import '../models/character.dart';
import '../models/game_session.dart';
import '../models/player_team.dart';
import 'exclusion_service.dart';
import 'points_service.dart';

class DraftService {
  final PointsService _pointsService;
  final ExclusionService _exclusionService;

  DraftService({
    PointsService? pointsService,
    ExclusionService? exclusionService,
  }) : _pointsService = pointsService ?? PointsService(),
       _exclusionService = exclusionService ?? ExclusionService();

  /// Inicia una partida y establece quién comienza.
  GameSession startGame({
    required GameSession session,
    required String firstPlayerId,
  }) {
    if (session.status != GameStatus.setup) {
      throw StateError('La partida ya ha comenzado.');
    }

    if (firstPlayerId != session.player1.id &&
        firstPlayerId != session.player2.id) {
      throw ArgumentError('El jugador inicial no pertenece a la partida.');
    }

    final startedSession = session.copyWith(
      status: GameStatus.inProgress,
      currentPlayerId: firstPlayerId,
    );

    final normalizedSession = _normalizeSession(startedSession);

    if (isGameFinished(normalizedSession)) {
      return normalizedSession.copyWith(
        status: GameStatus.finished,
        clearCurrentPlayer: true,
      );
    }

    final firstTeam = _getTeam(normalizedSession, firstPlayerId);

    final otherPlayerId = firstPlayerId == session.player1.id
        ? session.player2.id
        : session.player1.id;

    return normalizedSession.copyWith(
      currentPlayerId: firstTeam.isFinished ? otherPlayerId : firstPlayerId,
    );
  }

  /// Selecciona un personaje para el jugador que tiene el turno.
  GameSession selectCharacter({
    required GameSession session,
    required String characterId,
  }) {
    _validateActiveSession(session);

    final currentPlayerId = session.currentPlayerId!;
    final currentTeam = _getTeam(session, currentPlayerId);

    if (currentTeam.isFinished) {
      throw StateError('Este equipo ya ha finalizado.');
    }

    final character = _findCharacter(session.characterPool, characterId);

    if (character == null) {
      throw ArgumentError('El personaje no existe en el catálogo.');
    }

    if (!character.isAvailable) {
      throw StateError('Este personaje no está disponible.');
    }

    if (!_pointsService.hasValidCost(character)) {
      throw StateError('El coste del personaje no es válido.');
    }

    if (!_pointsService.canAfford(currentTeam, character)) {
      throw StateError('No tienes suficientes puntos.');
    }

    if (currentTeam.characters.length >= session.maxCharactersPerTeam) {
      throw StateError('El equipo ya ha alcanzado el límite de personajes.');
    }

    if (!_exclusionService.canSelectCharacter(
      character: character,
      selectedCharacters: session.selectedCharacters,
    )) {
      throw StateError(
        'Este personaje ya ha sido seleccionado o es incompatible.',
      );
    }

    final updatedTeam = currentTeam.copyWith(
      characters: [...currentTeam.characters, character],
    );

    final updatedSession = _replaceTeam(session, updatedTeam);

    return _advanceTurn(updatedSession);
  }

  /// Cancela la selección de un personaje durante la partida.
  ///
  /// El jugador recupera los puntos correspondientes al personaje.
  /// No se modifica el turno ni se reactiva un equipo finalizado.
  GameSession cancelCharacter({
    required GameSession session,
    required String characterId,
  }) {
    _validateActiveSession(session);

    final player1HasCharacter = session.player1.characters.any(
      (character) => character.id == characterId,
    );

    final player2HasCharacter = session.player2.characters.any(
      (character) => character.id == characterId,
    );

    if (!player1HasCharacter && !player2HasCharacter) {
      throw StateError(
        'Este personaje no ha sido seleccionado por ningún jugador.',
      );
    }

    final team = player1HasCharacter ? session.player1 : session.player2;

    final updatedTeam = team.copyWith(
      characters: team.characters
          .where((character) => character.id != characterId)
          .toList(),
    );

    return _replaceTeam(session, updatedTeam);
  }

  /// Permite al jugador actual finalizar voluntariamente su equipo.
  GameSession finishPlayer({required GameSession session}) {
    _validateActiveSession(session);

    final currentPlayerId = session.currentPlayerId!;
    final currentTeam = _getTeam(session, currentPlayerId);

    if (currentTeam.isFinished) {
      throw StateError('Este equipo ya ha finalizado.');
    }

    final finishedTeam = currentTeam.copyWith(isFinished: true);

    final updatedSession = _replaceTeam(session, finishedTeam);

    return _advanceTurn(updatedSession);
  }

  /// Devuelve los personajes que puede seleccionar un jugador.
  List<Character> getEligibleCharacters({
    required GameSession session,
    required String playerId,
  }) {
    final team = _getTeam(session, playerId);

    if (session.status != GameStatus.inProgress ||
        team.isFinished ||
        team.characters.length >= session.maxCharactersPerTeam) {
      return [];
    }

    return session.characterPool.where((character) {
      return character.isAvailable &&
          _pointsService.hasValidCost(character) &&
          _pointsService.canAfford(team, character) &&
          _exclusionService.canSelectCharacter(
            character: character,
            selectedCharacters: session.selectedCharacters,
          );
    }).toList();
  }

  /// Comprueba si un jugador puede continuar seleccionando.
  bool canPlayerContinue({
    required GameSession session,
    required String playerId,
  }) {
    return getEligibleCharacters(
      session: session,
      playerId: playerId,
    ).isNotEmpty;
  }

  /// Comprueba si ambos jugadores han finalizado.
  bool isGameFinished(GameSession session) {
    return session.player1.isFinished && session.player2.isFinished;
  }

  /// Normaliza los equipos y termina automáticamente
  /// aquellos que ya no pueden seleccionar personajes.
  GameSession _normalizeSession(GameSession session) {
    var player1 = session.player1;
    var player2 = session.player2;

    if (!player1.isFinished &&
        !canPlayerContinue(session: session, playerId: player1.id)) {
      player1 = player1.copyWith(isFinished: true);
    }

    if (!player2.isFinished &&
        !canPlayerContinue(session: session, playerId: player2.id)) {
      player2 = player2.copyWith(isFinished: true);
    }

    return session.copyWith(player1: player1, player2: player2);
  }

  /// Actualiza el estado de la partida y determina el siguiente turno.
  GameSession _advanceTurn(GameSession session) {
    var normalizedSession = _normalizeSession(session);

    if (isGameFinished(normalizedSession)) {
      return normalizedSession.copyWith(
        status: GameStatus.finished,
        clearCurrentPlayer: true,
      );
    }

    final currentPlayerId = session.currentPlayerId!;
    final otherPlayerId = currentPlayerId == session.player1.id
        ? session.player2.id
        : session.player1.id;

    final otherTeam = _getTeam(normalizedSession, otherPlayerId);
    final currentTeam = _getTeam(normalizedSession, currentPlayerId);

    final nextPlayerId = !otherTeam.isFinished
        ? otherPlayerId
        : !currentTeam.isFinished
        ? currentPlayerId
        : null;

    return normalizedSession.copyWith(currentPlayerId: nextPlayerId);
  }

  /// Obtiene un equipo a partir de su identificador.
  PlayerTeam _getTeam(GameSession session, String playerId) {
    if (session.player1.id == playerId) {
      return session.player1;
    }

    if (session.player2.id == playerId) {
      return session.player2;
    }

    throw ArgumentError('El jugador no pertenece a esta partida.');
  }

  /// Sustituye un equipo sin modificar la sesión original.
  GameSession _replaceTeam(GameSession session, PlayerTeam updatedTeam) {
    if (updatedTeam.id == session.player1.id) {
      return session.copyWith(player1: updatedTeam);
    }

    if (updatedTeam.id == session.player2.id) {
      return session.copyWith(player2: updatedTeam);
    }

    throw ArgumentError('El equipo no pertenece a esta partida.');
  }

  /// Busca un personaje en el catálogo de la partida.
  Character? _findCharacter(List<Character> characters, String characterId) {
    for (final character in characters) {
      if (character.id == characterId) {
        return character;
      }
    }

    return null;
  }

  /// Comprueba que la partida permite realizar selecciones.
  void _validateActiveSession(GameSession session) {
    if (session.status != GameStatus.inProgress) {
      throw StateError('La partida no está en curso.');
    }

    if (session.currentPlayerId == null) {
      throw StateError('No hay ningún jugador con el turno.');
    }
  }
}
