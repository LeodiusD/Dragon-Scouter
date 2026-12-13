
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:dragon_scouter/providers/configuration_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ConfigurationProvider provider;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    provider = ConfigurationProvider();
  });

  tearDown(() {
    provider.dispose();
  });

  group('ConfigurationProvider', () {
    test('Inicializa correctamente los perfiles', () async {
      await provider.initialize();

      expect(provider.isInitialized, isTrue);
      expect(provider.isLoading, isFalse);
      expect(provider.error, isNull);
      expect(provider.profiles.length, 1);
      expect(provider.profiles.first.id, 'original');
      expect(provider.selectedProfileId, 'original');
      expect(provider.selectedProfile, isNotNull);
    });

    test('No inicializa dos veces el servicio', () async {
      await provider.initialize();

      final firstProfile = provider.selectedProfile;

      await provider.initialize();

      expect(provider.selectedProfile, same(firstProfile));
      expect(provider.profiles.length, 1);
    });

    test('Selecciona otro perfil existente', () async {
      await provider.initialize();

      final customProfile = await provider.createCustomProfile(
        sourceProfileId: 'original',
        name: 'Mi configuración',
      );

      provider.selectProfile(customProfile.id);

      expect(provider.selectedProfileId, customProfile.id);
      expect(provider.selectedProfile!.name, 'Mi configuración');
    });

    test('No permite seleccionar un perfil inexistente', () async {
      await provider.initialize();

      expect(
        () => provider.selectProfile('inexistente'),
        throwsArgumentError,
      );
    });

    test('Crea perfiles personalizados', () async {
      await provider.initialize();

      final profile = await provider.createCustomProfile(
        sourceProfileId: 'original',
        name: 'Mi configuración',
      );

      expect(profile.isOriginal, isFalse);
      expect(provider.profiles.length, 2);
      expect(provider.profiles.last.id, profile.id);
    });

    test('Actualiza perfiles personalizados', () async {
      await provider.initialize();

      final profile = await provider.createCustomProfile(
        sourceProfileId: 'original',
        name: 'Mi configuración',
      );

      final updatedProfile = profile.copyWith(
        defaultPoints: 50,
      );

      await provider.updateCustomProfile(updatedProfile);

      expect(
        provider.selectedProfile!.defaultPoints,
        30,
      );

      expect(
        provider.profiles
            .firstWhere((item) => item.id == profile.id)
            .defaultPoints,
        50,
      );
    });

    test('Elimina un perfil personalizado', () async {
      await provider.initialize();

      final profile = await provider.createCustomProfile(
        sourceProfileId: 'original',
        name: 'Mi configuración',
      );

      await provider.deleteCustomProfile(profile.id);

      expect(provider.profiles.length, 1);
      expect(provider.selectedProfileId, 'original');
      expect(provider.selectedProfile!.id, 'original');
    });

    test('Vuelve al perfil original si elimina el seleccionado', () async {
      await provider.initialize();

      final profile = await provider.createCustomProfile(
        sourceProfileId: 'original',
        name: 'Mi configuración',
      );

      provider.selectProfile(profile.id);

      await provider.deleteCustomProfile(profile.id);

      expect(provider.selectedProfileId, 'original');
    });

    test('Notifica los cambios a sus listeners', () async {
      var notifications = 0;

      provider.addListener(() {
        notifications++;
      });

      await provider.initialize();

      final notificationsAfterInitialization = notifications;

      await provider.createCustomProfile(
        sourceProfileId: 'original',
        name: 'Mi configuración',
      );

      expect(notificationsAfterInitialization, greaterThan(0));
      expect(notifications, greaterThan(notificationsAfterInitialization));
    });

    test('Impide consultar perfiles antes de inicializar', () {
      expect(
        () => provider.selectProfile('original'),
        throwsStateError,
      );

      expect(
        () => provider.createCustomProfile(
          sourceProfileId: 'original',
          name: 'Mi configuración',
        ),
        throwsStateError,
      );
    });
  });
}
