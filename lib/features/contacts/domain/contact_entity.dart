class ContactEntity {
  final String id;
  final String name;
  final String phoneNumber;
  final String? email;
  final String? avatar;
  final DateTime? lastContactTime;

  const ContactEntity({
    required this.id,
    required this.name,
    required this.phoneNumber,
    this.email,
    this.avatar,
    this.lastContactTime,
  });

  ContactEntity copyWith({
    String? id,
    String? name,
    String? phoneNumber,
    String? email,
    String? avatar,
    DateTime? lastContactTime,
  }) {
    return ContactEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      avatar: avatar ?? this.avatar,
      lastContactTime: lastContactTime ?? this.lastContactTime,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ContactEntity && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'ContactEntity(id: $id, name: $name, phoneNumber: $phoneNumber)';
  }
}
