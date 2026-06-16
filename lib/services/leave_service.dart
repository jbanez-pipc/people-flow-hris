import 'package:supabase_flutter/supabase_flutter.dart';

class LeaveServiceException implements Exception {
  const LeaveServiceException(this.message);
  final String message;
  @override
  String toString() => message;
}

class AutoSetupResult {
  const AutoSetupResult({
    required this.ok,
    required this.approvalsCreatedFor,
    required this.requiredDocumentsAttached,
  });
  final bool ok;
  final int approvalsCreatedFor;
  final int requiredDocumentsAttached;
}

class LeaveUploadResult {
  const LeaveUploadResult({
    required this.uploadId,
    required this.storagePath,
    this.message,
  });
  final String uploadId;
  final String storagePath;
  final String? message;
}

/// Client for the `leave-api-service` edge function.
///
/// Auth note: this function verifies the bearer JWT against JWT_SECRET (not
/// Supabase auth.getUser), but the standard session token works when
/// JWT_SECRET matches the project's Supabase JWT secret.
class LeaveService {
  LeaveService._();
  static final instance = LeaveService._();

  SupabaseClient get _client => Supabase.instance.client;

  Future<void> checkHealth() async {
    try {
      await _client.functions.invoke(
        'leave-api-service/health',
        method: HttpMethod.get,
      );
    } on FunctionException catch (e) {
      throw _toException(e);
    }
  }

  /// Sets up a SUBMITTED leave request: upserts pending [approverIds] approvals
  /// and attaches active required documents. Caller must own the leave_request.
  Future<AutoSetupResult> autoSetupSubmitted({
    required String leaveRequestId,
    required List<String> approverIds,
  }) async {
    try {
      final res = await _client.functions.invoke(
        'leave-api-service/auto-setup-submitted',
        body: {
          'leave_request_id': leaveRequestId,
          'approver_ids': approverIds,
        },
      );
      final data = res.data as Map<String, dynamic>;
      return AutoSetupResult(
        ok: data['ok'] as bool? ?? true,
        approvalsCreatedFor: data['approvals_created_for'] as int? ?? 0,
        requiredDocumentsAttached:
            data['required_documents_attached'] as int? ?? 0,
      );
    } on FunctionException catch (e) {
      throw _toException(e);
    }
  }

  /// Uploads a supporting document for a leave request to the
  /// 'leave-attachments' bucket. Max 5 MiB. Caller must own the leave_request.
  ///
  /// [uniqueUploadId] — a client-generated UUID used as the storage key; pass
  /// the same UUID on retry to overwrite rather than duplicate.
  Future<LeaveUploadResult> uploadDocument({
    required List<int> fileBytes,
    required String fileName,
    required String leaveRequestId,
    required String requiredDocumentId,
    required String uniqueUploadId,
  }) async {
    try {
      final res = await _client.functions.invoke(
        'leave-api-service/upload-document',
        body: {
          'leave_request_id': leaveRequestId,
          'required_document_id': requiredDocumentId,
          'unique_upload_id': uniqueUploadId,
        },
        files: [MultipartFile.fromBytes('file', fileBytes, filename: fileName)],
      );
      final data = res.data as Map<String, dynamic>;
      return LeaveUploadResult(
        uploadId: data['upload_id'] as String,
        storagePath: data['storage_path'] as String,
        message: data['message'] as String?,
      );
    } on FunctionException catch (e) {
      throw _toException(e);
    }
  }

  LeaveServiceException _toException(FunctionException e) {
    final details = e.details;
    if (details is Map) {
      return LeaveServiceException(
          details['error'] as String? ?? 'Leave service error');
    }
    return const LeaveServiceException(
        'Something went wrong, please try again.');
  }
}
