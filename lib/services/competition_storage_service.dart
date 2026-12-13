import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/competition_data.dart';

class CompetitionStorageService {
  static const String _storageKey = 'competition_data';

  Future<CompetitionData> load() async {
    final preferences = await SharedPreferences.getInstance();
    final jsonString = preferences.getString(_storageKey);

    if (jsonString == null) {
      return CompetitionData.initial();
    }

    try {
      final json = jsonDecode(jsonString) as Map<String, dynamic>;
      return CompetitionData.fromJson(json);
    } catch (_) {
      return CompetitionData.initial();
    }
  }

  Future<void> save(CompetitionData data) async {
    final preferences = await SharedPreferences.getInstance();

    await preferences.setString(_storageKey, jsonEncode(data.toJson()));
  }
}
