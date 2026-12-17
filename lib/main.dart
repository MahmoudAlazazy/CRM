import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/di/app_scope.dart';
import 'features/conversations/data/mock_conversation_repository.dart';
import 'features/conversations/domain/usecases/get_conversation_thread.dart';
import 'features/conversations/domain/usecases/get_conversations.dart';
import 'features/home/data/mock_home_repository.dart';
import 'features/home/domain/usecases/get_home_overview.dart';
import 'features/leads/data/mock_leads_repository.dart';
import 'features/leads/domain/usecases/get_lead_profile.dart';
import 'features/leads/domain/usecases/get_leads.dart';
import 'features/leads/domain/usecases/get_pipeline.dart';
import 'features/onboarding/data/mock_onboarding_repository.dart';
import 'features/onboarding/domain/usecases/complete_onboarding.dart';
import 'features/onboarding/domain/usecases/get_setup_options.dart';
import 'features/staff/data/mock_staff_repository.dart';
import 'features/staff/domain/usecases/get_employee_profile.dart';
import 'features/today/data/mock_today_repository.dart';
import 'features/today/domain/usecases/get_today_work.dart';

/// Composition root: the only place that knows which implementations exist.
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
    ),
  );

  const MockLeadsRepository leadsRepository = MockLeadsRepository();
  const MockHomeRepository homeRepository = MockHomeRepository();
  const MockConversationRepository conversationRepository =
      MockConversationRepository();
  const MockOnboardingRepository onboardingRepository =
      MockOnboardingRepository();
  const MockStaffRepository staffRepository = MockStaffRepository();
  const MockTodayRepository todayRepository = MockTodayRepository();

  runApp(
    const AppScope(
      dependencies: AppDependencies(
        getHomeOverview: GetHomeOverview(homeRepository),
        getLeads: GetLeads(leadsRepository),
        getLeadProfile: GetLeadProfile(leadsRepository),
        getConversations: GetConversations(conversationRepository),
        getConversationThread: GetConversationThread(conversationRepository),
        getPipeline: GetPipeline(leadsRepository),
        getSetupOptions: GetSetupOptions(onboardingRepository),
        completeOnboarding: CompleteOnboarding(onboardingRepository),
        getEmployeeProfile: GetEmployeeProfile(staffRepository),
        getTodayWork: GetTodayWork(todayRepository),
      ),
      child: SaknaApp(),
    ),
  );
}
