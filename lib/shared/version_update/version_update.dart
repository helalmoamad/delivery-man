import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:delivery_man_app/main.dart' show applicationVersion, navigatorKey;
import 'package:delivery_man_app/providers/StartingSettings_providers/get_starting_settings_provider.dart';
import 'package:delivery_man_app/shared/global_functions/global_functions.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

enum UpdateKind { none, optional, mandatory }

class VersionUpdate {
  VersionUpdate._();

  static const String androidPackageId = 'com.trydos.delivery';

  /// Numeric App Store id ("id1234567890" -> "1234567890"). Empty = unknown.
  static const String appStoreId = '';

  /// iOS bundle id, used only when [appStoreId] is empty.
  static const String iosBundleId = 'com.trydos.delivery';

  static bool _dialogShown = false;

  // ---------------------------------------------------------------- decision

  /// Pure. Only the hundreds digit decides if the user may skip:
  /// 150 -> 151..199 optional, 150 -> 200+ mandatory, null -> none.
  static UpdateKind decide({required int current, required int? minVersion}) {
    if (minVersion == null || current >= minVersion) return UpdateKind.none;
    return minVersion ~/ 100 > current ~/ 100
        ? UpdateKind.mandatory
        : UpdateKind.optional;
  }

  // ----------------------------------------------------------------- network

  /// Never throws. Any failure means "no update".
  /// [GetStartingSettingsProvider] is registered by the splash route binding.
  static Future<UpdateKind> _fetchUpdateKind() async {
    try {
      final result = await Get.find<GetStartingSettingsProvider>()
          .call(token: GlobalFunctions.getToken());
      return result.fold<UpdateKind>(
        (failure) => UpdateKind.none,
        (startingSettings) => decide(
          current: applicationVersion,
          minVersion: startingSettings.minVersionFor(isIOS: Platform.isIOS),
        ),
      );
    } catch (_) {
      return UpdateKind.none;
    }
  }

  // ------------------------------------------------------------------ splash

  /// Call once when splash starts, together with splash's other work. Leave
  /// splash only after this completes.
  ///  - none / failed:   completes right away.
  ///  - optional:        completes when the user closes the dialog.
  ///  - mandatory:       never completes, so the app stays behind the dialog.
  ///  - no answer after [waitAtMost]: completes; a late answer still shows the
  ///    dialog over whatever screen is open by then.
  static Future<void> checkOnSplash({
    Duration waitAtMost = const Duration(seconds: 6),
  }) async {
    final Future<UpdateKind> request = _fetchUpdateKind();
    final UpdateKind kind;
    try {
      kind = await request.timeout(waitAtMost);
    } on TimeoutException {
      unawaited(request.then((late) {
        if (late != UpdateKind.none) showUpdateDialog(late);
      }));
      return;
    }
    if (kind == UpdateKind.none) return;
    await showUpdateDialog(kind);
  }

  // ------------------------------------------------------------------ dialog

