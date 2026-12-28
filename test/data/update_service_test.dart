import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:beedo_score/data/services/update_service.dart';
import 'package:beedo_score/domain/models/app_update_info.dart';

void main() {
  group('UpdateService', () {
    test('detects available update when remote versionCode is higher', () async {
      final client = MockClient((_) async {
        return http.Response.bytes(
          utf8.encode(jsonEncode({
            'versionCode': 2,
            'versionName': '1.1.0',
            'publishedAt': '2026-12-29',
            'downloadUrl':
                'https://github.com/mohammdalloush175-sys/BeedoScore/releases/download/v1.1.0/Beedo-Score.apk',
            'iosDownloadUrl':
                'https://github.com/mohammdalloush175-sys/BeedoScore/releases/download/v1.1.0/Beedo-Score-iOS.ipa',
            'downloadPageUrl': '/apps/beedo-score/',
            'releaseNotes': 'تحسينات جديدة',
          })),
          200,
        );
      });

      final service = UpdateService(
        httpClient: client,
        currentVersionReader: () async =>
            const CurrentAppVersion(versionName: '1.0.0', versionCode: 1),
      );

      final result = await service.checkForUpdate();
      expect(result.status, UpdateCheckStatus.updateAvailable);
      expect(result.hasUpdate, isTrue);
      expect(result.remoteInfo?.versionName, '1.1.0');
      expect(
        result.remoteInfo?.iosDownloadUrl,
        'https://github.com/mohammdalloush175-sys/BeedoScore/releases/download/v1.1.0/Beedo-Score-iOS.ipa',
      );
      expect(
        result.remoteInfo?.resolvedUpdatePageUri.toString(),
        'https://mohammd-apps.web.app/apps/beedo-score/',
      );
    });

    test('reports upToDate when versions match', () async {
      final client = MockClient((_) async {
        return http.Response.bytes(
          utf8.encode(jsonEncode({
            'versionCode': 1,
            'versionName': '1.0.0',
            'publishedAt': '2026-12-28',
            'downloadUrl':
                'https://github.com/mohammdalloush175-sys/BeedoScore/releases/download/v1.0.0/Beedo-Score.apk',
            'downloadPageUrl': '/apps/beedo-score/',
            'releaseNotes': 'الإصدار الأول',
          })),
          200,
        );
      });

      final service = UpdateService(
        httpClient: client,
        currentVersionReader: () async =>
            const CurrentAppVersion(versionName: '1.0.0', versionCode: 1),
      );

      final result = await service.checkForUpdate();
      expect(result.status, UpdateCheckStatus.upToDate);
      expect(result.hasUpdate, isFalse);
    });

    test('handles offline or server error cleanly without throwing', () async {
      final client = MockClient((_) async => http.Response('Not Found', 404));

      final service = UpdateService(
        httpClient: client,
        currentVersionReader: () async =>
            const CurrentAppVersion(versionName: '1.0.0', versionCode: 1),
      );

      final result = await service.checkForUpdate();
      expect(result.status, UpdateCheckStatus.error);
      expect(result.hasUpdate, isFalse);
    });

    test('compares semver properly when versionCode is equal', () {
      const current = CurrentAppVersion(versionName: '1.0.0', versionCode: 1);
      const newerRemote = AppUpdateInfo(
        versionCode: 1,
        versionName: '1.0.1',
        publishedAt: '2026-12-29',
        downloadUrl: '',
        downloadPageUrl: '/apps/beedo-score/',
        releaseNotes: '',
      );
      expect(
        UpdateService.isRemoteNewer(current: current, remote: newerRemote),
        isTrue,
      );
    });
  });
}
