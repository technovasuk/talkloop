class CampaignEntity {
  final String id;
  final String name;
  final String description;
  final List<String> leadIds;
  final int pacingSec; // Seconds between calls
  final bool isActive;
  final DateTime createdAt;
  final DateTime? completedAt;

  const CampaignEntity({
    required this.id,
    required this.name,
    required this.description,
    required this.leadIds,
    this.pacingSec = 30,
    this.isActive = false,
    required this.createdAt,
    this.completedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'leadIds': leadIds,
      'pacingSec': pacingSec,
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
    };
  }

  factory CampaignEntity.fromJson(Map<String, dynamic> json) {
    return CampaignEntity(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      leadIds: List<String>.from(json['leadIds']),
      pacingSec: json['pacingSec'] ?? 30,
      isActive: json['isActive'] ?? false,
      createdAt: DateTime.parse(json['createdAt']),
      completedAt: json['completedAt'] != null ? DateTime.parse(json['completedAt']) : null,
    );
  }
}
