import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:dragon_scouter/models/character.dart';
import 'package:dragon_scouter/models/configuration_profile.dart';
import 'package:dragon_scouter/models/exclusion_group.dart';
import 'package:dragon_scouter/services/configuration_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late ConfigurationService configurationService;
  late ConfigurationProfile originalProfile;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});

    const goku = Character(
      id: 'goku',
      name: 'Goku',
      imagePath: '',
      points: 10,
      exclusionGroupIds: {'goku_transformations'},
    );

    const vegeta = Character(
      id: 'vegeta',
      name: 'Vegeta',
      imagePath: '',
      points: 8,
    );

    originalProfile = const ConfigurationProfile(
      id: 'original',
      name: 'Perfil original',
      description: 'Configuración original',
      defaultPoints: 31,
      maxCharactersPerTeam: 5,
      characters: [goku, vegeta],
      exclusionGroups: [
        ExclusionGroup(
          id: 'goku_transformations',
          name: 'Transformaciones de Goku',
          characterIds: {'goku'},
        ),
      ],
      isOriginal: true,
    );

    configurationService = await ConfigurationService.create(
      originalProfiles: [originalProfile],
    );
  });

  group('ConfigurationService', () {
    test('Carga los perfiles originales', () {
      expect(configurationService.profiles.length, 1);
      expect(configurationService.profiles.first.isOriginal, isTrue);
    });

    test('Crea un perfil personalizado independiente', () async {
      final customProfile = await configurationService.createCustomProfile(
        sourceProfileId: 'original',
        name: 'Mi configuración',
      );

      expect(customProfile.isOriginal, isFalse);
      expect(customProfile.name, 'Mi configuración');
      expect(customProfile.id, isNot('original'));
      expect(customProfile.characters.length, 2);
      expect(configurationService.profiles.length, 2);

      expect(
        configurationService.getProfileById('original')!.name,
        'Perfil original',
      );
    });

    test('Permite modificar un perfil personalizado', () async {
      final customProfile = await configurationService.createCustomProfile(
        sourceProfileId: 'original',
        name: 'Mi configuración',
      );

      final updatedProfile = customProfile.copyWith(
        defaultPoints: 40,
        maxCharactersPerTeam: 4,
      );

      await configurationService.updateCustomProfile(updatedProfile);

      final result = configurationService.getProfileById(customProfile.id);

      expect(result!.defaultPoints, 40);
      expect(result.maxCharactersPerTeam, 4);
    });

    test('Impide modificar un perfil original', () {
      expect(
        () => configurationService.updateCustomProfile(
          originalProfile.copyWith(defaultPoints: 50),
        ),
        throwsStateError,
      );
    });

    test('Impide eliminar un perfil original', () {
      expect(
        () => configurationService.deleteCustomProfile('original'),
        throwsStateError,
      );

      expect(configurationService.profiles.length, 1);
    });

    test('Permite eliminar un perfil personalizado', () async {
      final customProfile = await configurationService.createCustomProfile(
        sourceProfileId: 'original',
        name: 'Mi configuración',
      );

      await configurationService.deleteCustomProfile(customProfile.id);

      expect(configurationService.profiles.length, 1);
      expect(configurationService.getProfileById(customProfile.id), isNull);
    });

    test('No permite crear un perfil desde un origen inexistente', () {
      expect(
        () => configurationService.createCustomProfile(
          sourceProfileId: 'inexistente',
          name: 'Mi configuración',
        ),
        throwsArgumentError,
      );
    });

    test('Recupera perfiles personalizados al reiniciar el servicio', () async {
      await configurationService.createCustomProfile(
        sourceProfileId: 'original',
        name: 'Perfil persistente',
      );

      final restartedService = await ConfigurationService.create(
        originalProfiles: [originalProfile],
      );

      expect(restartedService.profiles.length, 2);
      expect(
        restartedService.profiles.any(
          (profile) => profile.name == 'Perfil persistente',
        ),
        isTrue,
      );
    });


test('Inicializa automáticamente el perfil original completo', () async {
  final service = await ConfigurationService.createWithDefaults();

  expect(service.profiles.length, 1);

  final original = service.getProfileById('original');

  expect(original, isNotNull);
  expect(original!.isOriginal, isTrue);
  expect(original.characters.length, 135);
  expect(original.defaultPoints, 30);
  expect(original.maxCharactersPerTeam, 5);

  final goku = original.characters.firstWhere(
    (character) => character.id == 'goku_01',
  );

  expect(
    goku.exclusionGroupIds,
    contains('goku_transformaciones'),
  );

  expect(
    original.exclusionGroups.any(
      (group) => group.id == 'goku_transformaciones',
    ),
    isTrue,
  );
});

test('Recupera perfiles personalizados al inicializar con defaults', () async {
  final service = await ConfigurationService.createWithDefaults();

  final customProfile = await service.createCustomProfile(
    sourceProfileId: 'original',
    name: 'Mi configuración',
  );

  final restartedService =
      await ConfigurationService.createWithDefaults();

  expect(restartedService.profiles.length, 2);

  final recoveredProfile =
      restartedService.getProfileById(customProfile.id);

  expect(recoveredProfile, isNotNull);
  expect(recoveredProfile!.name, 'Mi configuración');
  expect(recoveredProfile.isOriginal, isFalse);
  expect(recoveredProfile.characters.length, 135);
});

  });
}
