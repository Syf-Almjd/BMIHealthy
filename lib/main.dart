import 'package:device_preview/device_preview.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'src/app.dart';
import 'src/config/bloc_observer.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Bloc.observer = MyBlocObserver();
  MobileAds.instance.initialize();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  var startDark = false;
  try {
    startDark = (await SharedPreferences.getInstance()).getBool('dark_mode') ?? false;
  } catch (_) {}

  runApp(
    DevicePreview(
      // Device frame only when asked for: flutter run --dart-define=DEVICE_PREVIEW=true
      enabled: !kReleaseMode && const bool.fromEnvironment('DEVICE_PREVIEW'),
      builder: (context) => MyApp(startDark: startDark),
    ),
  );
}
