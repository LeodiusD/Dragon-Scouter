import 'package:shared_preferences/shared_preferences.dart';

class SettingsService {
  static const String _galleryZoomKey = 'gallery_zoom';
  static const String _teamPanelScaleKey = 'team_panel_scale';
  static const String _confirmCancellationKey = 'confirm_cancellation';
  static const String _galleryVisualHelpKey = 'gallery_visual_help';
  static const String _teamPanelVisualHelpKey = 'team_panel_visual_help';
  static const String _showDraftSearchKey = 'show_draft_search';
  static const String _themeOptionKey = 'theme_option';

  Future<double> loadGalleryZoom() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getDouble(_galleryZoomKey) ?? 1.0;
  }

  Future<double> loadTeamPanelScale() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getDouble(_teamPanelScaleKey) ?? 1.0;
  }

  Future<bool> loadConfirmCancellation() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(_confirmCancellationKey) ?? true;
  }

  Future<bool> loadGalleryVisualHelp() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(_galleryVisualHelpKey) ?? true;
  }

  Future<bool> loadTeamPanelVisualHelp() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(_teamPanelVisualHelpKey) ?? true;
  }

  Future<bool> loadShowDraftSearch() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getBool(_showDraftSearchKey) ?? true;
  }

  Future<String> loadThemeOption() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getString(_themeOptionKey) ?? 'dark';
  }

  Future<void> saveGalleryZoom(double value) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setDouble(_galleryZoomKey, value);
  }

  Future<void> saveTeamPanelScale(double value) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setDouble(_teamPanelScaleKey, value);
  }

  Future<void> saveConfirmCancellation(bool value) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_confirmCancellationKey, value);
  }

  Future<void> saveGalleryVisualHelp(bool value) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_galleryVisualHelpKey, value);
  }

  Future<void> saveTeamPanelVisualHelp(bool value) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_teamPanelVisualHelpKey, value);
  }

  Future<void> saveShowDraftSearch(bool value) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_showDraftSearchKey, value);
  }

  Future<void> saveThemeOption(String value) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_themeOptionKey, value);
  }
}
