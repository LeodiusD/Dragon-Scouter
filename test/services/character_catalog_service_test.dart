import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dragon_scouter/models/character.dart';
import 'package:dragon_scouter/services/character_catalog_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late CharacterCatalogService catalogService;

  setUp(() {
    catalogService = CharacterCatalogService();
  });

  group('CharacterCatalogService', () {

    test('Los personajes reciben sus grupos de exclusión', () async {
  final characters = await catalogService.loadCharacters();

  final goku = characters.firstWhere(
    (character) => character.id == 'goku_01',
  );

  expect(
    goku.exclusionGroupIds,
    contains('goku_transformaciones'),
  );

  final android13 = characters.firstWhere(
    (character) => character.id == 'android_13_01',
  );

  expect(
    android13.exclusionGroupIds,
    contains('androide_13'),
  );
});

test('Los personajes sin exclusiones mantienen grupos vacíos', () async {
  final characters = await catalogService.loadCharacters();

  final characterWithoutGroups = characters.firstWhere(
    (character) => character.id == 'piccolo',
  );

  expect(
    characterWithoutGroups.exclusionGroupIds,
    isEmpty,
  );
});
    test('Carga los 135 personajes del inventario', () async {
      final characters = await catalogService.loadCharacters();

      expect(characters, hasLength(135));
    });

    test('Los identificadores son únicos', () async {
      final characters = await catalogService.loadCharacters();

      final ids = characters.map((character) => character.id).toSet();

      expect(ids, hasLength(135));
    });

    test('Conserva los nombres españoles y las rutas', () async {
      final characters = await catalogService.loadCharacters();

      final android13 = characters.firstWhere(
        (character) => character.id == 'android_13_01',
      );

      expect(android13.name, 'Androide nº13');
      expect(
        android13.imagePath,
        'assets/characters/Android 13 01.png',
      );

      final goku = characters.firstWhere(
        (character) => character.id == 'goku_01',
      );

      expect(goku.name, 'Goku');
    });

    test('Todos los retratos se pueden cargar como assets', () async {
      final characters = await catalogService.loadCharacters();

      for (final character in characters) {
        final image = await rootBundle.load(character.imagePath);

        expect(
          image.lengthInBytes,
          greaterThan(0),
          reason: 'Imagen no válida: ${character.imagePath}',
        );
      }
    });

    test('La lista devuelta no se puede modificar', () async {
      final characters = await catalogService.loadCharacters();

      expect(
        () => characters.add(
          const Character(
            id: 'test',
            name: 'Test',
            imagePath: 'test.png',
            points: 0,
          ),
        ),
        throwsUnsupportedError,
      );
    });

    test('Carga los grupos de exclusión', () async {
  final groups = await catalogService.loadExclusionGroups();

  expect(groups, isNotEmpty);

  expect(
    groups.any((group) => group.id == 'goku_transformaciones'),
    isTrue,
  );

  expect(
    groups.any((group) => group.id == 'androide_13'),
    isTrue,
  );
});
  });
}
