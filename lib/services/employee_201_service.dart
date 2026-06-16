import 'package:supabase_flutter/supabase_flutter.dart';

class Employee201Exception implements Exception {
  const Employee201Exception(this.message);
  final String message;
  @override
  String toString() => message;
}

class AuditEntry {
  const AuditEntry({
    required this.id,
    required this.action,
    required this.changedAt,
    this.changedBy,
    this.snapshot,
  });
  final String id;
  final String action; // 'created' | 'updated' | 'statutory_updated'
  final String changedAt;
  final String? changedBy;
  final Map<String, dynamic>? snapshot;

  factory AuditEntry.fromMap(Map<String, dynamic> m) => AuditEntry(
        id: m['id'] as String? ?? '',
        action: m['action'] as String? ?? '',
        changedAt: m['changed_at'] as String? ?? '',
        changedBy: m['changed_by'] as String?,
        snapshot: m['snapshot'] as Map<String, dynamic>?,
      );
}

/// Client for the `employee-201-api` edge function (Phase 2 — Employee 201 File).
///
/// The 201 file is auto-generated when a new hire's onboarding reaches
/// 'completed'. Employees can view their own record; HR can view/edit any.
class Employee201Service {
  Employee201Service._();
  static final instance = Employee201Service._();

  SupabaseClient get _client => Supabase.instance.client;

  /// Employee — view own 201 (personal, employment, statutory, document vault).
  Future<Map<String, dynamic>> getOwn201() async {
    try {
      final res = await _client.functions.invoke(
        'employee-201-api/201',
        method: HttpMethod.get,
      );
      return res.data as Map<String, dynamic>;
    } on FunctionException catch (e) {
      throw _toException(e);
    }
  }

  /// HR — view any 201 by [newHireId].
  Future<Map<String, dynamic>> get201ByNewHire(String newHireId) async {
    try {
      final res = await _client.functions.invoke(
        'employee-201-api/201',
        method: HttpMethod.get,
        queryParameters: {'new_hire_id': newHireId},
      );
      return res.data as Map<String, dynamic>;
    } on FunctionException catch (e) {
      throw _toException(e);
    }
  }

  /// HR — update whitelisted 201 fields (audited). Pass [extra] for any
  /// additional server-side whitelisted fields not covered by named params.
  Future<void> update201({
    required String employee201Id,
    String? employmentStatus,
    String? dateHired,
    String? civilStatus,
    String? address,
    Map<String, dynamic>? extra,
  }) async {
    try {
      await _client.functions.invoke(
        'employee-201-api/201',
        method: HttpMethod.patch,
        body: {
          'employee_201_id': employee201Id,
          'employment_status': ?employmentStatus,
          'date_hired': ?dateHired,
          'civil_status': ?civilStatus,
          'address': ?address,
          ...?extra,
        },
      );
    } on FunctionException catch (e) {
      throw _toException(e);
    }
  }

  /// HR — set/replace government statutory numbers (audited).
  Future<void> updateStatutory({
    required String employee201Id,
    String? sssNo,
    String? philhealthNo,
    String? pagibigNo,
    String? tinNo,
  }) async {
    try {
      await _client.functions.invoke(
        'employee-201-api/statutory',
        method: HttpMethod.put,
        body: {
          'employee_201_id': employee201Id,
          'sss_no': ?sssNo,
          'philhealth_no': ?philhealthNo,
          'pagibig_no': ?pagibigNo,
          'tin_no': ?tinNo,
        },
      );
    } on FunctionException catch (e) {
      throw _toException(e);
    }
  }

  /// HR — read the 201 change log (created / updated / statutory_updated).
  Future<List<AuditEntry>> getAudit(String employee201Id) async {
    try {
      final res = await _client.functions.invoke(
        'employee-201-api/audit',
        method: HttpMethod.get,
        queryParameters: {'employee_201_id': employee201Id},
      );
      final data = res.data;
      final list = data is List ? data : ((data as Map)['audit'] as List);
      return list
          .map((e) => AuditEntry.fromMap(e as Map<String, dynamic>))
          .toList();
    } on FunctionException catch (e) {
      throw _toException(e);
    }
  }

  /// Employee — list approved documents from the onboarding-documents bucket
  /// (latest upload per type).
  Future<List<Map<String, dynamic>>> getDocuments() async {
    try {
      final res = await _client.functions.invoke(
        'employee-201-api/documents',
        method: HttpMethod.get,
      );
      final data = res.data;
      if (data is List) return data.cast<Map<String, dynamic>>();
      return ((data as Map)['documents'] as List).cast<Map<String, dynamic>>();
    } on FunctionException catch (e) {
      throw _toException(e);
    }
  }

  Employee201Exception _toException(FunctionException e) {
    final details = e.details;
    if (details is Map) {
      return Employee201Exception(
          details['error'] as String? ?? '201 file error');
    }
    return const Employee201Exception('Something went wrong, please try again.');
  }
}
