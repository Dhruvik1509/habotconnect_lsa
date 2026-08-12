import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../models/verification_status.dart';
import '../models/lineage_exception.dart';
import '../services/lsa_api_service.dart';
import '../services/friction_logger.dart';

/// Byt boundary: This controller is the ONLY place that holds mutable
/// state for the LSA Verification flow. The screen widget stays a pure
/// StatelessWidget and just reads/reacts to this controller — matching
/// the "stateless UI component" requirement while still allowing
/// reactive state via GetX.
class LsaVerificationController extends GetxController {
  final LsaApiService _apiService = const LsaApiService();
  final FrictionLogger frictionLogger = FrictionLogger();

  // --- Form controllers ---
  final lsaIdController = TextEditingController(text: 'LSA-7049');
  final parentConsentController = TextEditingController();
  final consentFocusNode = FocusNode();

  // predecessor_id is system-assigned, read-only, never user-editable.
  final String predecessorId = 'PRED-9982-XYZ';

  // --- Reactive state ---
  final status = VerificationStatus.idle.obs;
  final errorMessage = RxnString();
  final isSubmitLocked = false.obs;

  @override
  void onInit() {
    super.onInit();
    consentFocusNode.addListener(_handleFocusChange);
    parentConsentController.addListener(_handleConsentChanged);
  }

  void _handleFocusChange() {
    if (consentFocusNode.hasFocus) {
      frictionLogger.onFocus('parent_consent_code');
    } else {
      frictionLogger.cancel();
    }
  }

  void _handleConsentChanged() {
    frictionLogger.onChanged('parent_consent_code');
  }

  /// Fail-closed reset: purges volatile memory and locks the form.
  /// Used for both Case 2 (orphan data) and Case 3 (null/timeout response).
  void _quarantine(String message) {
    lsaIdController.text = 'LSA-7049'; // reset to system default, not user input
    parentConsentController.clear();
    errorMessage.value = message;
    status.value = VerificationStatus.quarantined;
    isSubmitLocked.value = true; // lock submission button
  }

  void resetForm() {
    status.value = VerificationStatus.idle;
    errorMessage.value = null;
    isSubmitLocked.value = false;
    parentConsentController.clear();
  }

  Future<void> submit() async {
    if (isSubmitLocked.value) return;

    frictionLogger.cancel(); // submitting counts as interaction, stop stall clock
    status.value = VerificationStatus.processing;
    errorMessage.value = null;

    try {
      // Case 2 check happens inside the service before any network I/O,
      // but we also guard here so the UI never even attempts the call
      // with an obviously orphaned predecessor_id.
      if (predecessorId.isEmpty) {
        throw const LineageException('predecessor_id missing.');
      }

      await _apiService.verify(
        lsaId: lsaIdController.text.trim(),
        parentConsentCode: parentConsentController.text.trim(),
        predecessorId: predecessorId,
      );

      status.value = VerificationStatus.success;
    } on LineageException catch (e) {
      _quarantine(e.message);
    } catch (e) {
      _quarantine('Unexpected failure — fail-closed triggered.');
    }
  }

  @override
  void onClose() {
    frictionLogger.dispose();
    consentFocusNode.removeListener(_handleFocusChange);
    parentConsentController.removeListener(_handleConsentChanged);
    lsaIdController.dispose();
    parentConsentController.dispose();
    consentFocusNode.dispose();
    super.onClose();
  }
}
