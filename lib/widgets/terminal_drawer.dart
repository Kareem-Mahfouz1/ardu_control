import 'package:flutter/material.dart';
import 'dart:async';

import '../core/bt_scope.dart';
import '../core/theme.dart';
import '../services/bluetooth_service.dart';

/// Right-side drawer used for terminal/serial log controls.
class TerminalDrawer extends StatefulWidget {
  const TerminalDrawer({super.key});

  static const double kWidth = 300;

  @override
  State<TerminalDrawer> createState() => _TerminalDrawerState();
}

class _TerminalDrawerState extends State<TerminalDrawer> {
  static const int _maxLines = 200;

  BtService? _boundBt;
  final ScrollController _scrollController = ScrollController();
  final List<_TerminalLine> _lines = <_TerminalLine>[];
  StreamSubscription<String>? _incomingSubscription;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final BtService bt = BtScope.of(context);
    if (_boundBt != bt) {
      _incomingSubscription?.cancel();
      _boundBt = bt;
      _incomingSubscription = bt.incomingData.listen(_onIncomingLine);
    }
  }

  void _onIncomingLine(String line) {
    setState(() {
      _lines.add(_TerminalLine(timestamp: DateTime.now(), message: line));
      if (_lines.length > _maxLines) {
        _lines.removeRange(0, _lines.length - _maxLines);
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
      );
    });
  }

  void _clearLines() {
    setState(_lines.clear);
  }

  @override
  void dispose() {
    _incomingSubscription?.cancel();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: TerminalDrawer.kWidth,
      backgroundColor: const Color(0xFF050505),
      child: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 8, 8),
              child: Row(
                children: <Widget>[
                  Text(
                    'Terminal',
                    style: AppColors.terminalTextStyle.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                  const Spacer(),
                  ElevatedButton.icon(
                    onPressed: _clearLines,
                    icon: const Icon(Icons.clear_all, size: 16),
                    label: const Text('Clear'),
                    style: ElevatedButton.styleFrom(
                      foregroundColor: Theme.of(context).colorScheme.primary,
                      backgroundColor: Colors.transparent,
                      side: BorderSide(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: Color(0x2232D7E2)),
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                itemCount: _lines.length,
                itemBuilder: (BuildContext context, int index) {
                  final _TerminalLine line = _lines[index];
                  final String upper = line.message.toUpperCase();
                  final bool isError =
                      upper.contains('ERR') || upper.contains('FAIL');
                  final bool isOk = upper.contains('OK');

                  final Color messageColor = isError
                      ? const Color(0xFFFF6B6B)
                      : isOk
                      ? const Color(0xFF5CFF9D)
                      : Colors.white;

                  final Color bgColor = isError
                      ? const Color(0x26FF0000)
                      : isOk
                      ? const Color(0x2622C55E)
                      : Colors.transparent;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 4),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: bgColor,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          '[${_formatTime(line.timestamp)}] ',
                          style: AppColors.terminalTextStyle.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            line.message,
                            style: AppColors.terminalTextStyle.copyWith(
                              color: messageColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime dt) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(dt.hour)}:${two(dt.minute)}:${two(dt.second)}';
  }
}

class _TerminalLine {
  const _TerminalLine({required this.timestamp, required this.message});

  final DateTime timestamp;
  final String message;
}
