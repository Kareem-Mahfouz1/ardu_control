import 'package:flutter/widgets.dart';

import '../services/bluetooth_service.dart';

/// Inherited scope that provides a shared [BtService] instance.
class BtScope extends InheritedWidget {
  const BtScope({super.key, required this.bt, required super.child});

  final BtService bt;

  static BtService of(BuildContext context) {
    final BtScope? scope = context
        .dependOnInheritedWidgetOfExactType<BtScope>();
    assert(scope != null, 'BtScope not found above this widget.');
    return scope!.bt;
  }

  @override
  bool updateShouldNotify(covariant BtScope oldWidget) {
    return oldWidget.bt != bt;
  }
}