  static Future<void> showUpdateDialog(UpdateKind kind) async {
    if (kind == UpdateKind.none || _dialogShown) return;
    // Wait for a frame so the root navigator is surely mounted.
    if (navigatorKey.currentContext == null) {
      await WidgetsBinding.instance.endOfFrame;
    }
    final BuildContext? rootContext = navigatorKey.currentContext;
    if (rootContext == null || !rootContext.mounted) return;
    _dialogShown = true;

    final bool isMandatory = kind == UpdateKind.mandatory;
    await showDialog<void>(
      context: rootContext,
      useRootNavigator: true,
      barrierDismissible: false,
      builder: (dialogContext) {
        final String title = 'new_update_available'.tr;
        final String message = isMandatory
            ? 'current_version_no_longer_works_message'.tr
            : 'newer_version_available_message'.tr;
        final String updateLabel = 'update_now'.tr;
        final String notNowLabel = 'not_now'.tr;

        void onUpdate() {
          // Mandatory: keep the dialog open behind the store page.
          if (!isMandatory) Navigator.of(dialogContext).pop();
          openStore();
        }

        void onNotNow() => Navigator.of(dialogContext).pop();

        return PopScope(
          canPop: !isMandatory,
          child: Platform.isIOS
              ? CupertinoAlertDialog(
                  title: Column(
                    children: [
                      const Icon(Icons.system_update_rounded,
                          size: 40, color: Color(0xFF007AFF)),
                      const SizedBox(height: 12),
                      Text(title,
                          style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1D1D1F))),
                    ],
                  ),
                  content: Column(
                    children: [
                      Text(message,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFF6E6E73),
                              height: 1.3)),
                      const SizedBox(height: 8),
                    ],
                  ),
                  actions: [
                    Row(
                      children: [
                        if (!isMandatory)
                          Expanded(
                            child: CupertinoButton(
                              onPressed: onNotNow,
                              child: Text(notNowLabel,
                                  style: const TextStyle(
                                      color: Color(0xFF6E6E73), fontSize: 16)),
                            ),
                          ),
                        Expanded(
                          child: CupertinoButton.filled(
                            onPressed: onUpdate,
                            child: Text(updateLabel,
                                style: const TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.w600)),
                          ),
                        ),
                      ],
                    ),
                  ],
                )
              : AlertDialog(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  title: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF007AFF).withOpacity(0.12),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.system_update_rounded,
                            size: 40, color: Color(0xFF007AFF)),
                      ),
                      const SizedBox(height: 12),
                      Text(title,
                          style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 18,
                              color: Color(0xFF1D1D1F))),
                    ],
                  ),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(message,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              color: Color(0xFF6E6E73),
                              height: 1.4,
                              fontSize: 14)),
                      const SizedBox(height: 4),
                    ],
                  ),
                  actions: [
                    Row(
                      children: [
                        if (!isMandatory) ...[
                          Expanded(
                            child: TextButton(
                              onPressed: onNotNow,
                              style: TextButton.styleFrom(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8)),
                              ),
                              child: Text(notNowLabel,
                                  style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                      color: Color(0xFF6E6E73))),
                            ),
                          ),
                          const SizedBox(width: 12),
                        ],
                        Expanded(
                          child: ElevatedButton(
                            onPressed: onUpdate,
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              backgroundColor: const Color(0xFF007AFF),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8)),
                              elevation: 2,
                            ),
                            child: Text(updateLabel,
                                style: const TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.w600)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
        );
      },
    );
  }

  // ------------------------------------------------------------------- store

  /// Google Play on Android, App Store on iOS. Tries the store app first,
  /// then the web page. Never throws.
  static Future<void> openStore() async {
    final List<Uri> candidates = Platform.isIOS
        ? [await _appStoreUri()]
        : [
            Uri.parse('market://details?id=$androidPackageId'),
            Uri.parse(
                'https://play.google.com/store/apps/details?id=$androidPackageId'),
          ];
    for (final uri in candidates) {
      try {
        if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
      } catch (_) {}
    }
    try {
      await launchUrl(candidates.last, mode: LaunchMode.platformDefault);
    } catch (_) {}
  }

  static Future<Uri> _appStoreUri() async {
    if (appStoreId.isNotEmpty) {
      return Uri.parse('https://apps.apple.com/app/id$appStoreId');
    }
    // No id in the code: ask Apple by bundle id (public, no key needed).
    // Plain client on purpose: no base URL and no auth headers.
    final http.Client client = http.Client();
    try {
      final response = await client
          .get(Uri.parse(
              'https://itunes.apple.com/lookup?bundleId=$iosBundleId'))
          .timeout(const Duration(seconds: 10));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        final decoded = jsonDecode(response.body);
        final results = decoded is Map ? decoded['results'] : null;
        if (results is List && results.isNotEmpty) {
          final first = results.first;
          final url = first is Map ? first['trackViewUrl'] : null;
          final uri = url is String ? Uri.tryParse(url) : null;
          if (uri != null && uri.hasScheme) return uri;
        }
      }
    } catch (_) {
    } finally {
      client.close();
    }
    // Not on the App Store (yet): fall back to the Play Store page.
    return Uri.parse(
        'https://play.google.com/store/apps/details?id=$androidPackageId');
  }
}
