class RA {
  final String raId;
  final String name;
  final String employeeId;
  final String assignedMpId;
  final String assignedMpName;
  final String constituency;
  double taDAUsed;

  RA({
    required this.raId,
    required this.name,
    required this.employeeId,
    required this.assignedMpId,
    required this.assignedMpName,
    required this.constituency,
    this.taDAUsed = 0,
  });

  factory RA.fromMap(Map<String, dynamic> map, String id) {
    return RA(
      raId: id,
      name: map['name'] ?? '',
      employeeId: map['employeeId'] ?? '',
      assignedMpId: map['assignedMpId'] ?? '',
      assignedMpName: map['assignedMpName'] ?? '',
      constituency: map['constituency'] ?? '',
      taDAUsed: (map['taDAUsed'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'employeeId': employeeId,
      'assignedMpId': assignedMpId,
      'assignedMpName': assignedMpName,
      'constituency': constituency,
      'taDAUsed': taDAUsed,
    };
  }
}
