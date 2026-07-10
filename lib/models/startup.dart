enum VerificationStatus { pending, verified, rejected }

class Startup {
  final String id;
  final String ownerUid;
  final String name;
  final String description;
  final String industry;
  final String? logoUrl;
  final String? website;
  final VerificationStatus status;
  final DateTime createdAt;

  Startup({
    required this.id,
    required this.ownerUid,
    required this.name,
    required this.description,
    required this.industry,
    this.logoUrl,
    this.website,
    this.status = VerificationStatus.pending,
    required this.createdAt,
  });

  factory Startup.fromMap(Map<String, dynamic> map, String id) {
    return Startup(
      id: id,
      ownerUid: map['ownerUid'] ?? '',
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      industry: map['industry'] ?? '',
      logoUrl: map['logoUrl'],
      website: map['website'],
      status: VerificationStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => VerificationStatus.pending,
      ),
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'ownerUid': ownerUid,
      'name': name,
      'description': description,
      'industry': industry,
      'logoUrl': logoUrl,
      'website': website,
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
