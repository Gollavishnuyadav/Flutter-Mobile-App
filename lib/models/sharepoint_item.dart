class SharePointItem {
  final String id;
  final String employeeName; // Title
  final String employeeId;   // field_1
  final String supervisorName; // field_2
  final String supervisorId;   // This was missing, adding it now
  final String status;       // field_3
  final String observationDate; // field_4
  final String designation;  // field_6
  final String location;     // field_7
  final String team;         // field_8
  final String editorEmail;  // field_14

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
    required this.editorEmail,
  });

  factory SharePointItem.fromJson(Map<String, dynamic> json) {
    final fields = json['fields'] ?? {};
    // 🔹 Use the root 'id' as it's the one required for Graph API item operations
    final itemId = json['id']?.toString() ?? fields['id']?.toString() ?? '';

    return SharePointItem(
      id: itemId,
      employeeName: fields['Title'] ?? fields['LinkTitle'] ?? '',
      employeeId: fields['field_1'] ?? '',
      supervisorName: fields['field_2'] ?? '',
      supervisorId: fields['SupervisorID'] ?? 'FT019505', // Default if not in JSON
      status: fields['field_3'] ?? '',
      observationDate: fields['field_4'] ?? '',
      designation: fields['field_6'] ?? '',
      location: fields['field_7'] ?? '',
      team: fields['field_8'] ?? '',
      editorEmail: fields['field_14'] ?? '',
    );
  }
}
