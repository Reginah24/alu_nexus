enum ApplicationStatus { pending, accepted, rejected }

class Application {
  final String id;
  final String opportunityId;
  final String opportunityTitle;
  final String studentUid;
  final String studentName;
  final String message;
  final ApplicationStatus status;
  final DateTime createdAt;

  Application({
    required this.id,
    required this.opportunityId,
    required this.opportunityTitle,
    required this.studentUid,
    required this.studentName,
    required this.message,
    this.status = ApplicationStatus.pending,
    required this.createdAt,
  });

  factory Application.fromMap(Map<String, dynamic> map, String id) {
    return Application(
      id: id,
      opportunityId: map['opportunityId'] ?? '',
      opportunityTitle: map['opportunityTitle'] ?? '',
      studentUid: map['studentUid'] ?? '',
      studentName: map['studentName'] ?? '',
      message: map['message'] ?? '',
      status: ApplicationStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => ApplicationStatus.pending,
      ),
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'opportunityId': opportunityId,
      'opportunityTitle': opportunityTitle,
      'studentUid': studentUid,
      'studentName': studentName,
      'message': message,
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
