import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/configuration_profile.dart';

class ProfileStorageService {
  static const String _storageKey = 'dragon_scouter_custom_profiles_v1';

  /// Recupera los perfiles personalizados guardados.
  Future<List<ConfigurationProfile>> loadCustomProfiles() async {
    final preferences = await SharedPreferences.getInstance();

    final storedData = preferences.getString(_storageKey);

    if (storedData == null || storedData.isEmpty) {
      return [];
    }

    final decodedData = jsonDecode(storedData);

    if (decodedData is! List) {
      throw const FormatException(
        'Los datos almacenados de los perfiles no son válidos.',
      );
    }

    return decodedData.map((item) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException(
          'Se ha encontrado un perfil con formato incorrecto.',
        );
      }

      final profile = ConfigurationProfile.fromJson(item);

      if (profile.isOriginal) {
        throw const FormatException(
          'El almacenamiento contiene un perfil original.',
        );
      }

      return profile;
    }).toList();
  }

  /// Guarda únicamente los perfiles personalizados.
  Future<void> saveCustomProfiles(List<ConfigurationProfile> profiles) async {
    final preferences = await SharedPreferences.getInstance();

    final customProfiles = profiles.where((profile) => !profile.isOriginal);

    final encodedData = jsonEncode(
      customProfiles.map((profile) => profile.toJson()).toList(),
    );

    final saved = await preferences.setString(_storageKey, encodedData);

    if (!saved) {
      throw StateError('No se pudieron guardar los perfiles.');
    }
  }

  /// Elimina los perfiles personalizados almacenados.
  Future<void> clearCustomProfiles() async {
    final preferences = await SharedPreferences.getInstance();

    await preferences.remove(_storageKey);
  }
}
