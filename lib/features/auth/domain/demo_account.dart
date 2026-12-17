import 'app_role.dart';

/// One demo account: the sign-in list and the profile حسابي shows.
class DemoAccount {
  const DemoAccount({
    required this.email,
    required this.password,
    required this.name,
    required this.role,
    required this.company,
    required this.status,
    required this.lastSeen,
    required this.phone,
  });

  final String email;
  final String password;
  final String name;
  final AppRole role;
  final String company;
  final String status;
  final String lastSeen;
  final String phone;
}
