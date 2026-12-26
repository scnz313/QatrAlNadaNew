import 'package:flutter/services.dart';

/// Zero-dependency native screen wake-lock bridge using Android's
/// `WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON`.
/// Safely no-ops on web, desktop, and widget tests.
class ScreenAwakeService {
  ScreenAwakeService._();

  static const MethodChannel _channel = MethodChannel('qtralnada/screen');

  static Future<void> setEnabled(bool enabled) async {
    try {
      await _channel.invokeMethod<void>('setKeepScreenOn', {
        'enabled': enabled,
      });
    } on MissingPluginException {
      // Expected on web / unit tests / platforms without the channel handler.
    } catch (_) {
      // Non-critical visual enhancement; never crash the reader.
    }
  }
}
