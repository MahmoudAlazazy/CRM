import 'employee_profile.dart';

abstract interface class StaffRepository {
  Future<EmployeeProfile> getEmployeeProfile();
}
