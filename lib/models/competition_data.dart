import 'competition_player.dart';
import 'competition_result.dart';

class CompetitionData {
  final List<CompetitionPlayer> players;
  final List<CompetitionResult> results;

  const CompetitionData({required this.players, required this.results});

  int get draws => results.where((result) => result.isDraw).length;

  CompetitionPlayer playerById(String id) {
    return players.firstWhere((player) => player.id == id);
  }

  bool hasResultForSession(String sessionId) {
    return results.any((result) => result.sessionId == sessionId);
  }

  factory CompetitionData.initial() {
    return const CompetitionData(
      players: [
        CompetitionPlayer(id: 'participant_a', name: 'Jugador A'),
        CompetitionPlayer(id: 'participant_b', name: 'Jugador B'),
      ],
      results: [],
    );
  }

  factory CompetitionData.fromJson(Map<String, dynamic> json) {
    return CompetitionData(
      players: (json['players'] as List<dynamic>)
          .map(
            (item) => CompetitionPlayer.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
      results: (json['results'] as List<dynamic>)
          .map(
            (item) => CompetitionResult.fromJson(item as Map<String, dynamic>),
          )
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    'players': players.map((player) => player.toJson()).toList(),
    'results': results.map((result) => result.toJson()).toList(),
  };
}
