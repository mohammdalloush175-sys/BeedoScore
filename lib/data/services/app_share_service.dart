import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

enum ShareAppResult {
  sharedApk,
  sharedLink,
  copiedLinkFallback,
  failed,
}

/// Handles sharing the installed Android APK directly, opening the native iOS
/// share sheet for the Beedo Score download page, and opening developer links.
class AppShareService {
  const AppShareService();

  static const MethodChannel _channel =
      MethodChannel('com.beedo.beedo_score/share');

  static final Uri developerAppsUri =
      Uri.parse('https://mohammd-apps.web.app/apps/');

  static final Uri appPageUri =
      Uri.parse('https://mohammd-apps.web.app/apps/beedo-score/');

  bool get supportsApkShare =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<ShareAppResult> shareApp() async {
    if (supportsApkShare) {
      try {
        final ok = await _channel.invokeMethod<bool>('shareApk');
        return ok == true ? ShareAppResult.sharedApk : ShareAppResult.failed;
      } catch (_) {
        return ShareAppResult.failed;
      }
    }

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
      try {
        final ok = await _channel.invokeMethod<bool>('shareLink', {
          'text': 'جرّب تطبيق بيدو سكور (Beedo Score) لحساب نقاط لعبة بيدو:',
          'url': appPageUri.toString(),
        });
        if (ok == true) {
          return ShareAppResult.sharedLink;
        }
      } catch (_) {
        // Fall through to clipboard fallback if native sheet fails.
      }
    }

    // Fallback for Web/desktop preview or if native share sheet is unavailable.
    try {
      await Clipboard.setData(
        ClipboardData(
          text:
              'جرّب تطبيق بيدو سكور (Beedo Score) لحساب نقاط لعبة بيدو:\n${appPageUri.toString()}',
        ),
      );
      return ShareAppResult.copiedLinkFallback;
    } catch (_) {
      return ShareAppResult.failed;
    }
  }

  Future<bool> openDeveloperApps() async {
    try {
      return await launchUrl(
        developerAppsUri,
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      return false;
    }
  }
}
