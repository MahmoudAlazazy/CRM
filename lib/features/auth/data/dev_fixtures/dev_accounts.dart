import '../../domain/app_role.dart';
import '../../domain/demo_account.dart';

// ---------------------------------------------------------------------------
// DEV FIXTURES ONLY — NOT REAL CREDENTIALS.
//
// These accounts exist so the app can be opened without a backend. There is no
// server: sign-in compares against this list in memory. Nothing here is a real
// password, token or key, and none of it may be reused for a real deployment.
// Delete this folder once authentication talks to a real API.
// ---------------------------------------------------------------------------

/// The demo sign-in list. One password for every account.
abstract final class DemoAccounts {
  static const String password = 'sakna123';

  static const List<DemoAccount> all = <DemoAccount>[
    DemoAccount(
      email: 'owner@company.com',
      password: password,
      name: 'أحمد الشريف',
      role: AppRole.companyOwner,
      company: 'سكنا للتسويق العقاري',
      status: 'متاح',
      lastSeen: 'النهارده ٩:٠٥ ص',
      phone: '٠١٠ ٠١٢٣ ٤٥٦٧',
    ),
    DemoAccount(
      email: 'manager@company.com',
      password: password,
      name: 'هالة سعيد',
      role: AppRole.teamManager,
      company: 'سكنا للتسويق العقاري',
      status: 'مشغول',
      lastSeen: 'النهارده ٨:٥٠ ص',
      phone: '٠١١ ٢٣٤٥ ٦٧٨٩',
    ),
    DemoAccount(
      email: 'sales@company.com',
      password: password,
      name: 'عمر حسن',
      role: AppRole.sales,
      company: 'سكنا للتسويق العقاري',
      status: 'متاح',
      lastSeen: 'النهارده ٨:٤٥ ص',
      phone: '٠١٠ ٢٣٤٥ ٦٧٨٩',
    ),
    DemoAccount(
      email: 'assistant@company.com',
      password: password,
      name: 'ياسمين فؤاد',
      role: AppRole.assistant,
      company: 'سكنا للتسويق العقاري',
      status: 'بريك',
      lastSeen: 'النهارده ٩:١٠ ص',
      phone: '٠١٢ ٣٤٥٦ ٧٨٩٠',
    ),
    DemoAccount(
      email: 'system@instinct.com',
      password: password,
      name: 'محمود عزت',
      role: AppRole.systemOwner,
      company: 'Instinct',
      status: 'متاح',
      lastSeen: 'النهارده ٩:١٥ ص',
      phone: '٠١٠ ٩٨٧٦ ٥٤٣٢',
    ),
  ];

  static DemoAccount? byEmail(String email) {
    final String needle = email.trim().toLowerCase();
    for (final DemoAccount account in all) {
      if (account.email == needle) {
        return account;
      }
    }
    return null;
  }
}
