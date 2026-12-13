import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:dragon_scouter/models/character.dart';
import 'package:dragon_scouter/models/configuration_profile.dart';
import 'package:dragon_scouter/services/profile_storage_service.dart';

void main() {
  late ProfileStorageService storageService;

  const originalProfile = ConfigurationProfile(
    id: 'original',
    name: 'Perfil original',
    defaultPoints: 31,
    characters: [
      Character(id: 'goku', name: 'Goku', imagePath: '', points: 10),
    ],
    isOriginal: true,
  );

  const customProfile = ConfigurationProfile(
    id: 'custom_1',
    name: 'Mi perfil',
    defaultPoints: 40,
    characters: [
      Character(id: 'goku', name: 'Goku', imagePath: '', points: 15),
    ],
    isOriginal: false,
  );

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    storageService = ProfileStorageService();
  });

  group('ProfileStorageService', () {
    test('Devuelve una lista vacía si no hay perfiles guardados', () async {
      final profiles = await storageService.loadCustomProfiles();

      expect(profiles, isEmpty);
    });

    test('Guarda y recupera perfiles personalizados', () async {
      await storageService.saveCustomProfiles([customProfile]);

      final profiles = await storageService.loadCustomProfiles();

      expect(profiles.length, 1);
      expect(profiles.first.id, 'custom_1');
      expect(profiles.first.name, 'Mi perfil');
      expect(profiles.first.defaultPoints, 40);
      expect(profiles.first.characters.first.points, 15);
      expect(profiles.first.isOriginal, isFalse);
    });

    test('No almacena perfiles originales', () async {
      await storageService.saveCustomProfiles([originalProfile, customProfile]);

      final profiles = await storageService.loadCustomProfiles();

      expect(profiles.length, 1);
      expect(profiles.first.id, 'custom_1');
    });

    test('Permite sobrescribir los perfiles guardados', () async {
      await storageService.saveCustomProfiles([customProfile]);

      final anotherProfile = customProfile.copyWith(
        id: 'custom_2',
        name: 'Otro perfil',
      );

      await storageService.saveCustomProfiles([anotherProfile]);

      final profiles = await storageService.loadCustomProfiles();

      expect(profiles.length, 1);
      expect(profiles.first.id, 'custom_2');
    });

    test('Permite borrar los perfiles almacenados', () async {
      await storageService.saveCustomProfiles([customProfile]);

      await storageService.clearCustomProfiles();

      final profiles = await storageService.loadCustomProfiles();

      expect(profiles, isEmpty);
    });
  });
}
