/// Thrown when predecessor_id is null/empty (Orphan Data — Test Case 2)
/// or when the API response is null/invalid (Test Case 3).
///
/// Byt boundary: single-responsibility exception type, no side effects.
class LineageException implements Exception {
  final String message;
  const LineageException(this.message);

  @override
  String toString() => 'LineageException: $message';
}
