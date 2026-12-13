import 'package:flutter/foundation.dart';

import '../models/character.dart';
import '../models/game_session.dart';
import '../services/draft_service.dart';

class DraftProvider extends ChangeNotifier {
  final DraftService _draftService;

  GameSession? _session;
  Object? _error;

  DraftProvider({required this._draftService});

  GameSession? get session => _session;

  Object? get error => _error;

  bool get hasActiveSession {
    return _session?.status == GameStatus.inProgress;
  }

  /// Inicia una partida utilizando la sesión preparada.
  void startGame({
    required GameSession session,
    required String firstPlayerId,
  }) {
    try {
      _error = null;

      _session = _draftService.startGame(
        session: session,
        firstPlayerId: firstPlayerId,
      );

      notifyListeners();
    } catch (error) {
      _error = error;
      notifyListeners();
      rethrow;
    }
  }

  /// Selecciona un personaje para el jugador actual.
  void selectCharacter(String characterId) {
    final currentSession = _session;

    if (currentSession == null) {
      throw StateError('No hay ninguna partida activa.');
    }

    try {
      _error = null;

      _session = _draftService.selectCharacter(
        session: currentSession,
        characterId: characterId,
      );

      notifyListeners();
    } catch (error) {
      _error = error;
      notifyListeners();
      rethrow;
    }
  }

  /// Cancela la selección de un personaje.
  void cancelCharacter(String characterId) {
    final currentSession = _session;

    if (currentSession == null) {
      throw StateError('No hay ninguna partida activa.');
    }

    try {
      _error = null;

      _session = _draftService.cancelCharacter(
        session: currentSession,
        characterId: characterId,
      );

      notifyListeners();
    } catch (error) {
      _error = error;
      notifyListeners();
      rethrow;
    }
  }

  /// Finaliza voluntariamente el turno de un jugador.
  void finishCurrentPlayer() {
    final currentSession = _session;

    if (currentSession == null) {
      throw StateError('No hay ninguna partida activa.');
    }

    try {
      _error = null;

      _session = _draftService.finishPlayer(session: currentSession);

      notifyListeners();
    } catch (error) {
      _error = error;
      notifyListeners();
      rethrow;
    }
  }

  /// Devuelve los personajes que puede seleccionar el jugador actual.
  List<Character> getEligibleCharacters() {
    final currentSession = _session;

    if (currentSession == null) return [];

    final currentPlayerId = currentSession.currentPlayerId;

    if (currentPlayerId == null) return [];

    return _draftService.getEligibleCharacters(
      session: currentSession,
      playerId: currentPlayerId,
    );
  }

  /// Descarta la partida actual.
  void clearSession() {
    _session = null;
    _error = null;
    notifyListeners();
  }
}
