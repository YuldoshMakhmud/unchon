class AppUser {
  final String uid;
  final String email;
  final bool isAdmin;

  const AppUser({
    required this.uid,
    required this.email,
    required this.isAdmin,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppUser &&
          runtimeType == other.runtimeType &&
          uid == other.uid &&
          email == other.email &&
          isAdmin == other.isAdmin;

  @override
  int get hashCode => Object.hash(uid, email, isAdmin);
}
