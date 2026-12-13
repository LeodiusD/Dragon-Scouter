import 'package:flutter/foundation.dart';

import '../app/app_theme.dart';
import '../services/settings_service.dart';

class SettingsProvider extends ChangeNotifier {
  final SettingsService _settingsService;

  SettingsProvider({SettingsService? settingsService})
    : _settingsService = settingsService ?? SettingsService();

  double _galleryZoom = 1.0;
  double _teamPanelScale = 1.0;
  bool _confirmCancellation = true;
  bool _galleryVisualHelp = true;
  bool _teamPanelVisualHelp = true;
  bool _showDraftSearch = true;

  AppThemeOption _themeOption = AppThemeOption.dark;
  bool _isInitialized = false;

  double get galleryZoom => _galleryZoom;
  double get teamPanelScale => _teamPanelScale;
  bool get confirmCancellation => _confirmCancellation;
  bool get galleryVisualHelp => _galleryVisualHelp;
  bool get teamPanelVisualHelp => _teamPanelVisualHelp;
  bool get showDraftSearch => _showDraftSearch;

  AppThemeOption get themeOption => _themeOption;
  bool get isInitialized => _isInitialized;

  Future<void> initialize() async {
    _galleryZoom = await _settingsService.loadGalleryZoom();
    _teamPanelScale = await _settingsService.loadTeamPanelScale();
    _confirmCancellation = await _settingsService.loadConfirmCancellation();
    _galleryVisualHelp = await _settingsService.loadGalleryVisualHelp();
    _teamPanelVisualHelp = await _settingsService.loadTeamPanelVisualHelp();
    _showDraftSearch = await _settingsService.loadShowDraftSearch();

    final savedTheme = await _settingsService.loadThemeOption();

    _themeOption = AppThemeOption.values.firstWhere(
      (option) => option.name == savedTheme,
      orElse: () => AppThemeOption.dark,
    );

    // El tema clásico aún no está disponible.
    if (_themeOption == AppThemeOption.classic) {
      _themeOption = AppThemeOption.dark;
    }

    _galleryZoom = _galleryZoom.clamp(0.15, 1.50);
    _teamPanelScale = _teamPanelScale.clamp(0.65, 1.50);

    _isInitialized = true;
    notifyListeners();
  }

  Future<void> setThemeOption(AppThemeOption value) async {
    if (value == AppThemeOption.classic) {
      return;
    }

    if (_themeOption == value) {
      return;
    }

    _themeOption = value;
    notifyListeners();

    await _settingsService.saveThemeOption(value.name);
  }

  Future<void> setGalleryZoom(double value) async {
    _galleryZoom = value.clamp(0.15, 1.50);
    notifyListeners();
    await _settingsService.saveGalleryZoom(_galleryZoom);
  }

  Future<void> setTeamPanelScale(double value) async {
    _teamPanelScale = value.clamp(0.65, 1.50);
    notifyListeners();
    await _settingsService.saveTeamPanelScale(_teamPanelScale);
  }

  Future<void> setConfirmCancellation(bool value) async {
    _confirmCancellation = value;
    notifyListeners();
    await _settingsService.saveConfirmCancellation(value);
  }

  Future<void> resetVisualSettings() async {
    _galleryZoom = 1.0;
    _teamPanelScale = 1.0;

    notifyListeners();

    await _settingsService.saveGalleryZoom(_galleryZoom);
    await _settingsService.saveTeamPanelScale(_teamPanelScale);
  }

  Future<void> setGalleryVisualHelp(bool value) async {
    _galleryVisualHelp = value;
    notifyListeners();
    await _settingsService.saveGalleryVisualHelp(value);
  }

  Future<void> setTeamPanelVisualHelp(bool value) async {
    _teamPanelVisualHelp = value;
    notifyListeners();
    await _settingsService.saveTeamPanelVisualHelp(value);
  }

  Future<void> setShowDraftSearch(bool value) async {
    _showDraftSearch = value;
    notifyListeners();
    await _settingsService.saveShowDraftSearch(value);
  }
}
