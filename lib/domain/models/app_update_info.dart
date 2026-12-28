/// Metadata fetched from `https://mohammd-apps.web.app/apps/beedo-score/update.json`.
class AppUpdateInfo {
  const AppUpdateInfo({
    required this.versionCode,
    required this.versionName,
    required this.publishedAt,
    required this.downloadUrl,
    required this.downloadPageUrl,
    required this.releaseNotes,
    this.iosDownloadUrl = '',
  });

  static const String _portalBaseOrigin = 'https://mohammd-apps.web.app';
  static const String defaultPageUrl =
      'https://mohammd-apps.web.app/apps/beedo-score/';

  final int versionCode;
  final String versionName;
  final String publishedAt;
  final String downloadUrl;
  final String iosDownloadUrl;
  final String downloadPageUrl;
  final String releaseNotes;

  /// Resolves [downloadPageUrl] into a full HTTPS URI pointing to Mohammd Apps.
  Uri get resolvedUpdatePageUri {
    final trimmed = downloadPageUrl.trim();
    if (trimmed.isEmpty) {
      return Uri.parse(defaultPageUrl);
    }
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return Uri.parse(trimmed);
    }
    final normalizedPath = trimmed.startsWith('/') ? trimmed : '/$trimmed';
    return Uri.parse('$_portalBaseOrigin$normalizedPath');
  }

  factory AppUpdateInfo.fromJson(Map<String, dynamic> json) {
    final rawCode = json['versionCode'];
    if (rawCode is! num) {
      throw const FormatException('Missing numeric versionCode');
    }
    final rawName = (json['versionName'] as String? ?? '').trim();
    if (rawName.isEmpty) {
      throw const FormatException('Missing versionName');
    }

    return AppUpdateInfo(
      versionCode: rawCode.toInt(),
      versionName: rawName,
      publishedAt: (json['publishedAt'] as String? ?? '').trim(),
      downloadUrl: (json['downloadUrl'] as String? ?? '').trim(),
      iosDownloadUrl: (json['iosDownloadUrl'] as String? ?? '').trim(),
      downloadPageUrl:
          (json['downloadPageUrl'] as String? ?? defaultPageUrl).trim(),
      releaseNotes: (json['releaseNotes'] as String? ?? '').trim(),
    );
  }
}
