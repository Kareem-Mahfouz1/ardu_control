import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';

import 'core/app_settings.dart';
import 'core/bt_scope.dart';
import 'core/theme.dart';
import 'screens/home_screen.dart';
import 'services/bluetooth_service.dart';

Future<void> main() async {
  final WidgetsBinding widgetsBinding =
      WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  // Keep ArduControl in immersive full-screen mode.
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  // ArduControl runs only in landscape mode.
  await SystemChrome.setPreferredOrientations(<DeviceOrientation>[
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  // Initialize AppSettings before running the app.
  await AppSettings.initialize();
  FlutterNativeSplash.remove();

  runApp(const ArduControlBootstrap());
}

class ArduControlBootstrap extends StatefulWidget {
  const ArduControlBootstrap({super.key});

  @override
  State<ArduControlBootstrap> createState() => _ArduControlBootstrapState();
}

class _ArduControlBootstrapState extends State<ArduControlBootstrap> {
  late final BtService _bt;

  @override
  void initState() {
    super.initState();
    _bt = BtService();
  }

  @override
  void dispose() {
    _bt.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(1280, 720),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (_, __) {
        return BtScope(
          bt: _bt,
          child: ListenableBuilder(
            listenable: AppSettings.instance,
            builder: (BuildContext context, _) {
              final AppSettings settings = AppSettings.instance;
              return MaterialApp(
                title: 'ArduControl',
                debugShowCheckedModeBanner: false,
                theme: AppTheme.buildTheme(
                  settings.accentColor,
                  Brightness.light,
                ),
                darkTheme: AppTheme.buildTheme(
                  settings.accentColor,
                  Brightness.dark,
                ),
                themeMode: settings.themeMode,
                home: const HomeScreen(),
              );
            },
          ),
        );
      },
    );
  }
}
