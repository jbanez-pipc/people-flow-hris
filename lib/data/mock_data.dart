/// Mock data for PeopleFlow's PH HRIS demo content, ported from the design's
/// `ME`, `LEAVE_BALANCES`, `LEAVE_TYPES`, `make*` factories and static lists.
library;

String _formatNumber(int n) {
  final digits = n.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
    buffer.write(digits[i]);
  }
  return buffer.toString();
}

/// The signed-in employee, ported from `ME`.
class Employee {
  const Employee({
    required this.name,
    required this.firstName,
    required this.role,
    required this.dept,
    required this.empId,
    required this.employmentType,
    required this.dateHired,
    required this.manager,
    required this.office,
    required this.email,
    required this.mobile,
  });

  final String name;
  final String firstName;
  final String role;
  final String dept;
  final String empId;
  final String employmentType;
  final String dateHired;
  final String manager;
  final String office;
  final String email;
  final String mobile;
}

const me = Employee(
  name: 'Belle Santos',
  firstName: 'Belle',
  role: 'Product Designer',
  dept: 'Design & Brand',
  empId: 'PF-2024-0188',
  employmentType: 'Regular',
  dateHired: 'Mar 4, 2024',
  manager: 'Rafael Cruz',
  office: 'BGC, Taguig',
  email: 'belle.santos@peopleflow.ph',
  mobile: '+63 917 555 0188',
);

/// Leave balance summary, ported from `LEAVE_BALANCES`.
class LeaveBalance {
  const LeaveBalance({required this.type, required this.used, required this.total, required this.color});

  final String type;
  final int used;
  final int total;
  final String color;
}

const leaveBalances = [
  LeaveBalance(type: 'Vacation', used: 6, total: 15, color: 'orange'),
  LeaveBalance(type: 'Sick', used: 2, total: 15, color: 'blue'),
  LeaveBalance(type: 'Emergency', used: 1, total: 5, color: 'green'),
];

/// Leave types offered when filing a request, ported from `LEAVE_TYPES`.
const leaveTypes = ['Vacation Leave', 'Sick Leave', 'Emergency Leave', 'Bereavement Leave', 'Birthday Leave'];

/// One row of leave history, ported from `makeLeave`.
class LeaveRecord {
  const LeaveRecord({
    required this.id,
    required this.type,
    required this.color,
    required this.status,
    required this.statusColor,
    required this.range,
    required this.days,
    required this.filed,
    required this.reason,
  });

  final String id;
  final String type;
  final String color;
  final String status;
  final String statusColor;
  final String range;
  final int days;
  final String filed;
  final String reason;
}

const _leaveTypeOptions = [
  ('Vacation Leave', 'orange'),
  ('Sick Leave', 'blue'),
  ('Emergency Leave', 'green'),
  ('Birthday Leave', 'orange'),
];

const _leaveStatusOptions = [
  ('Approved', 'green'),
  ('Pending', 'yellow'),
  ('Approved', 'green'),
  ('Rejected', 'red'),
  ('Approved', 'green'),
];

const _leaveMonths = ['May', 'Apr', 'Mar', 'Feb', 'Jan', 'Dec', 'Nov', 'Oct'];

const _leaveReasons = [
  'Family vacation in Baguio',
  'Flu and fever',
  'Household emergency',
  'Birthday rest day',
  'Medical check-up',
];

LeaveRecord makeLeave(int i) {
  final ty = _leaveTypeOptions[i % _leaveTypeOptions.length];
  final st = _leaveStatusOptions[i % _leaveStatusOptions.length];
  final m = _leaveMonths[(i ~/ 2) % _leaveMonths.length];
  final d1 = 3 + (i * 5) % 22;
  final days = 1 + (i % 3);
  return LeaveRecord(
    id: 'lv$i',
    type: ty.$1,
    color: ty.$2,
    status: st.$1,
    statusColor: st.$2,
    range: days > 1 ? '$m $d1–${d1 + days} 2026' : '$m $d1, 2026',
    days: days,
    filed: '$m ${d1 - 4 < 1 ? 1 : d1 - 4}',
    reason: _leaveReasons[i % _leaveReasons.length],
  );
}

/// One notification, ported from `makeNotif`.
class NotificationItem {
  const NotificationItem({
    required this.id,
    required this.icon,
    required this.color,
    required this.title,
    required this.body,
    required this.time,
    required this.unread,
  });

