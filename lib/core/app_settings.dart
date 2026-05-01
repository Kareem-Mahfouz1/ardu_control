import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Represents a quick action button configuration.
class QuickAction {
  String label;
  String command; // single ASCII character
  Color color;
  bool holdToActivate; // false = tap once

  QuickAction({
    required this.label,
    required this.command,
    required this.color,
    this.holdToActivate = false,
  });

  /// Convert to JSON for storage.
  Map<String, dynamic> toJson() => {
    'label': label,
    'command': command,
    'color': color.value,
    'holdToActivate': holdToActivate,
  };

  /// Create from JSON.
  factory QuickAction.fromJson(Map<String, dynamic> json) => QuickAction(
    label: json['label'] as String,
    command: json['command'] as String,
    color: Color(json['color'] as int),
    holdToActivate: json['holdToActivate'] as bool? ?? false,
  );
}

/// Runtime settings singleton for ArduControl.
///
/// Manages theme, command mappings, mode names, and quick action buttons.
/// Persists all values to shared_preferences and notifies listeners on changes.
class AppSettings extends ChangeNotifier {
  static late final AppSettings _instance;
  late SharedPreferences _prefs;

  // Theme settings
  late ThemeMode _themeMode;
  late Color _accentColor;

  // D-pad command settings
  late String _cmdForward;
  late String _cmdBackward;
  late String _cmdLeft;
  late String _cmdRight;
  late String _cmdStop;
  late String _cmdLatchOpen;
  late String _cmdLatchClose;
  late String _cmdArmUp;
  late String _cmdArmDown;

  // Mode settings
  late List<String> _modeNames;
  late List<String> _modeCmds;

  // Quick action button settings
  late List<QuickAction> _quickActions;

  // Private constructor
  AppSettings._();

  /// Initialize the singleton instance.
  static Future<void> initialize() async {
    _instance = AppSettings._();
    await _instance._initPrefs();
    await _instance.load();
  }

  /// Get the singleton instance.
  static AppSettings get instance => _instance;

  Future<void> _initPrefs() async {
    _prefs = await SharedPreferences.getInstance();
  }

  /// Load all settings from shared_preferences.
  Future<void> load() async {
    _themeMode = ThemeMode.values[_prefs.getInt('themeMode') ?? 0]; // dark = 0
    _accentColor = Color(_prefs.getInt('accentColor') ?? 0xFFFF6D00);

    // D-pad commands
    _cmdForward = _prefs.getString('cmdForward') ?? 'F';
    _cmdBackward = _prefs.getString('cmdBackward') ?? 'B';
    _cmdLeft = _prefs.getString('cmdLeft') ?? 'L';
    _cmdRight = _prefs.getString('cmdRight') ?? 'R';
    _cmdStop = _prefs.getString('cmdStop') ?? 'S';
    _cmdLatchOpen = _prefs.getString('cmdLatchOpen') ?? 'V';
    _cmdLatchClose = _prefs.getString('cmdLatchClose') ?? 'v';
    _cmdArmUp = _prefs.getString('cmdArmUp') ?? 'F';
    _cmdArmDown = _prefs.getString('cmdArmDown') ?? 'B';

    // Mode settings
    _modeNames = _prefs.getStringList('modeNames') ?? ['F1', 'F2', 'F3'];
    _modeCmds = _prefs.getStringList('modeCmds') ?? ['1', '2', '3'];

    // Quick actions
    final List<String>? quickActionJsonList = _prefs.getStringList(
      'quickActions',
    );
    if (quickActionJsonList != null && quickActionJsonList.isNotEmpty) {
      final List<QuickAction> parsedActions = <QuickAction>[];
      for (final String item in quickActionJsonList) {
        try {
          final Object? decoded = jsonDecode(item);
          if (decoded is Map<String, dynamic>) {
            parsedActions.add(QuickAction.fromJson(decoded));
          }
        } catch (_) {
          // Ignore malformed entries and fall back to defaults if needed.
        }
      }
      _quickActions = parsedActions.length == 5
          ? parsedActions
          : _createDefaultQuickActions();
    } else {
      _quickActions = _createDefaultQuickActions();
    }

    notifyListeners();
  }

  /// Save all settings to shared_preferences.
  Future<void> save() async {
    await _prefs.setInt('themeMode', _themeMode.index);
    await _prefs.setInt('accentColor', _accentColor.value);

    await _prefs.setString('cmdForward', _cmdForward);
    await _prefs.setString('cmdBackward', _cmdBackward);
    await _prefs.setString('cmdLeft', _cmdLeft);
    await _prefs.setString('cmdRight', _cmdRight);
    await _prefs.setString('cmdStop', _cmdStop);
    await _prefs.setString('cmdLatchOpen', _cmdLatchOpen);
    await _prefs.setString('cmdLatchClose', _cmdLatchClose);
    await _prefs.setString('cmdArmUp', _cmdArmUp);
    await _prefs.setString('cmdArmDown', _cmdArmDown);

    await _prefs.setStringList('modeNames', _modeNames);
    await _prefs.setStringList('modeCmds', _modeCmds);

    final List<String> quickActionJsonList = _quickActions
        .map((QuickAction action) => jsonEncode(action.toJson()))
        .toList();
    await _prefs.setStringList('quickActions', quickActionJsonList);
  }

