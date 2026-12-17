import '../employee_profile.dart';
import '../staff_repository.dart';

/// Reads the profile the dashboard opens when a manager taps an employee.
class GetEmployeeProfile {
  const GetEmployeeProfile(this._repository);

  final StaffRepository _repository;

  Future<EmployeeProfile> call() => _repository.getEmployeeProfile();
}
