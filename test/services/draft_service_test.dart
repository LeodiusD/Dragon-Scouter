
import 'package:flutter_test/flutter_test.dart';

import 'package:dragon_scouter/models/character.dart';
import 'package:dragon_scouter/models/game_session.dart';
import 'package:dragon_scouter/models/player_team.dart';
import 'package:dragon_scouter/services/draft_service.dart';

void main() {
  late DraftService draftService;

  late Character goku;
  late Character vegeta;
  late Character gokuSsj;
  late Character piccolo;

  setUp(() {
    draftService = DraftService();

    goku = const Character(
      id: 'goku',
      name: 'Goku',
      imagePath: '',
      points: 10,
      exclusionGroupIds: {'goku_transformations'},
    );

    vegeta = const Character(
      id: 'vegeta',
      name: 'Vegeta',
      imagePath: '',
      points: 8,
    );

    gokuSsj = const Character(
      id: 'goku_ssj',
      name: 'Goku SSJ',
      imagePath: '',
      points: 12,
      exclusionGroupIds: {'goku_transformations'},
    );

    piccolo = const Character(
      id: 'piccolo',
      name: 'Piccolo',
      imagePath: '',
      points: 7,
    );
  });

  GameSession createSession({
    int player1Points = 31,
    int player2Points = 31,
    List<Character>? characters,
  }) {
    return GameSession(
      id: 'test_session',
      player1: PlayerTeam(
        id: 'player1',
        name: 'Jugador 1',
        initialPoints: player1Points,
      ),
      player2: PlayerTeam(
        id: 'player2',
        name: 'Jugador 2',
        initialPoints: player2Points,
      ),
      characterPool: characters ?? [goku, vegeta, gokuSsj],
    );
  }

  group('DraftService', () {
    test('Los jugadores alternan correctamente sus turnos', () {
      final session = draftService.startGame(
        session: createSession(characters: [goku, vegeta, gokuSsj, piccolo]),
        firstPlayerId: 'player1',
      );

      expect(session.currentPlayerId, 'player1');

      final afterFirstSelection = draftService.selectCharacter(
        session: session,
        characterId: 'goku',
      );

      expect(afterFirstSelection.currentPlayerId, 'player2');

      final afterSecondSelection = draftService.selectCharacter(
        session: afterFirstSelection,
        characterId: 'vegeta',
      );

      expect(afterSecondSelection.currentPlayerId, 'player1');
    });

    test('Un personaje seleccionado no puede elegirse otra vez', () {
      final session = draftService.startGame(
        session: createSession(),
        firstPlayerId: 'player1',
      );

      final updatedSession = draftService.selectCharacter(
        session: session,
        characterId: 'goku',
      );

      expect(
        () => draftService.selectCharacter(
          session: updatedSession,
          characterId: 'goku',
        ),
        throwsA(isA<StateError>()),
      );
    });

    test('Los personajes incompatibles quedan bloqueados', () {
      final session = draftService.startGame(
        session: createSession(),
        firstPlayerId: 'player1',
      );

      final updatedSession = draftService.selectCharacter(
        session: session,
        characterId: 'goku',
      );

      final eligibleCharacters = draftService.getEligibleCharacters(
        session: updatedSession,
        playerId: 'player2',
      );

      expect(
        eligibleCharacters.any((character) => character.id == 'goku_ssj'),
        isFalse,
      );

      expect(
        eligibleCharacters.any((character) => character.id == 'vegeta'),
        isTrue,
      );
    });

    test('Si un jugador termina, el otro continúa', () {
      final session = draftService.startGame(
        session: createSession(),
        firstPlayerId: 'player1',
      );

      final updatedSession = draftService.finishPlayer(session: session);

      expect(updatedSession.player1.isFinished, isTrue);
      expect(updatedSession.player2.isFinished, isFalse);
      expect(updatedSession.currentPlayerId, 'player2');
      expect(updatedSession.status, GameStatus.inProgress);
    });

    test('Un jugador sin personajes elegibles termina automáticamente', () {
      final session = draftService.startGame(
        session: createSession(characters: [goku, gokuSsj]),
        firstPlayerId: 'player1',
      );

      final updatedSession = draftService.selectCharacter(
        session: session,
        characterId: 'goku',
      );

      expect(updatedSession.player2.isFinished, isTrue);
      expect(updatedSession.player1.isFinished, isTrue);
      expect(updatedSession.status, GameStatus.finished);
      expect(updatedSession.currentPlayerId, isNull);
    });

    test('El jugador inicial puede finalizar automáticamente', () {
      final session = createSession(player1Points: 0);

      final startedSession = draftService.startGame(
        session: session,
        firstPlayerId: 'player1',
      );

      expect(startedSession.player1.isFinished, isTrue);
      expect(startedSession.player2.isFinished, isFalse);
      expect(startedSession.currentPlayerId, 'player2');
    });

    // Pruebas de cancelación de personajes.

    test('Cancelar un personaje propio recupera sus puntos', () {
      final session = draftService.startGame(
        session: createSession(),
        firstPlayerId: 'player1',
      );

      final selectedSession = draftService.selectCharacter(
        session: session,
        characterId: 'goku',
      );

      final cancelledSession = draftService.cancelCharacter(
        session: selectedSession,
        characterId: 'goku',
      );

      expect(cancelledSession.player1.characters, isEmpty);
      expect(cancelledSession.player1.remainingPoints, 31);
    });

    test('Cancelar un personaje del otro jugador recupera sus puntos', () {
      final session = draftService.startGame(
        session: createSession(characters: [goku, vegeta, gokuSsj, piccolo]),
        firstPlayerId: 'player1',
      );

      final afterPlayer1Selection = draftService.selectCharacter(
        session: session,
        characterId: 'goku',
      );

      final afterPlayer2Selection = draftService.selectCharacter(
        session: afterPlayer1Selection,
        characterId: 'vegeta',
      );

      final cancelledSession = draftService.cancelCharacter(
        session: afterPlayer2Selection,
        characterId: 'vegeta',
      );

      expect(cancelledSession.player2.characters, isEmpty);
      expect(cancelledSession.player2.remainingPoints, 31);
      expect(cancelledSession.player1.characters.length, 1);
    });

    test('Cancelar un personaje no modifica el turno actual', () {
      final session = draftService.startGame(
        session: createSession(),
        firstPlayerId: 'player1',
      );

      final selectedSession = draftService.selectCharacter(
        session: session,
        characterId: 'goku',
      );

      expect(selectedSession.currentPlayerId, 'player2');

      final cancelledSession = draftService.cancelCharacter(
        session: selectedSession,
        characterId: 'goku',
      );

      expect(cancelledSession.currentPlayerId, 'player2');
      expect(cancelledSession.status, GameStatus.inProgress);
    });

    test('Un personaje cancelado vuelve a estar disponible', () {
      final session = draftService.startGame(
        session: createSession(),
        firstPlayerId: 'player1',
      );

      final selectedSession = draftService.selectCharacter(
        session: session,
        characterId: 'goku',
      );

      final cancelledSession = draftService.cancelCharacter(
        session: selectedSession,
        characterId: 'goku',
      );

      final eligibleCharacters = draftService.getEligibleCharacters(
        session: cancelledSession,
        playerId: 'player2',
      );

      expect(
        eligibleCharacters.any((character) => character.id == 'goku'),
        isTrue,
      );

      expect(
        eligibleCharacters.any((character) => character.id == 'goku_ssj'),
        isTrue,
      );
    });

    test('Cancelar un personaje no reactiva un equipo finalizado', () {
      final session = draftService.startGame(
        session: createSession(),
        firstPlayerId: 'player1',
      );

      final afterPlayer1Selection = draftService.selectCharacter(
        session: session,
        characterId: 'goku',
      );

      final afterPlayer2Finishes = draftService.finishPlayer(
        session: afterPlayer1Selection,
      );

      expect(afterPlayer2Finishes.player2.isFinished, isTrue);
      expect(afterPlayer2Finishes.currentPlayerId, 'player1');

      final cancelledSession = draftService.cancelCharacter(
        session: afterPlayer2Finishes,
        characterId: 'goku',
      );

      expect(cancelledSession.player1.characters, isEmpty);
      expect(cancelledSession.player2.isFinished, isTrue);
      expect(cancelledSession.currentPlayerId, 'player1');
      expect(cancelledSession.status, GameStatus.inProgress);
    });

    test('No se puede cancelar un personaje tras finalizar la partida', () {
      final session = draftService.startGame(
        session: createSession(characters: [goku, gokuSsj]),
        firstPlayerId: 'player1',
      );

      final finishedSession = draftService.selectCharacter(
        session: session,
        characterId: 'goku',
      );

      expect(finishedSession.status, GameStatus.finished);

      expect(
        () => draftService.cancelCharacter(
          session: finishedSession,
          characterId: 'goku',
        ),
        throwsA(isA<StateError>()),
      );
    });
  });
}
