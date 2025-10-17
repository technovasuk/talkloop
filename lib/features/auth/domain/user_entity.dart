class UserEntity {
  final String id;
  final String email;
  final String? displayName;
  final String? photoURL;
  final String? phoneNumber;

  const UserEntity({
    required this.id,
    required this.email,
    this.displayName,
    this.photoURL,
    this.phoneNumber,
  });

  factory UserEntity.fromFirebaseUser(dynamic user) {
    return UserEntity(
      id: user.uid,
      email: user.email ?? '',
      displayName: user.displayName,
      photoURL: user.photoURL,
      phoneNumber: user.phoneNumber,
    );
  }
}
