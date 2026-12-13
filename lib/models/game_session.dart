import 'character.dart';
import 'player_team.dart';

enum GameStatus { setup, inProgress, finished }

class GameSession {
  final String id;
  final PlayerTeam player1;
  final PlayerTeam player2;
  final String? currentPlayerId;
  final GameStatus status;
  final List<Character> characterPool;
  final int maxCharactersPerTeam;

  // Identidades permanentes de quienes controlan cada equipo.
  final String participant1Id;
  final String participant2Id;

  const GameSession({
    required this.id,
    required this.player1,
    required this.player2,
    this.currentPlayerId,
    this.status = GameStatus.setup,
    required this.characterPool,
    this.maxCharactersPerTeam = 5,
    this.participant1Id = 'participant_a',
    this.participant2Id = 'participant_b',
  });

  List<Character> get selectedCharacters {
    return [...player1.characters, ...player2.characters];
  }

  bool get isFinished => status == GameStatus.finished;

  GameSession copyWith({
    String? id,
    PlayerTeam? player1,
    PlayerTeam? player2,
    String? currentPlayerId,
    GameStatus? status,
    List<Character>? characterPool,
    int? maxCharactersPerTeam,
    String? participant1Id,
    String? participant2Id,
    bool clearCurrentPlayer = false,
  }) {
    return GameSession(
      id: id ?? this.id,
      player1: player1 ?? this.player1,
      player2: player2 ?? this.player2,
      currentPlayerId: clearCurrentPlayer
          ? null
          : currentPlayerId ?? this.currentPlayerId,
      status: status ?? this.status,
      characterPool: characterPool ?? this.characterPool,
      maxCharactersPerTeam: maxCharactersPerTeam ?? this.maxCharactersPerTeam,
      participant1Id: participant1Id ?? this.participant1Id,
      participant2Id: participant2Id ?? this.participant2Id,
    );
  }

  factory GameSession.fromJson(Map<String, dynamic> json) {
    return GameSession(
      id: json['id'] as String,
      player1: PlayerTeam.fromJson(json['player1'] as Map<String, dynamic>),
      player2: PlayerTeam.fromJson(json['player2'] as Map<String, dynamic>),
      currentPlayerId: json['currentPlayerId'] as String?,
      status: GameStatus.values.firstWhere(
        (value) => value.name == json['status'],
        orElse: () => GameStatus.setup,
      ),
      characterPool: (json['characterPool'] as List<dynamic>)
          .map(
            (character) =>
                Character.fromJson(character as Map<String, dynamic>),
          )
          .toList(),
      maxCharactersPerTeam: json['maxCharactersPerTeam'] as int? ?? 5,
      participant1Id: json['participant1Id'] as String? ?? 'participant_a',
      participant2Id: json['participant2Id'] as String? ?? 'participant_b',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'player1': player1.toJson(),
      'player2': player2.toJson(),
      'currentPlayerId': currentPlayerId,
      'status': status.name,
      'characterPool': characterPool
          .map((character) => character.toJson())
          .toList(),
      'maxCharactersPerTeam': maxCharactersPerTeam,
      'participant1Id': participant1Id,
      'participant2Id': participant2Id,
    };
  }
}
