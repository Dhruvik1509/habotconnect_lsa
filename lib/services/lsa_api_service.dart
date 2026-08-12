import 'dart:convert';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';
import '../models/lineage_exception.dart';

/// Byt boundary: LsaApiService only knows how to build a compliant
/// request and interpret a compliant response. It has no UI knowledge
/// and holds no mutable state of its own (stateless paradigm).
class LsaApiService {
  const LsaApiService();

  /// ── DEMO / MOCK SWITCH ──────────────────────────────────────────────
  /// The real endpoint in the spec (https://api.habotconnect.com/...) is
  /// a documentation placeholder — it is not a live server, so every
  /// request to it fails at the DNS/connection level and always trips
  /// the fail-closed path. That's correct behavior, but it means Case 1
  /// (Success) can never be demoed against it.
  ///
  /// Set [_useMockServer] to true while recording your video demo. Run
  /// the included mock_server.dart first:
  ///     dart run mock_server.dart
  /// Set it back to false for your final submitted code if you want the
  /// spec's exact endpoint to be what ships.
  static const bool _useMockServer = true;

  static const String _realEndpoint =
      'https://api.habotconnect.com/v1/compliance/verify';

  /// Android emulator can't reach the host machine via "localhost" — it
  /// must use the special alias 10.0.2.2. iOS simulator, web, and
  /// desktop can use localhost directly. Physical devices need your
  /// machine's LAN IP instead (e.g. http://192.168.x.x:8080/...).
  static String get _mockEndpoint {
    final host = (!kIsWeb && Platform.isAndroid) ? '10.0.2.2' : 'localhost';
    return 'http://$host:8080/v1/compliance/verify';
  }

  String get _endpoint => _useMockServer ? _mockEndpoint : _realEndpoint;

  /// Generates a fresh UUID v4 for the x-trace-id header on every request.
  String _generateTraceId() => const Uuid().v4();

  /// SHA-256 hash of the outbound payload — the x-logic-hash header.
  /// This proves the integrity of the logic/payload sent with the request.
  String _generateLogicHash(String payload) {
    final bytes = utf8.encode(payload);
    return sha256.convert(bytes).toString();
  }

  /// Submits the verification request.
  ///
  /// Fail-Closed rules enforced here:
  /// - Case 2 (Orphan Data): throws [LineageException] BEFORE the network
  ///   call fires if [predecessorId] is null/empty.
  /// - Case 3 (Null/Invalid response): throws [LineageException] if the
  ///   HTTP call errors, returns non-200, or the decoded body's `status`
  ///   is null — the caller must purge state and lock the form.
  Future<Map<String, dynamic>> verify({
    required String lsaId,
    required String parentConsentCode,
    required String? predecessorId,
  }) async {
    // --- Case 2: Missing Lineage (Orphan Data) — block before any I/O ---
    if (predecessorId == null || predecessorId.trim().isEmpty) {
      throw const LineageException(
        'Missing predecessor_id — orphan data blocked before network call.',
      );
    }

    final body = jsonEncode({
      'predecessor_id': predecessorId,
      'lsa_id': lsaId,
      'parent_consent_code': parentConsentCode,
      'timestamp_utc': DateTime.now().toUtc().toIso8601String(),
    });

    final headers = {
      'Content-Type': 'application/json',
      'x-trace-id': _generateTraceId(),
      'x-logic-hash': _generateLogicHash(body),
    };

    http.Response response;
    try {
      response = await http
          .post(Uri.parse(_endpoint), headers: headers, body: body)
          .timeout(const Duration(seconds: 15));
    } catch (_) {
      // --- Case 3: Timeout / network failure ---
      throw const LineageException(
        'Network/timeout failure — fail-closed triggered.',
      );
    }

    // --- Case 3: Null API Response / Non-200 ---
    if (response.statusCode != 200) {
      throw const LineageException(
        'API returned non-200 status — fail-closed triggered.',
      );
    }

    Map<String, dynamic> decoded;
    try {
      decoded = jsonDecode(response.body) as Map<String, dynamic>;
    } catch (_) {
      throw const LineageException(
        'Malformed/null API response body — fail-closed triggered.',
      );
    }

    if (decoded['status'] == null) {
      throw const LineageException(
        'API returned {"status": null} — fail-closed triggered.',
      );
    }

    // --- Case 1: Valid Submission ---
    return decoded;
  }
}
