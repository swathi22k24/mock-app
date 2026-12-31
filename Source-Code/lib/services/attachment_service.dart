import '../core/enums.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

class AttachmentException implements Exception {
  const AttachmentException(this.message);
  final String message;

  @override
  String toString() => message;
}

class AttachmentService {
  AttachmentService._();
  static final AttachmentService instance = AttachmentService._();

  static const int maxFileSizeBytes = 10 * 1024 * 1024; // 10 MB
  static const Set<String> permittedExtensions = {
    'pdf',
    'doc',
    'docx',
    'png',
    'jpg',
    'jpeg',
    'txt',
  };

  /// Validates format and size, and enforces teacher-only upload permission.
  String validateAndPrepareUpload({
    required UserModel actor,
    required String fileName,
    int sizeBytes = 1024 * 256,
  }) {
    if (actor.role != UserRole.teacher) {
      throw const UnauthorizedRoleException('Only teachers can upload attachments.');
    }

    final trimmed = fileName.trim();
    if (trimmed.isEmpty || !trimmed.contains('.')) {
      throw const AttachmentException('Please provide a valid filename with extension.');
    }

    final ext = trimmed.split('.').last.toLowerCase();
    if (!permittedExtensions.contains(ext)) {
      throw AttachmentException(
        'Unsupported format ".$ext". Allowed: ${permittedExtensions.join(', ')}.',
      );
    }

    if (sizeBytes > maxFileSizeBytes) {
      throw const AttachmentException('File size exceeds the 10 MB limit.');
    }

    return trimmed;
  }

  /// Verifies the user is authenticated before allowing attachment download.
  Future<String> downloadAttachment({
    required UserModel user,
    required String fileName,
  }) async {
    if (user.id.isEmpty) {
      throw const UnauthorizedRoleException('Authentication required to download files.');
    }
    await Future<void>.delayed(const Duration(milliseconds: 150));
    return 'Downloaded "$fileName" securely.';
  }
}
