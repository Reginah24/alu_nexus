class Opportunity {
  final String id;
  final String startupId;
  final String startupName;
  final String title;
  final String description;
  final String category; // e.g. Software Dev, Design, Marketing
  final List<String> requiredSkills;
  final bool isRemote;
  final DateTime deadline;
  final DateTime createdAt;
  final bool isOpen;

  Opportunity({
    required this.id,
    required this.startupId,
    required this.startupName,
    required this.title,
    required this.description,
    required this.category,
    this.requiredSkills = const [],
    this.isRemote = true,
    required this.deadline,
    required this.createdAt,
    this.isOpen = true,
  });

  factory Opportunity.fromMap(Map<String, dynamic> map, String id) {
    return Opportunity(
      id: id,
      startupId: map['startupId'] ?? '',
      startupName: map['startupName'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      category: map['category'] ?? '',
      requiredSkills: List<String>.from(map['requiredSkills'] ?? []),
      isRemote: map['isRemote'] ?? true,
      deadline: map['deadline'] != null
          ? DateTime.parse(map['deadline'])
          : DateTime.now(),
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
      isOpen: map['isOpen'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'startupId': startupId,
      'startupName': startupName,
      'title': title,
      'description': description,
      'category': category,
      'requiredSkills': requiredSkills,
      'isRemote': isRemote,
      'deadline': deadline.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'isOpen': isOpen,
    };
  }
}
