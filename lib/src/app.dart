import 'package:adaptive_theme/adaptive_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'config/utils/managers/app_constants.dart';
import 'data/local/localData_cubit/local_data_cubit.dart';
import 'domain/NaviController.dart';
import 'presentation/Cubits/theme_bloc/theme_bloc.dart';
import 'presentation/Cubits/theme_bloc/theme_event.dart';
import 'presentation/Modules/Theme/theme_reveal.dart';

class MyApp extends StatelessWidget {
  final bool startDark;
  const MyApp({super.key, this.startDark = false});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => LocalDataCubit()),
        BlocProvider(create: (context) {
          final bloc = ThemeBloc();
          if (startDark) bloc.add(ThemeEventChange(ThemeEventType.toggleDark));
          return bloc;
        }),
      ],
      child: BlocBuilder<ThemeBloc, ThemeState>(
        builder: (context, state) {
          return AdaptiveTheme(
            light: ThemeState.lightTheme.themeData,
            dark: ThemeState.darkTheme.themeData,
            debugShowFloatingThemeButton: false,
            initial: AdaptiveThemeMode.light,
            builder: (theme, darkTheme) => MaterialApp(
              debugShowCheckedModeBanner: false,
              title: AppConstants.appTitle,
              theme: state.themeData,
              themeAnimationDuration: Duration.zero,
              builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
                  value: (state.themeData.brightness == Brightness.dark
                          ? SystemUiOverlayStyle.light
                          : SystemUiOverlayStyle.dark)
                      .copyWith(statusBarColor: Colors.transparent),
                  child: RepaintBoundary(
                      key: ThemeReveal.boundaryKey,
                      child: child ?? const SizedBox.shrink())),
              home: const NavigationController(),
            ),
          );
        },
      ),
    );
  }
}