  final String id;
  final String icon;
  final String color;
  final String title;
  final String body;
  final String time;
  final bool unread;

  NotificationItem copyWith({bool? unread}) => NotificationItem(
        id: id,
        icon: icon,
        color: color,
        title: title,
        body: body,
        time: time,
        unread: unread ?? this.unread,
      );
}

class _NotifSeed {
  const _NotifSeed(this.icon, this.color, this.title, this.body, this.time, this.unread);
  final String icon;
  final String color;
  final String title;
  final String body;
  final String time;
  final bool unread;
}

const _notifSeeds = [
  _NotifSeed('checkCircle', 'green', 'Leave approved',
      'Your vacation leave for May 12–14 was approved by Rafael Cruz.', '2m ago', true),
  _NotifSeed('fileText', 'blue', 'Payslip available', 'Your payslip for May 1–15, 2026 is now ready to view.',
      '1h ago', true),
  _NotifSeed('upload', 'orange', 'Document reupload required',
      'Your NBI Clearance needs to be re-submitted. Tap to upload.', '3h ago', true),
  _NotifSeed('clock', 'yellow', 'Missed clock-out',
      'You forgot to clock out yesterday. Please file a correction.', '1d ago', false),
  _NotifSeed('bell', 'orange', 'Holiday reminder', 'June 12 (Independence Day) is a regular holiday. No work.',
      '2d ago', false),
  _NotifSeed('shield', 'blue', 'Statutory update', 'Your PhilHealth contribution table was updated for 2026.',
      '3d ago', false),
];

NotificationItem makeNotif(int i) {
  final n = _notifSeeds[i % _notifSeeds.length];
  return NotificationItem(
    id: 'nt$i',
    icon: n.icon,
    color: n.color,
    title: n.title,
    body: n.body,
    time: n.time,
    unread: i < 3 ? n.unread : false,
  );
}

/// One payslip row, ported from `makePayslip`.
class Payslip {
  const Payslip({
    required this.id,
    required this.period,
    required this.net,
    required this.gross,
    required this.payDate,
    required this.status,
  });

  final String id;
  final String period;
  final String net;
  final String gross;
  final String payDate;
  final String status;
}

const _payslipPeriods = [
  'May 16–31, 2026',
  'May 1–15, 2026',
  'Apr 16–30, 2026',
  'Apr 1–15, 2026',
  'Mar 16–31, 2026',
  'Mar 1–15, 2026',
  'Feb 16–28, 2026',
  'Feb 1–15, 2026',
  'Jan 16–31, 2026',
  'Jan 1–15, 2026',
  'Dec 16–31, 2025',
  'Dec 1–15, 2025',
];

Payslip makePayslip(int i) {
  final period = _payslipPeriods[i % _payslipPeriods.length];
  final net = 38420 + (i % 4) * 1240 - (i % 3) * 530;
  return Payslip(
    id: 'ps$i',
    period: period,
    net: _formatNumber(net),
    gross: _formatNumber(net + 12380),
    payDate: period.split('–')[0],
    status: i == 0 ? 'New' : 'Released',
  );
}

/// One daily time record row, ported from `makeDTR`.
class DtrRecord {
  const DtrRecord({
    required this.id,
    required this.day,
    required this.dow,
    required this.month,
    required this.status,
    required this.statusColor,
    required this.timeIn,
    required this.timeOut,
    required this.hours,
  });

  final String id;
  final int day;
  final String dow;
  final String month;
  final String status;
  final String statusColor;
  final String timeIn;
  final String timeOut;
  final String hours;
}

const _dtrStatuses = [
  ('On Time', 'green'),
  ('On Time', 'green'),
  ('Late', 'yellow'),
  ('On Time', 'green'),
  ('Leave', 'blue'),
  ('On Time', 'green'),
  ('Absent', 'red'),
];

const _dows = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

