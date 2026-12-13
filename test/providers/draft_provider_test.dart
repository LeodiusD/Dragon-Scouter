
import 'package:flutter_test/flutter_test.dart';

import 'package:dragon_scouter/models/character.dart';
import 'package:dragon_scouter/models/game_session.dart';
import 'package:dragon_scouter/models/player_team.dart';
import 'package:dragon_scouter/providers/draft_provider.dart';
import 'package:dragon_scouter/services/draft_service.dart';
import 'package:dragon_scouter/services/exclusion_service.dart';
import 'package:dragon_scouter/services/points_service.dart';

void main() {
  late DraftProvider provider;
  late GameSession session;

  late Character goku;
  late Character vegeta;

  setUp(() {
    final draftService = DraftService(
      pointsService: PointsService(),
      exclusionService: ExclusionService(),
    );

    provider = DraftProvider(draftService: draftService);

    goku = const Character(
      id: 'goku',
      name: 'Goku',
      imagePath: 'assets/characters/goku.png',
      points: 7,
    );

    vegeta = const Character(
      id: 'vegeta',
      name: 'Vegeta',
      imagePath: 'assets/characters/vegeta.png',
      points: 8,
    );

    session = GameSession(
      id: 'session_1',
      player1: const PlayerTeam(
        id: 'player1',
        name: 'Jugador 1',
        initialPoints: 15,
      ),
      player2: const PlayerTeam(
        id: 'player2',
        name: 'Jugador 2',
        initialPoints: 15,
      ),
      characterPool: [goku, vegeta],
      maxCharactersPerTeam: 2,
    );
  });

  tearDown(() {
    provider.dispose();
  });

  group('DraftProvider', () {
    test('Inicialmente no tiene ninguna partida activa', () {
      expect(provider.session, isNull);
      expect(provider.hasActiveSession, isFalse);
      expect(provider.error, isNull);
    });

    test('Inicia una partida correctamente', () {
      provider.startGame(
        session: session,
        firstPlayerId: 'player1',
      );

      expect(provider.session, isNotNull);
      expect(provider.hasActiveSession, isTrue);
      expect(provider.session!.currentPlayerId, 'player1');
    });

    test('Selecciona un personaje correctamente', () {
      provider.startGame(
        session: session,
        firstPlayerId: 'player1',
      );

      provider.selectCharacter('goku');

      expect(
        provider.session!.player1.characters.length,
        1,
      );

      expect(
        provider.session!.player1.remainingPoints,
        8,
      );

      expect(
        provider.session!.currentPlayerId,
        'player2',
      );
    });

    test('Devuelve los personajes elegibles del jugador actual', () {
      provider.startGame(
        session: session,
        firstPlayerId: 'player1',
      );

      final eligibleCharacters =
          provider.getEligibleCharacters();

      expect(eligibleCharacters.length, 2);
      expect(
        eligibleCharacters.map((character) => character.id),
        containsAll(['goku', 'vegeta']),
      );
    });

    test('Finaliza al jugador actual', () {
      provider.startGame(
        session: session,
        firstPlayerId: 'player1',
      );

      provider.finishCurrentPlayer();

      expect(provider.session!.player1.isFinished, isTrue);
      expect(
        provider.session!.currentPlayerId,
        'player2',
      );
    });

    test('Limpia la sesión correctamente', () {
      provider.startGame(
        session: session,
        firstPlayerId: 'player1',
      );

      provider.clearSession();

      expect(provider.session, isNull);
      expect(provider.hasActiveSession, isFalse);
      expect(provider.error, isNull);
    });

    test('No permite seleccionar sin una partida activa', () {
      expect(
        () => provider.selectCharacter('goku'),
        throwsStateError,
      );
    });

    test('Notifica los cambios a los listeners', () {
      var notifications = 0;

      provider.addListener(() {
        notifications++;
      });

      provider.startGame(
        session: session,
        firstPlayerId: 'player1',
      );

      expect(notifications, 1);

      provider.selectCharacter('goku');

      expect(notifications, 2);

      provider.clearSession();

      expect(notifications, 3);
    });
  });
}
