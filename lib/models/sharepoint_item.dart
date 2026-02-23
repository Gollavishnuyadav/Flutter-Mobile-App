// class SharePointItem {
//   final String title;
//   final String department;
//
//   SharePointItem({
//     required this.title,
//     required this.department,
//   });
//
//   factory SharePointItem.fromJson(Map<String, dynamic> json) {
//     final fields = json['fields'];
//
//
//     return SharePointItem(
//       title: fields['EmployeeFLID'] ?? '',
//       department: fields['EmployeeFLID'] ?? '',
//     );
//   }
// }

class SharePointItem {
  final String employeeName;
  final String employeeId;
  final String supervisorName;
  final String supervisorId;
  final String observationDate;
  final String location;

  SharePointItem({
    required this.employeeName,
    required this.employeeId,
    required this.supervisorName,
    required this.supervisorId,
    required this.observationDate,
    required this.location,
  });

  factory SharePointItem.fromJson(Map<String, dynamic> json) {
    final fields = json['fields'];

    return SharePointItem(
      employeeName: fields['EmployeeName'] ?? '',
      employeeId: fields['EmployeeFLID'] ?? '',
      supervisorName: fields['SupervisorName'] ?? '',
      supervisorId: fields['SupervisorFLID'] ?? '',
      observationDate: fields['OBSDate'] ?? '',
      location: fields['Location'] ?? '',
    );
  }
}
