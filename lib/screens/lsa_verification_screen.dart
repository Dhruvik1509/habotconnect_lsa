import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/lsa_verification_controller.dart';
import '../models/verification_status.dart';

/// LsaVerificationScreen — a single STATELESS Flutter screen.
///
/// Byt boundary: this widget only lays out and composes smaller Byt
/// widgets (_HeaderByt, _StatusBannerByt, _FormFieldByt, _SubmitButtonByt).
/// All mutable state lives in [LsaVerificationController]; the widget
/// tree itself never calls setState and holds zero state fields.
class LsaVerificationScreen extends StatelessWidget {
  const LsaVerificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(LsaVerificationController());

    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        title: const Text('LSA Verification'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _HeaderByt(
                title: 'LSA Onboarding Gate',
                subtitle: 'HabotConnect Data Compliance',
              ),
              const SizedBox(height: 20),
              Obx(() => _StatusBannerByt(status: controller.status.value)),
              const SizedBox(height: 20),
              _FormFieldByt(
                label: 'LSA ID',
                controller: controller.lsaIdController,
                readOnly: true,
              ),
              const SizedBox(height: 14),
              _FormFieldByt(
                label: 'Parent Consent Code',
                controller: controller.parentConsentController,
                focusNode: controller.consentFocusNode,
                hintText: 'Enter consent code',
                readOnly: false,
              ),
              const SizedBox(height: 14),
              _FormFieldByt(
                label: 'Predecessor ID (system)',
                controller: TextEditingController(
                  text: controller.predecessorId,
                ),
                readOnly: true,
              ),
              const SizedBox(height: 28),
              Obx(
                () => _SubmitButtonByt(
                  isLocked: controller.isSubmitLocked.value,
                  isProcessing:
                      controller.status.value == VerificationStatus.processing,
                  onPressed: controller.submit,
                ),
              ),
              Obx(() {
                if (controller.status.value == VerificationStatus.quarantined) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: TextButton(
                      onPressed: controller.resetForm,
                      child: const Text('Reset & Try Again'),
                    ),
                  );
                }
                return const SizedBox.shrink();
              }),
            ],
          ),
        ),
      ),
    );
  }
}

/// --- Byt: Header ---
class _HeaderByt extends StatelessWidget {
  final String title;
  final String subtitle;
  const _HeaderByt({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
        ),
      ],
    );
  }
}

/// --- Byt: Status Indicator Banner ---
class _StatusBannerByt extends StatelessWidget {
  final VerificationStatus status;
  const _StatusBannerByt({required this.status});

  Color get _bg {
    switch (status) {
      case VerificationStatus.idle:
        return Colors.grey.shade200;
      case VerificationStatus.processing:
        return Colors.blue.shade50;
      case VerificationStatus.quarantined:
        return Colors.red.shade50;
      case VerificationStatus.success:
        return Colors.green.shade50;
    }
  }

  Color get _fg {
    switch (status) {
      case VerificationStatus.idle:
        return Colors.black54;
      case VerificationStatus.processing:
        return Colors.blue.shade700;
      case VerificationStatus.quarantined:
        return Colors.red.shade700;
      case VerificationStatus.success:
        return Colors.green.shade700;
    }
  }

  IconData get _icon {
    switch (status) {
      case VerificationStatus.idle:
        return Icons.radio_button_unchecked;
      case VerificationStatus.processing:
        return Icons.hourglass_top;
      case VerificationStatus.quarantined:
        return Icons.block;
      case VerificationStatus.success:
        return Icons.check_circle;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: _bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(_icon, color: _fg),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              status.label,
              style: TextStyle(color: _fg, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

/// --- Byt: Reusable Form Field ---
class _FormFieldByt extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final FocusNode? focusNode;
  final String? hintText;
  final bool readOnly;

  const _FormFieldByt({
    required this.label,
    required this.controller,
    this.focusNode,
    this.hintText,
    this.readOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          focusNode: focusNode,
          readOnly: readOnly,
          decoration: InputDecoration(
            hintText: hintText,
            filled: true,
            fillColor: readOnly ? Colors.grey.shade100 : Colors.white,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
          ),
        ),
      ],
    );
  }
}

/// --- Byt: Submit Button ---
class _SubmitButtonByt extends StatelessWidget {
  final bool isLocked;
  final bool isProcessing;
  final VoidCallback onPressed;

  const _SubmitButtonByt({
    required this.isLocked,
    required this.isProcessing,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      child: ElevatedButton(
        onPressed: isLocked || isProcessing ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.indigo,
          disabledBackgroundColor: Colors.grey.shade400,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: isProcessing
            ? const SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.5,
                ),
              )
            : Text(
                isLocked ? 'Quarantined – Locked' : 'Verify & Submit',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }
}
