class SharePointItem {
  final String id;
  final String employeeName;
  final String employeeId;
  final String supervisorName;
  final String supervisorId;
  final String status;
  final String observationDate;
  final String designation;
  final String location;
  final String team;
  final String timeInRole;
  final String editorEmail;
  final Map<String, dynamic> rawFields;

  SharePointItem({
    required this.id,
    required this.employeeName,
    required this.employeeId,
    required this.supervisorName,
    required this.supervisorId,
    required this.status,
    required this.observationDate,
    required this.designation,
    required this.location,
    required this.team,
    required this.timeInRole,
    required this.editorEmail,
    required this.rawFields,
  });

  static String _extractValue(dynamic field) {
    if (field == null) return '';
    if (field is String) return field.trim();
    if (field is Map) {
      return (field['LookupValue'] ?? field['LookupId'] ?? field['Email'] ?? field['email'] ?? '').toString().trim();
    }
    return field.toString().trim();
  }

  factory SharePointItem.fromJson(Map<String, dynamic> json) {
    final fields = json['fields'] ?? {};
    final itemId = json['id']?.toString() ?? fields['id']?.toString() ?? '';

    // Extract email with priority
    String email = '';
    if (json['lastModifiedBy']?['user'] != null) {
      email = _extractValue(json['lastModifiedBy']['user']).toLowerCase();
    }
    if (email.isEmpty || email == 'false') {
      email = _extractValue(fields['field_14']).toLowerCase();
    }
    if (email.isEmpty) {
      email = _extractValue(fields['Author']).toLowerCase();
    }

    return SharePointItem(
      id: itemId,
      employeeName: _extractValue(fields['Title'] ?? fields['LinkTitle']),
      employeeId: _extractValue(fields['field_1']),
      supervisorName: _extractValue(fields['field_2']),
      supervisorId: _extractValue(fields['field_5']).isEmpty ? 'FT019505' : _extractValue(fields['field_5']),
      status: _extractValue(fields['field_3']),
      observationDate: _extractValue(fields['field_4']),
      designation: _extractValue(fields['field_6']),
      location: _extractValue(fields['field_7']),
      team: _extractValue(fields['field_8']),
      timeInRole: _extractValue(fields['field_9']),
      editorEmail: email,
      rawFields: fields,
    );
  }
}
