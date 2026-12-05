class StartingSettingsModel {
  final bool? isSuccessful;
  final bool? hasContent;
  final int? code;
  final dynamic message;
  final dynamic detailedError;
  final StartingSetting? startingSetting;

  StartingSettingsModel({
    this.isSuccessful,
    this.hasContent,
    this.code,
    this.message,
    this.detailedError,
    this.startingSetting,
  });

  factory StartingSettingsModel.fromJson(Map<String, dynamic> json) {
    final data = json["data"];
    final setting = data is Map ? data["starting-setting"] : null;
    return StartingSettingsModel(
      isSuccessful: json["isSuccessful"] is bool ? json["isSuccessful"] : null,
      hasContent: json["hasContent"] is bool ? json["hasContent"] : null,
      code: json["code"] is int ? json["code"] : null,
      message: json["message"] ?? '',
      detailedError: json["detailed_error"] ?? '',
      startingSetting: setting is Map
          ? StartingSetting.fromJson(Map<String, dynamic>.from(setting))
          : null,
    );
  }

  /// The minimum app version the backend accepts on this platform.
  /// Null when the response is not successful or the field is missing.
  int? minVersionFor({required bool isIOS}) {
    if (isSuccessful == false) return null;
    return isIOS
        ? startingSetting?.iosMinVersion
        : startingSetting?.androidMinVersion;
  }
}

/// Only the fields the app uses from `data["starting-setting"]`.
class StartingSetting {
  final int? androidMinVersion;
  final int? iosMinVersion;

  StartingSetting({
    this.androidMinVersion,
    this.iosMinVersion,
  });

  factory StartingSetting.fromJson(Map<String, dynamic> json) =>
      StartingSetting(
        androidMinVersion: _toInt(json["android_min_version"]),
        iosMinVersion: _toInt(json["ios_min_version"]),
      );

  /// Accepts int, double or a numeric String. Anything else is null.
  static int? _toInt(Object? raw) {
    if (raw is int) return raw;
    if (raw is num) return raw.toInt();
    if (raw is String) return int.tryParse(raw.trim());
    return null;
  }
}
