import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:beedo_score/data/repositories/match_repository.dart';
import 'package:beedo_score/data/services/local_storage_service.dart';
import 'package:beedo_score/data/services/update_service.dart';
import 'package:beedo_score/main.dart';
import 'package:beedo_score/ui/features/match/view_models/match_view_model.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Full Beedo RTL flow: setup, doubled round, withdrawal, and undo',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repo = MatchRepository(storageService: LocalStorageService(prefs));
    final mockUpdateService = UpdateService(
      httpClient: MockClient((_) async {
        return http.Response.bytes(
          utf8.encode(jsonEncode({
            'versionCode': 2,
            'versionName': '1.1.0',
            'publishedAt': '2026-12-29',
            'downloadUrl':
                'https://github.com/mohammdalloush175-sys/BeedoScore/releases/download/v1.1.0/Beedo-Score.apk',
            'downloadPageUrl': '/apps/beedo-score/',
            'releaseNotes': 'تحديث تجريبي',
          })),
          200,
        );
      }),
      currentVersionReader: () async =>
          const CurrentAppVersion(versionName: '1.0.0', versionCode: 1),
    );
    final vm = MatchViewModel(
      repository: repo,
      updateService: mockUpdateService,
    );

    await tester.pumpWidget(BeedoApp(viewModel: vm));
    await tester.pumpAndSettle();

    // Setup screen renders in Arabic
    expect(find.text('بيدو'), findsOneWidget);

    // Add 3 players
    for (final name in ['أحمد', 'سامي', 'ليلى']) {
      await tester.enterText(find.byType(TextField), name);
      await tester.tap(find.byIcon(Icons.add_rounded).first);
      await tester.pumpAndSettle();
    }

    expect(find.text('ابدأ اللعبة'), findsOneWidget);
    await tester.tap(find.text('ابدأ اللعبة'));
    await tester.pumpAndSettle();

    // Scoreboard renders Round 1
    expect(find.text('الجولة 1'), findsOneWidget);
    expect(find.text('أحمد'), findsOneWidget);
    expect(find.text('سامي'), findsOneWidget);
    expect(find.text('ليلى'), findsOneWidget);

    // Withdraw ليلى (last withdraw chip)
    await tester.tap(find.text('انسحاب').last);
    await tester.pumpAndSettle();
    expect(find.text('منسحب'), findsOneWidget);

    // Select أحمد as winner & toggle دبل ×2
    await tester.tap(find.text('أحمد'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('دبل ×2'));
    await tester.pumpAndSettle();

    // Live delta previews should show +2, -2, 0
    expect(find.text('+2'), findsOneWidget);
    expect(find.text('-2'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);

    // Confirm round
    await tester.tap(find.text('اعتماد الجولة'));
    await tester.pumpAndSettle();

    expect(find.text('الجولة 2'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    expect(find.text('8'), findsOneWidget);
    expect(find.text('10'), findsOneWidget);

    // Undo restores Round 1 and all scores back to 10
    await tester.tap(find.text('تراجع'));
    await tester.pumpAndSettle();
    expect(find.text('الجولة 1'), findsOneWidget);
    expect(find.text('10'), findsNWidgets(3));

    // Open Settings sheet from Scoreboard and verify all required items + theme toggle + updates
    await tester.tap(find.byIcon(Icons.settings_rounded));
    await tester.pumpAndSettle();
    expect(find.text('الإعدادات'), findsOneWidget);
    expect(find.text('الوضع الليلي'), findsOneWidget);
    expect(find.text('الوضع النهاري'), findsOneWidget);
    expect(find.text('التحديثات'), findsOneWidget);
    expect(find.text('تحقق الآن'), findsOneWidget);
    expect(find.text('مشاركة التطبيق'), findsOneWidget);
    expect(find.text('تطبيقات أخرى من تطويري'), findsOneWidget);
    expect(find.text('Developed by Mohammd Alloush'), findsOneWidget);

    // Check for updates manually and verify available update UI renders
    await tester.tap(find.text('تحقق الآن'));
    await tester.pumpAndSettle();
    expect(find.text('تحديث من تطبيقات محمد (v1.1.0)'), findsOneWidget);
    expect(find.text('تحديث تجريبي'), findsOneWidget);

    // Switch to Light Mode and verify ViewModel + Repository persist it
    expect(vm.isDarkMode, isTrue);
    await tester.tap(find.text('الوضع النهاري'));
    await tester.pumpAndSettle();
    expect(vm.isDarkMode, isFalse);
    expect(repo.loadIsDarkMode(), isFalse);
  });
}
