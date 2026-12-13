import '../models/configuration_profile.dart';
import 'character_catalog_service.dart';

class DefaultProfileService {
  final CharacterCatalogService _characterCatalogService;

  const DefaultProfileService({required this._characterCatalogService});
  Future<ConfigurationProfile> createDefaultProfile() async {
    final characters = await _characterCatalogService.loadCharacters();
    final exclusionGroups = await _characterCatalogService
        .loadExclusionGroups();

    return ConfigurationProfile(
      id: 'original',
      name: 'Original',
      description:
          'Configuración original de Dragon Ball Z: Budokai Tenkaichi 2.',
      defaultPoints: 30,
      maxCharactersPerTeam: 5,
      characters: characters,
      exclusionGroups: exclusionGroups,
      isOriginal: true,
    );
  }
}
