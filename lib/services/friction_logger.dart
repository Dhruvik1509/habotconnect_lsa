import 'dart:async';
import 'package:flutter/foundation.dart';

/// Byt boundary: FrictionLogger is a single-purpose, reusable Byt.
/// It knows nothing about the screen, the controller, or the API —
/// it only starts/stops a stall timer and emits a log line when a
/// field is focused for more than [threshold] without any change.
class FrictionLogger {
  final Duration threshold;
  Timer? _timer;
  DateTime? _focusStart;

  FrictionLogger({this.threshold = const Duration(seconds: 5)});

  /// Call when the field gains focus.
  void onFocus(String fieldName) {
    _focusStart = DateTime.now();
    _timer?.cancel();
    _timer = Timer(threshold, () {
      final hesitation = DateTime.now().difference(_focusStart!);
      _log(fieldName, hesitation);
    });
  }

  /// Call on every keystroke / value change — resets the stall clock.
  void onChanged(String fieldName) {
    _timer?.cancel();
    _focusStart = DateTime.now();
    _timer = Timer(threshold, () {
      final hesitation = DateTime.now().difference(_focusStart!);
      _log(fieldName, hesitation);
    });
  }

  /// Call when the field loses focus or the form is submitted/disposed.
  void cancel() {
    _timer?.cancel();
    _timer = null;
  }

  void _log(String fieldName, Duration hesitation) {
    final ts = DateTime.now().toUtc().toIso8601String();
    final seconds = (hesitation.inMilliseconds / 1000).toStringAsFixed(1);
    // Matches the required sample log format exactly:
    // [UI_FRICTION_LOG] Timestamp: ... | Field: ... | Hesitation Duration: 5.2s
    debugPrint(
      '[UI_FRICTION_LOG] Timestamp: $ts | Field: $fieldName | '
      'Hesitation Duration: ${seconds}s',
    );
  }

  void dispose() => cancel();
}
