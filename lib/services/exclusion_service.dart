import '../models/character.dart';
import '../models/exclusion_group.dart';

class ExclusionService {
  /// Comprueba si dos personajes son incompatibles.
  bool areIncompatible(Character first, Character second) {
    return first.exclusionGroupIds
        .intersection(second.exclusionGroupIds)
        .isNotEmpty;
  }

  /// Comprueba si un personaje puede seleccionarse
  /// teniendo en cuenta los personajes ya seleccionados.
  bool canSelectCharacter({
    required Character character,
    required List<Character> selectedCharacters,
  }) {
    for (final selected in selectedCharacters) {
      if (character.id == selected.id) {
        return false;
      }

      if (areIncompatible(character, selected)) {
        return false;
      }
    }

    return true;
  }

  /// Comprueba si un personaje pertenece a un grupo.
  bool belongsToGroup({
    required Character character,
    required ExclusionGroup group,
  }) {
    return character.exclusionGroupIds.contains(group.id);
  }

  /// Devuelve los personajes incompatibles con uno determinado.
  List<Character> getIncompatibleCharacters({
    required Character character,
    required List<Character> allCharacters,
  }) {
    return allCharacters.where((other) {
      if (character.id == other.id) {
        return false;
      }

      return areIncompatible(character, other);
    }).toList();
  }
}
