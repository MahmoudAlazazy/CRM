/// The signed-in person's own details, as the server holds them.
class MyProfile {
  const MyProfile({
    required this.fullName,
    required this.email,
    required this.phone,
    required this.roleName,
    required this.companyName,
    this.avatarUrl,
  });

  final String fullName;
  final String email;
  final String phone;
  final String roleName;
  final String companyName;

  /// Path on the API for the uploaded picture, or null when there is none.
  final String? avatarUrl;

  MyProfile copyWith({String? avatarUrl}) => MyProfile(
    fullName: fullName,
    email: email,
    phone: phone,
    roleName: roleName,
    companyName: companyName,
    avatarUrl: avatarUrl ?? this.avatarUrl,
  );
}
