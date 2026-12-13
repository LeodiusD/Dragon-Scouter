import '../models/character.dart';
import '../models/player_team.dart';

class PointsService {
  /// Comprueba si el personaje cabe en el presupuesto restante.
  bool canAfford(PlayerTeam team, Character character) {
    return character.points <= team.remainingPoints;
  }

  /// Calcula los puntos restantes después de una selección.
  int calculateRemainingPoints(PlayerTeam team) {
    return team.remainingPoints;
  }

  /// Comprueba si el equipo todavía puede seleccionar personajes.
  bool canSelectMore({
    required PlayerTeam team,
    required List<Character> availableCharacters,
    int maxCharacters = 5,
  }) {
    if (team.isFinished) return false;

    if (team.characters.length >= maxCharacters) {
      return false;
    }

    return availableCharacters.any((character) => canAfford(team, character));
  }

  /// Comprueba si un personaje tiene un coste válido.
  bool hasValidCost(Character character) {
    return character.points > 0;
  }
}
