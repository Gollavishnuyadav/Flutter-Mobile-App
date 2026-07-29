class Employee {
  final String flid;
  final String name;
  final String email;

  Employee({
    required this.flid,
    required this.name,
    required this.email,
  });

  factory Employee.fromJson(Map<String, dynamic> json) {
    final fields = json['fields'] ?? {};
    return Employee(
      flid: fields['FLID']?.toString() ?? '',
      name: fields['EmployeeName']?.toString() ?? '',
      email: fields['EmployeeEmailAddress']?.toString() ?? '',
    );
  }
}
