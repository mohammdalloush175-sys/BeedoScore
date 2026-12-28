import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

enum ShareAppResult {
  sharedApk,
  copiedLinkFallback,
  failed,
}

/// Handles sharing the installed Android APK directly and opening developer links.
class AppShareService {
  const AppShareService();

  static const MethodChannel _channel =
      MethodChannel('com.beedo.beedo_score/share');

  static final Uri developerAppsUri =
      Uri.parse('https://mohammd-apps.web.app/apps/');

  Future<ShareAppResult> shareApp() async {
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      try {
        final ok = await _channel.invokeMethod<bool>('shareApk');
        return ok == true ? ShareAppResult.sharedApk : ShareAppResult.failed;
      } catch (_) {
        return ShareAppResult.failed;
      }
    }

    // Fallback for Web/desktop preview where there is no local APK file.
    try {
      await Clipboard.setData(
        ClipboardData(
          text: 'جرّب تطبيق بيدو لحساب النقاط:\n${developerAppsUri.toString()}',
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
