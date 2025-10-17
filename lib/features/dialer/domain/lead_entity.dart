class LeadEntity {
  final String id;
  final String name;
  final String phone;
  final String? email;
  final String? company;
  final String? notes;
  final bool isDnc; // Do Not Call
  final String timezone;
  final List<String> workHours; // e.g., ['09:00-17:00', '09:00-17:00', ...]
  final DateTime? lastContacted;
  final String? lastOutcome;

  const LeadEntity({
    required this.id,
    required this.name,
    required this.phone,
    this.email,
    this.company,
    this.notes,
    this.isDnc = false,
    this.timezone = 'UTC',
    this.workHours = const ['09:00-17:00', '09:00-17:00', '09:00-17:00', '09:00-17:00', '09:00-17:00', '09:00-17:00', '09:00-17:00'],
    this.lastContacted,
    this.lastOutcome,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'company': company,
      'notes': notes,
      'isDnc': isDnc,
      'timezone': timezone,
      'workHours': workHours,
      'lastContacted': lastContacted?.toIso8601String(),
      'lastOutcome': lastOutcome,
    };
  }

  factory LeadEntity.fromJson(Map<String, dynamic> json) {
    return LeadEntity(
      id: json['id'],
      name: json['name'],
      phone: json['phone'],
      email: json['email'],
      company: json['company'],
      notes: json['notes'],
      isDnc: json['isDnc'] ?? false,
      timezone: json['timezone'] ?? 'UTC',
      workHours: List<String>.from(json['workHours'] ?? ['09:00-17:00', '09:00-17:00', '09:00-17:00', '09:00-17:00', '09:00-17:00', '09:00-17:00', '09:00-17:00']),
      lastContacted: json['lastContacted'] != null ? DateTime.parse(json['lastContacted']) : null,
      lastOutcome: json['lastOutcome'],
    );
  }
}
