import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../domain/models/app_update_info.dart';

enum UpdateCheckStatus {
  idle,
  checking,
  upToDate,
  updateAvailable,
  error,
}

class CurrentAppVersion {
  const CurrentAppVersion({
    required this.versionName,
    required this.versionCode,
  });

  final String versionName;
  final int versionCode;
}

class UpdateCheckResult {
  const UpdateCheckResult({
    required this.status,
    required this.currentVersion,
    this.remoteInfo,
    this.errorMessage,
  });

  final UpdateCheckStatus status;
  final CurrentAppVersion currentVersion;
  final AppUpdateInfo? remoteInfo;
  final String? errorMessage;

  bool get hasUpdate => status == UpdateCheckStatus.updateAvailable;
}

typedef CurrentVersionReader = Future<CurrentAppVersion> Function();

/// Lightweight HTTP update checker reading from Mohammd Apps (`update.json`),
/// with zero Firebase SDK dependency.
class UpdateService {
  UpdateService({
    http.Client? httpClient,
    CurrentVersionReader? currentVersionReader,
    Uri? updateJsonUri,
  })  : _httpClient = httpClient ?? http.Client(),
        _currentVersionReader = currentVersionReader ?? _readPackageVersion,
        _updateJsonUri = updateJsonUri ?? defaultUpdateJsonUri;

  static final Uri defaultUpdateJsonUri = Uri.parse(
    'https://mohammd-apps.web.app/apps/beedo-score/update.json',
  );

  static const Duration _timeout = Duration(seconds: 8);

  final http.Client _httpClient;
  final CurrentVersionReader _currentVersionReader;
  final Uri _updateJsonUri;

  static Future<CurrentAppVersion> _readPackageVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      final code = int.tryParse(info.buildNumber.trim()) ?? 1;
      final name = info.version.trim().isEmpty ? '1.0.0' : info.version.trim();
      return CurrentAppVersion(versionName: name, versionCode: code);
    } catch (_) {
      return const CurrentAppVersion(versionName: '1.0.0', versionCode: 1);
    }
  }

  Future<CurrentAppVersion> getCurrentVersion() => _currentVersionReader();

  Future<UpdateCheckResult> checkForUpdate() async {
    final current = await _currentVersionReader();

    try {
      final response = await _httpClient.get(
        _updateJsonUri,
        headers: const {
          'Accept': 'application/json',
          'Cache-Control': 'no-cache',
        },
      ).timeout(_timeout);

      if (response.statusCode != 200) {
        return UpdateCheckResult(
          status: UpdateCheckStatus.error,
          currentVersion: current,
          errorMessage: 'HTTP ${response.statusCode}',
        );
      }

      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Invalid JSON root');
      }

      final remote = AppUpdateInfo.fromJson(decoded);
      final isNewer = isRemoteNewer(current: current, remote: remote);

      return UpdateCheckResult(
        status: isNewer
            ? UpdateCheckStatus.updateAvailable
            : UpdateCheckStatus.upToDate,
        currentVersion: current,
        remoteInfo: remote,
      );
    } catch (e) {
      return UpdateCheckResult(
        status: UpdateCheckStatus.error,
        currentVersion: current,
        errorMessage: e.toString(),
      );
    }
  }

  /// Opens the Beedo Score page on Mohammd Apps (`https://mohammd-apps.web.app/apps/beedo-score/`).
  Future<bool> openUpdatePage(AppUpdateInfo? remoteInfo) async {
    final uri = remoteInfo?.resolvedUpdatePageUri ??
        Uri.parse(AppUpdateInfo.defaultPageUrl);
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  /// Returns true when [remote] is strictly newer than [current].
  static bool isRemoteNewer({
    required CurrentAppVersion current,
    required AppUpdateInfo remote,
  }) {
    if (remote.versionCode > current.versionCode) return true;
    if (remote.versionCode < current.versionCode) return false;
    return _compareSemver(remote.versionName, current.versionName) > 0;
  }

  static int _compareSemver(String a, String b) {
    final aParts = _parseSemverParts(a);
    final bParts = _parseSemverParts(b);
    final maxLen = aParts.length > bParts.length ? aParts.length : bParts.length;
    for (var i = 0; i < maxLen; i++) {
      final av = i < aParts.length ? aParts[i] : 0;
      final bv = i < bParts.length ? bParts[i] : 0;
      if (av != bv) return av.compareTo(bv);
    }
    return 0;
  }

  static List<int> _parseSemverParts(String version) {
    final clean = version.trim().replaceFirst(RegExp(r'^[vV]'), '').split('+').first;
    return clean
        .split('.')
        .map((part) => int.tryParse(part.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0)
        .toList(growable: false);
  }
}
