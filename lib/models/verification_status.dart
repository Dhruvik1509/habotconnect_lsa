/// Represents the real-time system state shown on the Status Indicator banner.
///
/// Byt boundary: This enum is a pure data model — it has zero logic,
/// zero dependencies, and is fully reusable across any screen that needs
/// a fail-closed status representation.
enum VerificationStatus {
  idle,
  processing,
  quarantined, // Fail-Closed state
  success,
}

extension VerificationStatusX on VerificationStatus {
  String get label {
    switch (this) {
      case VerificationStatus.idle:
        return 'Idle';
      case VerificationStatus.processing:
        return 'Processing';
      case VerificationStatus.quarantined:
        return 'Data Quarantined – Compliance Failure';
      case VerificationStatus.success:
        return 'Success';
    }
  }
}
