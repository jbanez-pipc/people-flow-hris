import 'package:supabase_flutter/supabase_flutter.dart';

/// All tables accessible through the generic `api` edge function.
enum HrisTable {
  hrUsers('hr_users'),
  newHireInvitations('new_hire_invitations'),
  newHires('new_hires'),
  otpSessions('otp_sessions'),
  formTemplates('form_templates'),
  formSubmissions('form_submissions'),
  documentTypes('document_types'),
  documentUploads('document_uploads'),
  eSignatures('e_signatures'),
  reviewQueue('review_queue'),
  reviewActions('review_actions'),
  notificationLog('notification_log'),
  leaveBalances('leave_balances'),
  leaveRequests('leave_requests'),
  leaveApprovals('leave_approvals'),
  leaveRequiredDocuments('leave_required_documents'),
  leaveRequestDocuments('leave_request_documents');

  const HrisTable(this.tableName);
  final String tableName;
}

class HrisTableException implements Exception {
  const HrisTableException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Generic CRUD wrapper for the `api` edge function (requires a password-based
/// access_token — use `1 - Get Access Token` in Postman or the Supabase
/// email/password sign-in flow).
class HrisTableService {
  HrisTableService._();
  static final instance = HrisTableService._();

  SupabaseClient get _client => Supabase.instance.client;

  /// Reads rows from [table].
  ///
  /// [filters] — additional column=value query params (e.g. `{'status': 'pending'}`).
  /// Max [limit] is 1000.
  Future<List<Map<String, dynamic>>> query(
    HrisTable table, {
    int limit = 10,
    int offset = 0,
    String? orderBy,
    String orderDir = 'desc',
    Map<String, String>? filters,
  }) async {
    try {
      final res = await _client.functions.invoke(
        'api/${table.tableName}',
        method: HttpMethod.get,
        queryParameters: {
          'limit': '$limit',
          'offset': '$offset',
          'order': ?orderBy,
          'order_dir': orderDir,
          ...?filters,
        },
      );
      final data = res.data;
      if (data is List) return data.cast<Map<String, dynamic>>();
      final inner = (data as Map)['data'];
      if (inner is List) return inner.cast<Map<String, dynamic>>();
      return [data.cast<String, dynamic>()];
    } on FunctionException catch (e) {
      throw _toException(e);
    }
  }

  /// Upserts [body] (keyed on `id`) into [table].
  /// [body] may be a single `Map<String, dynamic>` or a `List<Map<String, dynamic>>`.
  Future<void> upsert(HrisTable table, dynamic body) async {
    try {
      await _client.functions.invoke('api/${table.tableName}', body: body);
    } on FunctionException catch (e) {
      throw _toException(e);
    }
  }

  HrisTableException _toException(FunctionException e) {
    final details = e.details;
    if (details is Map) {
      return HrisTableException(
          details['error'] as String? ?? 'Table API error');
    }
    return const HrisTableException('Something went wrong, please try again.');
  }
}
