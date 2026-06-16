import 'package:supabase_flutter/supabase_flutter.dart';

class OnboardingException implements Exception {
  const OnboardingException(this.message);
  final String message;
  @override
  String toString() => message;
}

class InvitationResult {
  const InvitationResult({
    required this.newHireId,
    required this.invitationToken,
  });
  final String newHireId;
  final String invitationToken;
}

class ChecklistItem {
  const ChecklistItem({
    required this.documentTypeId,
    required this.name,
    required this.isRequired,
    required this.status,
    this.uploadId,
  });
  final String documentTypeId;
  final String name;
  final bool isRequired;
  final String status; // 'pending' | 'submitted' | 'approved' | 'rejected'
  final String? uploadId;

  factory ChecklistItem.fromMap(Map<String, dynamic> m) => ChecklistItem(
        documentTypeId: m['document_type_id'] as String,
        name: m['name'] as String? ?? '',
        isRequired: m['is_required'] as bool? ?? false,
        status: m['status'] as String? ?? 'pending',
        uploadId: m['upload_id'] as String?,
      );
}

class ChecklistResult {
  const ChecklistResult({required this.newHireId, required this.items});
  final String newHireId;
  final List<ChecklistItem> items;
}

class ProgressResult {
  const ProgressResult({
    required this.submitted,
    required this.approved,
    required this.total,
    required this.percent,
    required this.onboardingStatus,
  });
  final int submitted;
  final int approved;
  final int total;
  final double percent;
  final String onboardingStatus; // 'pending' | 'in_progress' | 'completed'

  factory ProgressResult.fromMap(Map<String, dynamic> m) => ProgressResult(
        submitted: m['submitted'] as int? ?? 0,
        approved: m['approved'] as int? ?? 0,
        total: m['total'] as int? ?? 0,
        percent: (m['percent'] as num?)?.toDouble() ?? 0.0,
        onboardingStatus: m['onboarding_status'] as String? ?? 'pending',
      );
}

class OnboardingService {
  OnboardingService._();
  static final instance = OnboardingService._();

  SupabaseClient get _client => Supabase.instance.client;

  /// HR — create invitation (STEP 1). At least one of [phone] or [email] required.
  Future<InvitationResult> createInvitation({
    required String fullName,
    required String position,
    String? phone,
    String? email,
    String? department,
  }) async {
    assert(phone != null || email != null, 'phone or email is required');
    try {
      final res = await _client.functions.invoke(
        'onboarding-api/invitations',
        body: {
          'full_name': fullName,
          'position': position,
          'phone': ?phone,
          'email': ?email,
          'department': ?department,
        },
      );
      final data = res.data as Map<String, dynamic>;
      return InvitationResult(
        newHireId: data['new_hire_id'] as String,
        invitationToken: data['invitation_token'] as String,
      );
    } on FunctionException catch (e) {
      throw _toException(e);
    }
  }

  /// HR — list invitations, optionally filtered by [status]
  /// (pending | sent | accepted | expired).
  Future<List<Map<String, dynamic>>> listInvitations({String? status}) async {
    try {
      final res = await _client.functions.invoke(
        'onboarding-api/invitations',
        method: HttpMethod.get,
        queryParameters: {'status': ?status},
      );
      final data = res.data;
      if (data is List) return data.cast<Map<String, dynamic>>();
      return ((data as Map)['invitations'] as List).cast<Map<String, dynamic>>();
    } on FunctionException catch (e) {
      throw _toException(e);
    }
  }

  /// New Hire — fetch document checklist (also claims profile + accepts invite
  /// on first call).
  Future<ChecklistResult> getChecklist() async {
    try {
      final res = await _client.functions.invoke(
        'onboarding-api/checklist',
        method: HttpMethod.get,
      );
      final data = res.data as Map<String, dynamic>;
      return ChecklistResult(
        newHireId: data['new_hire_id'] as String? ?? '',
        items: (data['items'] as List? ?? [])
            .map((e) => ChecklistItem.fromMap(e as Map<String, dynamic>))
            .toList(),
      );
    } on FunctionException catch (e) {
      throw _toException(e);
    }
  }

  /// New Hire — upload a document (STEP 4). Accepts pdf/jpg/png/heic ≤ 10 MB.
  /// Returns the upload_id to use in [reviewDocument].
  Future<String> uploadDocument({
    required List<int> fileBytes,
    required String fileName,
    required String documentTypeId,
  }) async {
    try {
      final res = await _client.functions.invoke(
        'onboarding-api/upload',
        body: {'document_type_id': documentTypeId},
        files: [MultipartFile.fromBytes('file', fileBytes, filename: fileName)],
      );
      final data = res.data as Map<String, dynamic>;
      return data['upload_id'] as String;
    } on FunctionException catch (e) {
      throw _toException(e);
    }
  }

  /// Returns submission/approval counts and current [ProgressResult.onboardingStatus].
  /// HR can pass [newHireId] to check a specific hire.
  Future<ProgressResult> getProgress({String? newHireId}) async {
    try {
      final res = await _client.functions.invoke(
        'onboarding-api/progress',
        method: HttpMethod.get,
        queryParameters: {'new_hire_id': ?newHireId},
      );
      return ProgressResult.fromMap(res.data as Map<String, dynamic>);
    } on FunctionException catch (e) {
      throw _toException(e);
    }
  }

  /// HR — approve or reject an uploaded document (STEP 5).
  /// [action] is 'approve', 'reject', or 'reupload'.
  Future<void> reviewDocument({
    required String uploadId,
    required String action,
    String? notes,
  }) async {
    try {
      await _client.functions.invoke(
        'onboarding-api/review',
        body: {
          'upload_id': uploadId,
          'action': action,
          'notes': ?notes,
        },
      );
    } on FunctionException catch (e) {
      throw _toException(e);
    }
  }

  /// Returns a 300s signed URL to view an uploaded document.
  Future<String> getDocumentUrl(String uploadId) async {
    try {
      final res = await _client.functions.invoke(
        'onboarding-api/document',
        method: HttpMethod.get,
        queryParameters: {'upload_id': uploadId},
      );
      final data = res.data as Map<String, dynamic>;
      return data['url'] as String;
    } on FunctionException catch (e) {
      throw _toException(e);
    }
  }

  /// HR — delete a new hire record for re-running test flows. Safe to call
  /// when nothing exists (deletes 0).
  Future<void> resetNewHire({String? phone, String? email}) async {
    try {
      await _client.functions.invoke(
        'onboarding-api/reset',
        body: {
          'phone': ?phone,
          'email': ?email,
        },
      );
    } on FunctionException catch (e) {
      throw _toException(e);
    }
  }

  OnboardingException _toException(FunctionException e) {
    final details = e.details;
    if (details is Map) {
      return OnboardingException(
          details['error'] as String? ?? 'Onboarding error');
    }
    return const OnboardingException('Something went wrong, please try again.');
  }
}
