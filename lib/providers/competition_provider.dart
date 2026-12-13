import 'package:flutter/foundation.dart';

import '../models/competition_data.dart';
import '../models/competition_player.dart';
import '../models/competition_result.dart';
import '../services/competition_storage_service.dart';

class CompetitionProvider extends ChangeNotifier {
  final CompetitionStorageService _storageService;

  CompetitionProvider({CompetitionStorageService? storageService})
    : _storageService = storageService ?? CompetitionStorageService();

  CompetitionData _data = CompetitionData.initial();
  bool _isInitialized = false;

  CompetitionData get data => _data;
  List<CompetitionPlayer> get players => _data.players;
  List<CompetitionResult> get results => _data.results;
  int get draws => _data.draws;
  bool get isInitialized => _isInitialized;

  Future<void> initialize() async {
    _data = await _storageService.load();
    _isInitialized = true;
    notifyListeners();
  }

  CompetitionPlayer playerById(String id) {
    return _data.playerById(id);
  }

  Future<void> renamePlayer(String playerId, String newName) async {
    final name = newName.trim();

    if (name.isEmpty) {
      throw ArgumentError('El nombre no puede estar vacío.');
    }

    final updatedPlayers = _data.players.map((player) {
      if (player.id != playerId) return player;
      return player.copyWith(name: name);
    }).toList();

    if (!updatedPlayers.any((player) => player.id == playerId)) {
      throw ArgumentError('No existe ese participante.');
    }

    _data = CompetitionData(players: updatedPlayers, results: _data.results);

    await _storageService.save(_data);
    notifyListeners();
  }

  Future<bool> recordResult({
    required String sessionId,
    required String? winnerParticipantId,
  }) async {
    if (_data.hasResultForSession(sessionId)) {
      return false;
    }

    if (winnerParticipantId != null &&
        !_data.players.any((player) => player.id == winnerParticipantId)) {
      throw ArgumentError('El ganador no es un participante válido.');
    }

    final updatedPlayers = _data.players.map((player) {
      if (player.id != winnerParticipantId) return player;
      return player.copyWith(wins: player.wins + 1);
    }).toList();

    final result = CompetitionResult(
      sessionId: sessionId,
      winnerParticipantId: winnerParticipantId,
      recordedAt: DateTime.now(),
    );

    _data = CompetitionData(
      players: updatedPlayers,
      results: [..._data.results, result],
    );

    await _storageService.save(_data);
    notifyListeners();

    return true;
  }

  Future<void> resetScoreboard() async {
    _data = CompetitionData(
      players: _data.players.map((player) => player.copyWith(wins: 0)).toList(),
      results: [],
    );

    await _storageService.save(_data);
    notifyListeners();
  }

  bool hasResultForSession(String sessionId) {
    return _data.hasResultForSession(sessionId);
  }
}
