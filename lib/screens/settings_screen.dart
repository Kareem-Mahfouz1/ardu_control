import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../core/app_settings.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final List<TextEditingController> _dPadControllers;
  late final List<TextEditingController> _modeNameControllers;
  late final List<TextEditingController> _modeCmdControllers;
  late final List<TextEditingController> _quickLabelControllers;
  late final List<TextEditingController> _quickCommandControllers;

  @override
  void initState() {
    super.initState();
    final AppSettings settings = AppSettings.instance;

    _dPadControllers = <TextEditingController>[
      TextEditingController(text: settings.cmdForward),
      TextEditingController(text: settings.cmdBackward),
      TextEditingController(text: settings.cmdLeft),
      TextEditingController(text: settings.cmdRight),
      TextEditingController(text: settings.cmdStop),
      TextEditingController(text: settings.cmdLatchOpen),
      TextEditingController(text: settings.cmdLatchClose),
      TextEditingController(text: settings.cmdArmUp),
      TextEditingController(text: settings.cmdArmDown),
    ];

    _modeNameControllers = List<TextEditingController>.generate(
      settings.modeNames.length,
      (int index) => TextEditingController(text: settings.modeNames[index]),
    );
    _modeCmdControllers = List<TextEditingController>.generate(
      settings.modeCmds.length,
      (int index) => TextEditingController(text: settings.modeCmds[index]),
    );

    _quickLabelControllers = List<TextEditingController>.generate(
      settings.quickActions.length,
      (int index) =>
          TextEditingController(text: settings.quickActions[index].label),
    );
    _quickCommandControllers = List<TextEditingController>.generate(
      settings.quickActions.length,
      (int index) =>
          TextEditingController(text: settings.quickActions[index].command),
    );
  }

  @override
  void dispose() {
    for (final TextEditingController controller in _dPadControllers) {
      controller.dispose();
    }
    for (final TextEditingController controller in _modeNameControllers) {
      controller.dispose();
    }
    for (final TextEditingController controller in _modeCmdControllers) {
      controller.dispose();
    }
    for (final TextEditingController controller in _quickLabelControllers) {
      controller.dispose();
    }
    for (final TextEditingController controller in _quickCommandControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  InputDecoration _fieldDecoration(
    BuildContext context, {
    required bool valid,
  }) {
    final ThemeData theme = Theme.of(context);
    final Color borderColor = valid
        ? theme.colorScheme.primary
        : theme.colorScheme.error;

    return InputDecoration(
      isDense: true,
      counterText: '',
      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: borderColor.withValues(alpha: 0.55)),
        borderRadius: BorderRadius.circular(10),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: borderColor, width: 1.6),
        borderRadius: BorderRadius.circular(10),
      ),
      border: OutlineInputBorder(
        borderSide: BorderSide(color: borderColor.withValues(alpha: 0.55)),
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }

  Widget _buildSectionCard({required String title, required Widget child}) {
    return Card(
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }

  Future<void> _showColorPickerDialog({
    required BuildContext context,
    required String title,
    required Color initialColor,
    required ValueChanged<Color> onConfirm,
  }) async {
    Color selectedColor = initialColor;

    await showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(title),
          content: StatefulBuilder(
            builder: (BuildContext context, StateSetter setDialogState) {
              return ColorPicker(
                pickerColor: selectedColor,
                onColorChanged: (Color color) {
                  setDialogState(() {
                    selectedColor = color;
                  });
                },
                enableAlpha: false,
                labelTypes: [],
                displayThumbColor: true,
                colorPickerWidth: 400.w,
                pickerAreaBorderRadius: BorderRadius.circular(10),
                pickerAreaHeightPercent: 0.75,
              );
            },
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                onConfirm(selectedColor);
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Confirm'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildCommandField({
    required BuildContext context,
    required TextEditingController controller,
    required ValueChanged<String> onValidChanged,
    double width = 68,
  }) {
    final bool valid = AppSettings.isPrintableAsciiCommand(controller.text);

    return SizedBox(
      width: width,
      child: TextField(
        controller: controller,
        maxLength: 1,
        textAlign: TextAlign.center,
        textCapitalization: TextCapitalization.none,
        autocorrect: false,
        enableSuggestions: false,
        inputFormatters: <TextInputFormatter>[
          LengthLimitingTextInputFormatter(1),
        ],
        style: const TextStyle(fontFamily: 'monospace'),
        decoration: _fieldDecoration(context, valid: valid),
        onChanged: (String value) {
          setState(() {});
          if (AppSettings.isPrintableAsciiCommand(value)) {
            onValidChanged(value);
          }
        },
      ),
    );
  }

  Widget _buildTextField({
    required BuildContext context,
    required TextEditingController controller,
    required ValueChanged<String> onChanged,
    int maxLength = 10,
  }) {
    return TextField(
      controller: controller,
      maxLength: maxLength,
      textCapitalization: TextCapitalization.none,
      autocorrect: false,
      enableSuggestions: false,
      inputFormatters: <TextInputFormatter>[
        LengthLimitingTextInputFormatter(maxLength),
      ],
      decoration: _fieldDecoration(context, valid: true),
      onChanged: (String value) {
        setState(() {});
        onChanged(value);
      },
    );
  }

  Widget _buildColorDot(Color color) {
    return Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        border: Border.all(color: Colors.white24),
      ),
    );
  }

  Widget _buildQuickActionRow(BuildContext context, int index) {
    final AppSettings settings = AppSettings.instance;
    final QuickAction action = settings.quickActions[index];

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: <Widget>[
          InkWell(
            onTap: () async {
              await _showColorPickerDialog(
                context: context,
                title: 'Quick Action Color',
                initialColor: action.color,
                onConfirm: (Color color) => unawaited(
                  AppSettings.instance.setQuickActionColor(index, color),
                ),
              );
            },
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: _buildColorDot(action.color),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _buildTextField(
              context: context,
              controller: _quickLabelControllers[index],
              maxLength: 16,
              onChanged: (String value) => unawaited(
                AppSettings.instance.setQuickActionLabel(index, value),
              ),
            ),
          ),
          const SizedBox(width: 10),
          _buildCommandField(
            context: context,
            controller: _quickCommandControllers[index],
            onValidChanged: (String value) => unawaited(
              AppSettings.instance.setQuickActionCommand(index, value),
            ),
            width: 64,
          ),
          const SizedBox(width: 10),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Text('Hold'),
              Switch(
                value: action.holdToActivate,
                onChanged: (bool value) => unawaited(
                  AppSettings.instance.setQuickActionHoldToActivate(
                    index,
                    value,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildModeRow(BuildContext context, int index) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 62,
            child: Text(
              'Mode ${index + 1}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildTextField(
              context: context,
              controller: _modeNameControllers[index],
              onChanged: (String value) =>
                  unawaited(AppSettings.instance.setModeName(index, value)),
            ),
          ),
          const SizedBox(width: 12),
          _buildCommandField(
            context: context,
            controller: _modeCmdControllers[index],
            onValidChanged: (String value) =>
                unawaited(AppSettings.instance.setModeCmd(index, value)),
            width: 72,
          ),
        ],
      ),
    );
  }

  Widget _buildCommandTile(
    BuildContext context,
    String label,
    TextEditingController controller,
    Future<void> Function(String value) setter,
  ) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      trailing: _buildCommandField(
        context: context,
        controller: controller,
        onValidChanged: (String value) => unawaited(setter(value)),
        width: 72,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppSettings.instance,
      builder: (BuildContext context, _) {
        final AppSettings settings = AppSettings.instance;
        return Scaffold(
          appBar: AppBar(title: const Text('Settings')),
          body: SafeArea(
            top: false,
            child: ListView(
              padding: EdgeInsets.fromLTRB(16, 16, 100.w, 16),
              children: <Widget>[
                _buildSectionCard(
                  title: 'Appearance',
                  child: Column(
                    children: <Widget>[
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Theme'),
                        trailing: SegmentedButton<ThemeMode>(
                          segments: const <ButtonSegment<ThemeMode>>[
                            ButtonSegment<ThemeMode>(
                              value: ThemeMode.dark,
                              label: Text('Dark'),
                              icon: Icon(Icons.dark_mode),
                            ),
                            ButtonSegment<ThemeMode>(
                              value: ThemeMode.light,
                              label: Text('Light'),
                              icon: Icon(Icons.light_mode),
                            ),
                          ],
                          selected: <ThemeMode>{settings.themeMode},
                          onSelectionChanged: (Set<ThemeMode> selected) {
                            if (selected.isNotEmpty) {
                              unawaited(
                                AppSettings.instance.setThemeMode(
                                  selected.first,
                                ),
                              );
                            }
                          },
                        ),
                      ),
                      const SizedBox(height: 8),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Accent Color'),
                        trailing: InkWell(
                          onTap: () {
                            _showColorPickerDialog(
                              context: context,
                              title: 'Accent Color',
                              initialColor: settings.accentColor,
                              onConfirm: (Color color) => unawaited(
                                AppSettings.instance.setAccentColor(color),
                              ),
                            );
                          },
                          borderRadius: BorderRadius.circular(22),
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: _buildColorDot(settings.accentColor),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _buildSectionCard(
                  title: 'D-pad Commands',
                  child: Column(
                    children: <Widget>[
                      _buildCommandTile(
                        context,
                        'Forward',
                        _dPadControllers[0],
                        AppSettings.instance.setCmdForward,
                      ),
                      _buildCommandTile(
                        context,
                        'Backward',
                        _dPadControllers[1],
                        AppSettings.instance.setCmdBackward,
                      ),
                      _buildCommandTile(
                        context,
                        'Left',
                        _dPadControllers[2],
                        AppSettings.instance.setCmdLeft,
                      ),
                      _buildCommandTile(
                        context,
                        'Right',
                        _dPadControllers[3],
                        AppSettings.instance.setCmdRight,
                      ),
                      _buildCommandTile(
                        context,
                        'Stop (on no command)',
                        _dPadControllers[4],
                        AppSettings.instance.setCmdStop,
                      ),
                      _buildCommandTile(
                        context,
                        'Latch Open',
                        _dPadControllers[5],
                        AppSettings.instance.setCmdLatchOpen,
                      ),
                      _buildCommandTile(
                        context,
                        'Latch Close',
                        _dPadControllers[6],
                        AppSettings.instance.setCmdLatchClose,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _buildSectionCard(
                  title: 'Mode Tabs',
                  child: Column(
                    children: <Widget>[
                      _buildModeRow(context, 0),
                      _buildModeRow(context, 1),
                      _buildModeRow(context, 2),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _buildSectionCard(
                  title: 'Quick Actions',
                  child: Column(
                    children: List<Widget>.generate(
                      settings.quickActions.length,
                      (int index) => _buildQuickActionRow(context, index),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