DtrRecord makeDTR(int i) {
  final st = _dtrStatuses[i % _dtrStatuses.length];
  final day = 31 - i;
  final isOff = st.$1 == 'Absent' || st.$1 == 'Leave';
  return DtrRecord(
    id: 'dtr$i',
    day: day,
    dow: _dows[(day + 2) % 7],
    month: 'May',
    status: st.$1,
    statusColor: st.$2,
    timeIn: isOff ? '—' : (st.$1 == 'Late' ? '9:24 AM' : '8:5${i % 6} AM'),
    timeOut: isOff ? '—' : '6:0${i % 6} PM',
    hours: isOff ? '0.0' : '9.${i % 3}',
  );
}

/// 201-file onboarding checklist item, ported from `ONBOARD_DOCS`.
class OnboardDoc {
  const OnboardDoc({required this.name, required this.category, required this.status, required this.color});

  final String name;
  final String category;
  final String status;
  final String color;
}

const onboardDocs = [
  OnboardDoc(name: 'Signed Job Offer', category: 'Employment', status: 'Approved', color: 'green'),
  OnboardDoc(name: 'SSS Number (E-1/E-4)', category: 'Statutory', status: 'Approved', color: 'green'),
  OnboardDoc(name: 'PhilHealth MDR', category: 'Statutory', status: 'Under Review', color: 'yellow'),
  OnboardDoc(name: 'Pag-IBIG MID Number', category: 'Statutory', status: 'Submitted', color: 'blue'),
  OnboardDoc(name: 'BIR Form 2316', category: 'Statutory', status: 'Reupload Required', color: 'orange'),
  OnboardDoc(name: 'NBI Clearance', category: 'Compliance', status: 'Rejected', color: 'red'),
  OnboardDoc(name: 'Birth Certificate (PSA)', category: 'Gov IDs', status: 'Missing', color: 'grey'),
  OnboardDoc(name: 'Medical Exam Results', category: 'Compliance', status: 'Missing', color: 'grey'),
];

/// Document vault entry, ported from `VAULT_DOCS`.
class VaultDoc {
  const VaultDoc({required this.id, required this.name, required this.type, required this.size, required this.date});

  final String id;
  final String name;
  final String type;
  final String size;
  final String date;
}

const _vaultNames = [
  'Employment Contract',
  'Confidentiality Agreement',
  'SSS E-1 Form',
  'PhilHealth MDR',
  'Pag-IBIG MID',
  'BIR 2316 (2025)',
  'NBI Clearance',
  'Cert. of Employment',
  'Payslip Jan 2026',
  'Performance Review Q1',
  'Company ID Photo',
  'Health Card Enrollment',
];

const _vaultMonths = ['May', 'Apr', 'Mar', 'Feb'];

final vaultDocs = List<VaultDoc>.generate(_vaultNames.length, (i) {
  final type = i % 3 == 0 ? 'PDF' : (i % 3 == 1 ? 'JPG' : 'PDF');
  final size = '${(0.4 + (i % 5) * 0.6).toStringAsFixed(1)} MB';
  final date = '${_vaultMonths[i % 4]} ${2 + i}, 2026';
  return VaultDoc(id: 'vd$i', name: _vaultNames[i], type: type, size: size, date: date);
});

/// Audit trail entry, ported from `AUDIT`.
class AuditEntry {
  const AuditEntry({
    required this.id,
    required this.action,
    required this.detail,
    required this.icon,
    required this.time,
  });

  final String id;
  final String action;
  final String detail;
  final String icon;
  final String time;
}

const _auditActs = [
  ('Document viewed', 'HR Admin viewed your BIR 2316', 'fileText'),
  ('Profile updated', 'You updated your contact number', 'edit'),
  ('Leave filed', 'Vacation Leave for May 12–14', 'calendar'),
  ('Document uploaded', 'You uploaded NBI Clearance', 'upload'),
  ('Status changed', 'PhilHealth MDR moved to Under Review', 'shield'),
  ('Clock in', 'On-time at BGC, Taguig', 'fingerprint'),
];

final auditEntries = List<AuditEntry>.generate(18, (i) {
  final a = _auditActs[i % _auditActs.length];
  final hour = 8 + (i % 9);
  final minute = (i * 7) % 60;
  final minuteStr = minute < 10 ? '0$minute' : '$minute';
  final ampm = i % 2 == 1 ? 'PM' : 'AM';
  return AuditEntry(
    id: 'au$i',
    action: a.$1,
    detail: a.$2,
    icon: a.$3,
    time: 'May ${28 - i}, 2026 · $hour:$minuteStr $ampm',
  );
});
