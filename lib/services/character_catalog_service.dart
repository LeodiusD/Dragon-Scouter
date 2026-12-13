import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/character.dart';
import '../models/exclusion_group.dart';

class CharacterCatalogService {
  static const String _inventoryPath = 'assets/data/portrait_inventory.json';

  static const String _pointsPath = 'assets/data/default_character_points.json';

  static const String _exclusionGroupsPath =
      'assets/data/default_exclusion_groups.json';

  Future<List<Character>> loadCharacters() async {
    try {
      final inventoryJson = await rootBundle.loadString(_inventoryPath);

      final pointsJson = await rootBundle.loadString(_pointsPath);

      final exclusionGroupsJson = await rootBundle.loadString(
        _exclusionGroupsPath,
      );

      final inventoryData = jsonDecode(inventoryJson);
      final pointsData = jsonDecode(pointsJson);
      final exclusionGroupsData = jsonDecode(exclusionGroupsJson);

      if (inventoryData is! List ||
          pointsData is! List ||
          exclusionGroupsData is! List) {
        throw const FormatException(
          'Los archivos del catálogo tienen un formato incorrecto.',
        );
      }

      // Cargar los costes asociados a cada personaje.
      final pointsById = <String, int>{};

      for (final item in pointsData) {
        if (item is! Map<String, dynamic>) {
          throw const FormatException(
            'Hay una entrada de puntos con formato incorrecto.',
          );
        }

        final id = item['characterId'];
        final points = item['points'];

        if (id is! String || points is! int) {
          throw const FormatException(
            'Hay un identificador o coste no válido.',
          );
        }

        if (pointsById.containsKey(id)) {
          throw FormatException('Hay puntos duplicados para el personaje $id.');
        }

        pointsById[id] = points;
      }

      // Cargar el inventario de personajes.
      final inventoryById = <String, Map<String, dynamic>>{};

      for (final item in inventoryData) {
        if (item is! Map<String, dynamic>) {
          throw const FormatException(
            'Hay un personaje con formato incorrecto.',
          );
        }

        final id = item['id'];
        final name = item['name'];
        final imagePath = item['imagePath'];

        if (id is! String || name is! String || imagePath is! String) {
          throw const FormatException(
            'Los datos de un personaje no son válidos.',
          );
        }

        if (inventoryById.containsKey(id)) {
          throw FormatException(
            'Hay un identificador de personaje duplicado: $id.',
          );
        }

        inventoryById[id] = item;
      }

      // Cargar los grupos de exclusión.
      final exclusionGroups = <ExclusionGroup>[];
      final exclusionGroupIdsByCharacter = <String, Set<String>>{};

      final registeredGroupIds = <String>{};

      for (final item in exclusionGroupsData) {
        if (item is! Map<String, dynamic>) {
          throw const FormatException(
            'Hay un grupo de exclusión con formato incorrecto.',
          );
        }

        final id = item['id'];
        final name = item['name'];
        final description = item['description'] ?? '';
        final characterIdsData = item['characterIds'];

        if (id is! String ||
            name is! String ||
            description is! String ||
            characterIdsData is! List ||
            !characterIdsData.every((characterId) => characterId is String)) {
          throw const FormatException(
            'Los datos de un grupo de exclusión no son válidos.',
          );
        }

        if (!registeredGroupIds.add(id)) {
          throw FormatException(
            'Hay un identificador de grupo duplicado: $id.',
          );
        }

        final characterIds = Set<String>.from(characterIdsData);

        if (characterIds.length < 2) {
          throw FormatException(
            'El grupo $id debe contener al menos dos personajes.',
          );
        }

        for (final characterId in characterIds) {
          if (!inventoryById.containsKey(characterId)) {
            throw FormatException(
              'El grupo $id contiene un personaje inexistente: '
              '$characterId.',
            );
          }

          exclusionGroupIdsByCharacter
              .putIfAbsent(characterId, () => <String>{})
              .add(id);
        }

        exclusionGroups.add(
          ExclusionGroup(
            id: id,
            name: name,
            description: description,
            characterIds: characterIds,
          ),
        );
      }

      // Construir los personajes con sus costes y exclusiones.
      final characters = inventoryById.values.map((item) {
        final id = item['id'] as String;
        final points = pointsById.remove(id);

        if (points == null) {
          throw FormatException('No hay puntos asignados al personaje $id.');
        }

        return Character(
          id: id,
          name: item['name'] as String,
          imagePath: item['imagePath'] as String,
          points: points,
          exclusionGroupIds: exclusionGroupIdsByCharacter[id] ?? <String>{},
        );
      }).toList();

      if (pointsById.isNotEmpty) {
        throw FormatException(
          'Hay puntos asociados a personajes inexistentes: '
          '${pointsById.keys.join(', ')}',
        );
      }

      return List.unmodifiable(characters);
    } on FormatException {
      rethrow;
    } catch (error) {
      throw StateError('No se pudo cargar el catálogo de personajes: $error');
    }
  }

  Future<List<ExclusionGroup>> loadExclusionGroups() async {
    final jsonString = await rootBundle.loadString(
      'assets/data/default_exclusion_groups.json',
    );

    final decodedData = jsonDecode(jsonString);

    if (decodedData is! List) {
      throw const FormatException(
        'El archivo de grupos de exclusión debe contener una lista.',
      );
    }

    return List.unmodifiable(
      decodedData.map((item) {
        if (item is! Map<String, dynamic>) {
          throw const FormatException(
            'Se ha encontrado un grupo de exclusión con formato incorrecto.',
          );
        }

        return ExclusionGroup.fromJson(item);
      }),
    );
  }
}
