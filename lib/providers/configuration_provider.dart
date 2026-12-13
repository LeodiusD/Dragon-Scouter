import 'package:flutter/foundation.dart';

import '../models/configuration_profile.dart';
import '../services/configuration_service.dart';

class ConfigurationProvider extends ChangeNotifier {
  ConfigurationService? _configurationService;

  bool _isLoading = false;
  bool _isInitialized = false;
  Object? _error;

  String? _selectedProfileId;

  bool get isLoading => _isLoading;

  bool get isInitialized => _isInitialized;

  Object? get error => _error;

  List<ConfigurationProfile> get profiles {
    return _configurationService?.profiles ?? [];
  }

  String? get selectedProfileId => _selectedProfileId;

  ConfigurationProfile? get selectedProfile {
    final id = _selectedProfileId;

    if (id == null) return null;

    return _configurationService?.getProfileById(id);
  }

  /// Inicializa el servicio y carga todos los perfiles.
  Future<void> initialize() async {
    if (_isInitialized || _isLoading) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _configurationService = await ConfigurationService.createWithDefaults();

      _selectedProfileId = 'original';
      _isInitialized = true;
    } catch (error) {
      _error = error;
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Selecciona un perfil existente.
  void selectProfile(String profileId) {
    _ensureInitialized();

    if (_configurationService!.getProfileById(profileId) == null) {
      throw ArgumentError('El perfil seleccionado no existe.');
    }

    _selectedProfileId = profileId;
    notifyListeners();
  }

  /// Crea un perfil personalizado.
  Future<ConfigurationProfile> createCustomProfile({
    required String sourceProfileId,
    required String name,
    String description = '',
  }) async {
    _ensureInitialized();

    final profile = await _configurationService!.createCustomProfile(
      sourceProfileId: sourceProfileId,
      name: name,
      description: description,
    );

    notifyListeners();

    return profile;
  }

  /// Actualiza un perfil personalizado.
  Future<void> updateCustomProfile(ConfigurationProfile profile) async {
    _ensureInitialized();

    await _configurationService!.updateCustomProfile(profile);

    notifyListeners();
  }

  /// Elimina un perfil personalizado.
  Future<void> deleteCustomProfile(String profileId) async {
    _ensureInitialized();

    await _configurationService!.deleteCustomProfile(profileId);

    if (_selectedProfileId == profileId) {
      _selectedProfileId = 'original';
    }

    notifyListeners();
  }

  void _ensureInitialized() {
    if (!_isInitialized || _configurationService == null) {
      throw StateError('ConfigurationProvider todavía no está inicializado.');
    }
  }
}
