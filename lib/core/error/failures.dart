/// Base Failure class for error handling
abstract class Failure {
  final String message;
  final String? code;

  const Failure(this.message, {this.code});

  @override
  String toString() => message;
}

/// Failures related to network/server
class ServerFailure extends Failure {
  const ServerFailure(super.message, {super.code});
}

/// Failures related to local storage/database
class CacheFailure extends Failure {
  const CacheFailure(super.message, {super.code});
}

/// Failures related to permissions
class PermissionFailure extends Failure {
  const PermissionFailure(super.message, {super.code});
}

/// Failures related to camera
class CameraFailure extends Failure {
  const CameraFailure(super.message, {super.code});
}

/// Failures related to ML Kit/OCR
class OcrFailure extends Failure {
  const OcrFailure(super.message, {super.code});
}

/// Failures related to validation
class ValidationFailure extends Failure {
  const ValidationFailure(super.message, {super.code});
}

/// Failures related to Firebase
class FirebaseFailure extends Failure {
  const FirebaseFailure(super.message, {super.code});
}

/// Failures related to AI/Gemini
class AiFailure extends Failure {
  const AiFailure(super.message, {super.code});
}