  /// Create default quick actions (BTN 1-5 with commands a-e).
  List<QuickAction> _createDefaultQuickActions() {
    return [
      QuickAction(label: 'BTN 1', command: 'a', color: _accentColor),
      QuickAction(label: 'BTN 2', command: 'b', color: _accentColor),
      QuickAction(label: 'BTN 3', command: 'c', color: _accentColor),
      QuickAction(label: 'BTN 4', command: 'd', color: _accentColor),
      QuickAction(label: 'BTN 5', command: 'e', color: _accentColor),
    ];
  }

  // ===== Getters =====

  ThemeMode get themeMode => _themeMode;
  Color get accentColor => _accentColor;

  String get cmdForward => _cmdForward;
  String get cmdBackward => _cmdBackward;
  String get cmdLeft => _cmdLeft;
  String get cmdRight => _cmdRight;
  String get cmdStop => _cmdStop;
  String get cmdLatchOpen => _cmdLatchOpen;
  String get cmdLatchClose => _cmdLatchClose;
  String get cmdArmUp => _cmdArmUp;
  String get cmdArmDown => _cmdArmDown;

  List<String> get modeNames => _modeNames;
  List<String> get modeCmds => _modeCmds;

  List<QuickAction> get quickActions => _quickActions;

  // ===== Setters with auto-save =====

  Future<void> setThemeMode(ThemeMode value) async {
    if (_themeMode == value) return;
    _themeMode = value;
    notifyListeners();
    await save();
  }

  Future<void> setAccentColor(Color value) async {
    if (_accentColor == value) return;
    _accentColor = value;
    notifyListeners();
    await save();
  }

  Future<void> setCmdForward(String value) async {
    if (_cmdForward == value) return;
    _cmdForward = value;
    notifyListeners();
    await save();
  }

  Future<void> setCmdBackward(String value) async {
    if (_cmdBackward == value) return;
    _cmdBackward = value;
    notifyListeners();
    await save();
  }

  Future<void> setCmdLeft(String value) async {
    if (_cmdLeft == value) return;
    _cmdLeft = value;
    notifyListeners();
    await save();
  }

  Future<void> setCmdRight(String value) async {
    if (_cmdRight == value) return;
    _cmdRight = value;
    notifyListeners();
    await save();
  }

  Future<void> setCmdStop(String value) async {
    if (_cmdStop == value) return;
    _cmdStop = value;
    notifyListeners();
    await save();
  }

  Future<void> setCmdLatchOpen(String value) async {
    if (_cmdLatchOpen == value) return;
    _cmdLatchOpen = value;
    notifyListeners();
    await save();
  }

  Future<void> setCmdLatchClose(String value) async {
    if (_cmdLatchClose == value) return;
    _cmdLatchClose = value;
    notifyListeners();
    await save();
  }

  Future<void> setCmdArmUp(String value) async {
    if (_cmdArmUp == value) return;
    _cmdArmUp = value;
    notifyListeners();
    await save();
  }

  Future<void> setCmdArmDown(String value) async {
    if (_cmdArmDown == value) return;
    _cmdArmDown = value;
    notifyListeners();
    await save();
  }

  Future<void> setModeName(int modeIndex, String value) async {
    if (modeIndex < 0 || modeIndex >= _modeNames.length) return;
    if (_modeNames[modeIndex] == value) return;
    _modeNames[modeIndex] = value;
    notifyListeners();
    await save();
  }

  Future<void> setModeCmd(int modeIndex, String value) async {
    if (modeIndex < 0 || modeIndex >= _modeCmds.length) return;
    if (_modeCmds[modeIndex] == value) return;
    _modeCmds[modeIndex] = value;
    notifyListeners();
    await save();
  }

  Future<void> setQuickAction(int index, QuickAction value) async {
    if (index < 0 || index >= _quickActions.length) return;
    _quickActions[index] = value;
    notifyListeners();
    await save();
  }

  Future<void> setQuickActionLabel(int index, String value) async {
    if (index < 0 || index >= _quickActions.length) return;
    _quickActions[index].label = value;
    notifyListeners();
    await save();
  }

  Future<void> setQuickActionCommand(int index, String value) async {
    if (index < 0 || index >= _quickActions.length) return;
    _quickActions[index].command = value;
    notifyListeners();
    await save();
  }

  Future<void> setQuickActionColor(int index, Color value) async {
    if (index < 0 || index >= _quickActions.length) return;
    _quickActions[index].color = value;
    notifyListeners();
    await save();
  }

  Future<void> setQuickActionHoldToActivate(int index, bool value) async {
    if (index < 0 || index >= _quickActions.length) return;
    _quickActions[index].holdToActivate = value;
    notifyListeners();
    await save();
  }

  Future<void> setQuickActions(List<QuickAction> values) async {
    _quickActions = values;
    notifyListeners();
    await save();
  }

  /// Returns true if the string is empty or exactly one printable ASCII character.
  static bool isPrintableAsciiCommand(String value) {
    if (value.isEmpty) return true;
    if (value.length != 1) return false;
    final int codeUnit = value.codeUnitAt(0);
    return codeUnit >= 32 && codeUnit <= 126;
  }
}
