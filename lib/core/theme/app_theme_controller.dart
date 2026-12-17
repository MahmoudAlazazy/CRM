import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_palette.dart';

/// Remembers which look the user picked and tells the app to repaint.
class AppThemeController extends ChangeNotifier {
  AppThemeController({AppThemeId initial = AppThemeId.burgundy})
    : _current = initial {
    AppPalette.current = AppPalette.byId(initial);
  }

  static const String _storageKey = 'app_theme_id';

  AppThemeId _current;

  AppThemeId get current => _current;

  AppPalette get palette => AppPalette.byId(_current);

  Future<void> load() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? stored = prefs.getString(_storageKey);
    if (stored == null) {
      return;
    }
    for (final AppThemeId id in AppThemeId.values) {
      if (id.name == stored) {
        _current = id;
        AppPalette.current = AppPalette.byId(id);
        notifyListeners();
        return;
      }
    }
  }

  Future<void> select(AppThemeId id) async {
    if (id == _current) {
      return;
    }
    _current = id;
    AppPalette.current = AppPalette.byId(id);
    notifyListeners();
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, id.name);
  }
}
