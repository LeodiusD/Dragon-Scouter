import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:dragon_scouter/providers/competition_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late CompetitionProvider provider;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    provider = CompetitionProvider();
    await provider.initialize();
  });

  tearDown(() {
    provider.dispose();
  });

  group('CompetitionProvider - Marcador', () {
    test('Inicializa los participantes correctamente', () {
      expect(provider.players.length, 2);
      expect(provider.playerById('participant_a').name, 'Jugador A');
      expect(provider.playerById('participant_b').name, 'Jugador B');
      expect(provider.draws, 0);
      expect(provider.results, isEmpty);
    });

    test('Reinicia victorias, empates e historial', () async {
      await provider.recordResult(
        sessionId: 'partida_1',
        winnerParticipantId: 'participant_a',
      );

      await provider.recordResult(
        sessionId: 'partida_2',
        winnerParticipantId: null,
      );

      expect(provider.playerById('participant_a').wins, 1);
      expect(provider.draws, 1);
      expect(provider.results.length, 2);

      await provider.resetScoreboard();

      expect(provider.playerById('participant_a').wins, 0);
      expect(provider.playerById('participant_b').wins, 0);
      expect(provider.draws, 0);
      expect(provider.results, isEmpty);
    });

    test('Conserva nombres e identificadores al reiniciar', () async {
      await provider.renamePlayer('participant_a', 'Goku');
      await provider.renamePlayer('participant_b', 'Vegeta');

      await provider.recordResult(
        sessionId: 'partida_1',
        winnerParticipantId: 'participant_a',
      );

      await provider.resetScoreboard();

      expect(provider.players.length, 2);
      expect(provider.players[0].id, 'participant_a');
      expect(provider.players[0].name, 'Goku');
      expect(provider.players[1].id, 'participant_b');
      expect(provider.players[1].name, 'Vegeta');
    });

    test('Guarda el marcador reiniciado de forma persistente', () async {
      await provider.renamePlayer('participant_a', 'Goku');

      await provider.recordResult(
        sessionId: 'partida_1',
        winnerParticipantId: 'participant_a',
      );

      await provider.resetScoreboard();

      final reloadedProvider = CompetitionProvider();

      try {
        await reloadedProvider.initialize();

        expect(reloadedProvider.playerById('participant_a').name, 'Goku');
        expect(reloadedProvider.playerById('participant_a').wins, 0);
        expect(reloadedProvider.playerById('participant_b').wins, 0);
        expect(reloadedProvider.draws, 0);
        expect(reloadedProvider.results, isEmpty);
      } finally {
        reloadedProvider.dispose();
      }
    });

    test('Notifica a los listeners al reiniciar el marcador', () async {
      await provider.recordResult(
        sessionId: 'partida_1',
        winnerParticipantId: 'participant_a',
      );

      var notifications = 0;

      provider.addListener(() {
        notifications++;
      });

      await provider.resetScoreboard();

      expect(notifications, 1);
    });
  });
}
