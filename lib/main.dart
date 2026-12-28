import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/repositories/match_repository.dart';
import 'data/services/local_storage_service.dart';
import 'ui/core/theme/app_theme.dart';
import 'ui/features/match/view_models/match_view_model.dart';
import 'ui/features/scoreboard/views/scoreboard_screen.dart';
import 'ui/features/setup/views/setup_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final storage = LocalStorageService(prefs);
  final repository = MatchRepository(storageService: storage);
  final viewModel = MatchViewModel(repository: repository);

  unawaited(viewModel.loadCurrentAppVersion());
  unawaited(viewModel.checkForUpdates(silent: true));

  runApp(BeedoApp(viewModel: viewModel));
}

class BeedoApp extends StatelessWidget {
  const BeedoApp({super.key, required this.viewModel});

  final MatchViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final isDark = viewModel.isDarkMode;
        final overlayStyle = isDark
            ? const SystemUiOverlayStyle(
                statusBarColor: Colors.transparent,
                statusBarIconBrightness: Brightness.light,
                systemNavigationBarColor: Color(0xFF142620),
                systemNavigationBarIconBrightness: Brightness.light,
              )
            : const SystemUiOverlayStyle(
                statusBarColor: Colors.transparent,
                statusBarIconBrightness: Brightness.dark,
                systemNavigationBarColor: Color(0xFFFFFFFF),
                systemNavigationBarIconBrightness: Brightness.dark,
              );

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: overlayStyle,
          child: MaterialApp(
            title: 'Beedo Score',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: viewModel.themeMode,
            locale: const Locale('ar'),
            supportedLocales: const [Locale('ar')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            builder: (context, child) {
              return Directionality(
                textDirection: TextDirection.rtl,
                child: child ?? const SizedBox.shrink(),
              );
            },
            home: AnimatedSwitcher(
              duration: const Duration(milliseconds: 260),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              child: viewModel.hasActiveMatch
                  ? ScoreboardScreen(
                      key: const ValueKey('scoreboard_screen'),
                      viewModel: viewModel,
                    )
                  : SetupScreen(
                      key: const ValueKey('setup_screen'),
                      viewModel: viewModel,
                    ),
            ),
          ),
        );
      },
    );
  }
}
