import '../domain/employee_profile.dart';
import '../domain/staff_repository.dart';
import 'mock_staff_data.dart';

class MockStaffRepository implements StaffRepository {
  const MockStaffRepository();

  @override
  Future<EmployeeProfile> getEmployeeProfile() async => MockStaffData.omar;
}
