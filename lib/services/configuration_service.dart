import '../models/character.dart';
import '../models/configuration_profile.dart';
import '../models/exclusion_group.dart';
import 'character_catalog_service.dart';
import 'default_profile_service.dart';
import 'profile_storage_service.dart';

class ConfigurationService {
  final ProfileStorageService _storageService;
  List<ConfigurationProfile> _profiles;

  ConfigurationService._({
    required this._storageService,
    required this._profiles,
  });

  /// Inicializa el servicio y recupera los perfiles guardados.
  static Future<ConfigurationService> create({
    required List<ConfigurationProfile> originalProfiles,
    ProfileStorageService? storageService,
  }) async {
    final storage = storageService ?? ProfileStorageService();
    final profiles = <ConfigurationProfile>[];

    for (final profile in originalProfiles) {
      if (!profile.isOriginal) {
        throw ArgumentError('Los perfiles iniciales deben ser originales.');
      }

      if (profiles.any((item) => item.id == profile.id)) {
        throw ArgumentError('Hay identificadores de perfil duplicados.');
      }

      profiles.add(_copyProfile(profile));
    }

    final customProfiles = await storage.loadCustomProfiles();

    for (final profile in customProfiles) {
      if (profiles.any((item) => item.id == profile.id)) {
        throw StateError(
          'Un perfil personalizado tiene el mismo ID que uno original.',
        );
      }

      profiles.add(_copyProfile(profile));
    }

    return ConfigurationService._(storageService: storage, profiles: profiles);
  }

  /// Inicializa el servicio cargando automáticamente el perfil original
  /// y recuperando los perfiles personalizados almacenados.
  static Future<ConfigurationService> createWithDefaults({
    ProfileStorageService? storageService,
  }) async {
    final defaultProfileService = DefaultProfileService(
      characterCatalogService: CharacterCatalogService(),
    );

    final originalProfile = await defaultProfileService.createDefaultProfile();

    return create(
      originalProfiles: [originalProfile],
      storageService: storageService,
    );
  }

  /// Devuelve todos los perfiles.
  List<ConfigurationProfile> get profiles {
    return List.unmodifiable(_profiles);
  }

  /// Busca un perfil por su identificador.
  ConfigurationProfile? getProfileById(String id) {
    for (final profile in _profiles) {
      if (profile.id == id) {
        return profile;
      }
    }

    return null;
  }

  /// Crea un perfil personalizado a partir de otro existente.
  Future<ConfigurationProfile> createCustomProfile({
    required String sourceProfileId,
    required String name,
    String description = '',
  }) async {
    final source = getProfileById(sourceProfileId);

    if (source == null) {
      throw ArgumentError('El perfil de origen no existe.');
    }

    if (name.trim().isEmpty) {
      throw ArgumentError('El nombre del perfil no puede estar vacío.');
    }

    final customProfile = _copyProfile(
      source.copyWith(
        id: _generateId(),
        name: name.trim(),
        description: description,
        isOriginal: false,
      ),
    );

    final updatedProfiles = [..._profiles, customProfile];

    await _storageService.saveCustomProfiles(updatedProfiles);

    _profiles = updatedProfiles;

    return customProfile;
  }

  /// Actualiza un perfil personalizado existente.
  Future<void> updateCustomProfile(ConfigurationProfile updatedProfile) async {
    final index = _profiles.indexWhere(
      (profile) => profile.id == updatedProfile.id,
    );

    if (index == -1) {
      throw ArgumentError('El perfil no existe.');
    }

    final existingProfile = _profiles[index];

    if (existingProfile.isOriginal) {
      throw StateError('No se puede modificar un perfil original.');
    }

    if (updatedProfile.isOriginal) {
      throw ArgumentError(
        'Un perfil personalizado no puede convertirse en original.',
      );
    }

    if (updatedProfile.name.trim().isEmpty) {
      throw ArgumentError('El nombre del perfil no puede estar vacío.');
    }

    final updatedCopy = _copyProfile(
      updatedProfile.copyWith(name: updatedProfile.name.trim()),
    );

    final updatedProfiles = [..._profiles];
    updatedProfiles[index] = updatedCopy;

    await _storageService.saveCustomProfiles(updatedProfiles);

    _profiles = updatedProfiles;
  }

  /// Elimina un perfil personalizado.
  Future<void> deleteCustomProfile(String id) async {
    final index = _profiles.indexWhere((profile) => profile.id == id);

    if (index == -1) {
      throw ArgumentError('El perfil no existe.');
    }

    if (_profiles[index].isOriginal) {
      throw StateError('No se puede eliminar un perfil original.');
    }

    final updatedProfiles = [..._profiles];
    updatedProfiles.removeAt(index);

    await _storageService.saveCustomProfiles(updatedProfiles);

    _profiles = updatedProfiles;
  }

  /// Crea una copia independiente de un perfil y sus colecciones.
  static ConfigurationProfile _copyProfile(ConfigurationProfile profile) {
    final characters = profile.characters.map((character) {
      return character.copyWith(
        exclusionGroupIds: Set<String>.unmodifiable(
          character.exclusionGroupIds,
        ),
      );
    }).toList();

    final exclusionGroups = profile.exclusionGroups.map((group) {
      return group.copyWith(
        characterIds: Set<String>.unmodifiable(group.characterIds),
      );
    }).toList();

    return profile.copyWith(
      characters: List<Character>.unmodifiable(characters),
      exclusionGroups: List<ExclusionGroup>.unmodifiable(exclusionGroups),
    );
  }

  /// Genera un identificador único.
  static String _generateId() {
    return '${DateTime.now().microsecondsSinceEpoch}_${_idCounter++}';
  }

  static int _idCounter = 0;
}
