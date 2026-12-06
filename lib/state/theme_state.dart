import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:flutter/foundation.dart';

/// System / Light / Dark choice. Kept in memory for the session only.
class ThemeState extends ChangeNotifier {
  ThemeMode _mode = ThemeMode.system;

  ThemeMode get mode => _mode;

  void setMode(ThemeMode mode) {
    if (mode == _mode) return;
    _mode = mode;
    notifyListeners();
  }
}
