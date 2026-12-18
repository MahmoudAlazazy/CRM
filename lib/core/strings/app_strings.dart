import '../utils/arabic_digits.dart';

/// Every user-facing label in Sakna CRM lives here.
///
/// Demo content (names, amounts, dates) lives in the mock repositories, not
/// here, so the UI never hardcodes copy.
abstract final class AppStrings {
  // Brand.
  static const String brandName = 'سكنا';
  static const String brandTagline = 'إدارة علاقات العملاء';

  // Login.
  static const String loginWorkspace = 'مساحة عمل فريق المبيعات';
  static const String loginHeadlineFirst = 'كل عميل.';
  static const String loginHeadlineSecond = 'خطوة جاية واضحة.';
  static const String loginHeroSubtitle =
      'تابع عملاءك وميعادتك، واعرف أنهي وحدة تناسب كل عميل.';
  static const String loginTitle = 'تسجيل الدخول';
  static const String loginSubtitle = 'ادخل بحساب الشغل علشان تبدأ يومك.';
  static const String emailLabel = 'البريد الإلكتروني';
  static const String emailHint = 'sales@example.com';
  static const String passwordLabel = 'كلمة المرور';
  static const String passwordHint = '••••••••';
  static const String loginAction = 'دخول';
  static const String forgotPassword = 'نسيت كلمة المرور؟';

  // Forgot / reset password.
  static const String forgotEyebrow = 'استعادة الحساب';
  static const String forgotTitle = 'نسيت كلمة المرور؟';
  static const String forgotSubtitle = 'اكتب بريد حسابك، وهنبعتلك كود من ٦ أرقام.';
  static const String forgotHint =
      'الكود صالح ٣٠ دقيقة ولمرة واحدة. لو البريد مش مسجّل عندنا، مش هيوصلك حاجة.';
  static const String forgotAction = 'ابعت الكود';
  static const String forgotEmailInvalid = 'اكتب بريد إلكتروني صحيح.';
  static const String forgotSandboxNotice =
      'الإرسال التجريبي بيوصل لبريد صاحب الحساب بس. لو بريدك مش هو، الكود مش هيوصلك لحد ما نفعّل الدومين.';
  static const String forgotDeliveryFailed =
      'الإرسال مش شغال دلوقتي. جرّب تاني بعد شوية أو كلّم الدعم.';
  static const String forgotUnavailable = 'الخدمة مش متاحة في النسخة دي.';
  // Signup email confirmation.
  static const String verifyEyebrow = 'تأكيد البريد';
  static const String verifyTitle = 'أكد بريدك';
  static const String verifySubtitle = 'بعتنالك كود من ٦ أرقام على بريدك.';
  static const String verifySentTo = 'الكود اتبعت على';
  static const String verifyCodeLabel = 'كود التأكيد';
  static const String verifyHint =
      'الكود صالح ١٠ دقايق ولمرة واحدة. الحساب مش هيتعمل غير لما يتأكد.';
  static const String verifyAction = 'تأكيد وإنشاء الحساب';
  static const String verifyCodeInvalid = 'الكود ٦ أرقام.';
  static const String verifyResend = 'ابعته تاني';
  static String verifyResendIn(int seconds) =>
      'ابعته تاني بعد ${ArabicDigits.of(seconds)} ثانية';
  static const String verifyUnavailable = 'التأكيد مش متاح في النسخة دي.';
  static const String verifySandboxNote =
      'الإرسال التجريبي بيوصل لبريد صاحب الحساب بس لحد ما نفعّل الدومين.';

  static const String resetEyebrow = 'استعادة الحساب';
  static const String resetTitle = 'كود التحقق';
  static const String resetSubtitle = 'الكود صالح ٣٠ دقيقة ولمرة واحدة.';
  static const String resetSentTo = 'الكود اتبعت على';
  static const String resetResend = 'ابعته تاني';
  static String resetResendIn(int seconds) =>
      'ابعته تاني بعد ${ArabicDigits.of(seconds)} ثانية';
  static const String resetResent = 'بعتنالك كود جديد على نفس البريد.';
  static const String resetCodeLabel = 'كود التحقق';
  static const String resetCodeInvalid = 'الكود ٦ أرقام.';
  static const String resetPasswordLabel = 'كلمة المرور الجديدة';
  static const String resetConfirmLabel = 'تأكيد كلمة المرور';
  static const String resetPasswordShort = 'كلمة المرور ٨ حروف على الأقل.';
  static const String resetPasswordWeak =
      'كلمة المرور لازم تحتوي حروف إنجليزي وأرقام.';
  static const String resetPasswordMismatch = 'كلمتا المرور مش متطابقتين.';
  static const String resetAction = 'تعيين كلمة المرور';
  static const String resetDoneTitle = 'تم تعيين كلمة المرور';
  static const String resetDoneBody =
      'كل الجلسات القديمة اتقفلت. ادخل بكلمة المرور الجديدة.';
  static const String resetDoneAction = 'تمام';
  static const String registerCompany = 'سجّل شركتك';
  static const String demoNotice = 'نموذج تجريبي، ما تدخلش بيانات حقيقية.';

  // Navigation.
  static const String navHome = 'الرئيسية';
  static const String navLeads = 'العملاء';
  static const String navAgenda = 'الأجندة';
  static const String navReports = 'التقارير';
  static const String navProfile = 'حسابي';

  // Home.
  static const String agendaCta = 'شوف أجندة اليوم';
  static const String goalTitle = 'هدف الشهر';
  static const String goalSubtitle = 'معاينة نسبة الإنجاز';
  static const String lastActivityTitle = 'آخر نشاط';
  static const String notificationsLink = 'الإشعارات';

  // Leads list.
  static const String leadsTitle = 'مساحة المبيعات';
  static const String leadsEyebrow = 'إدارة المبيعات';
  static const String leadsHeadline = 'العملاء';
  static const String leadsSubtitle = 'تابع المرحلة والخطوة الجاية لكل عميل.';
  static const String leadsSearchHint = 'ابحث بالاسم أو المنطقة';
  static const String filterStage = 'المرحلة';
  static const String filterOwner = 'المسؤول';
  static const String filterSource = 'المصدر';
  static const String allLeads = 'كل العملاء';

  static String resultsCount(String count) => 'نتائج $count';

  // Lead stages.
  static const String stageContacted = 'تم التواصل';
  static const String stageNew = 'جديد';
  static const String stageViewing = 'معاينة';
  static const String stageNegotiating = 'تفاوض';

  // Lead profile.
  static const String leadProfileTitle = 'ملف العميل';
  static const String actionCall = 'سجل مكالمة';
  static const String actionWhatsapp = 'واتساب';
  static const String actionTask = 'مهمة';
  static const String interestTitle = 'العميلة بتدور على إيه؟';
  static const String matchingUnitsTitle = 'الوحدات المطابقة';
  static const String contactLogTitle = 'سجل التواصل';
  static const String factLocation = 'الموقع';
  static const String factBudget = 'الميزانية';
  static const String factArea = 'المساحة والنوع';
  static const String factHandover = 'الاستلام';
  static const String factPayment = 'طريقة السداد';
  static const String factInstallment = 'القسط الشهري';

  // Call result sheet.
  static const String callResultTitle = 'نتيجة المكالمة';
  static const String callResultHint =
      'سجل اللي حصل وحدد خطوة المتابعة أو ملاحظة';
  static const String callResultQuestion = '1. إيه نتيجة المكالمة؟';
  static const String callFollowUpQuestion = '2. حدد متابعة';
  static const String optionalLabel = 'اختياري';
  static const String outcomeAnswered = 'ردّت';
  static const String outcomeNoAnswer = 'ما ردّتش';
  static const String outcomeInvalidNumber = 'الرقم غير متاح';
  static const String followUpTomorrow = 'بكرة';
  static const String followUpWeek = 'بعد أسبوع';
  static const String followUpCustomDate = 'تاريخ آخر';
  static const String noteHint = 'ملاحظة قصيرة (اختياري)';
  static const String saveResult = 'حفظ النتيجة';

  // Agenda.
  static const String agendaTitle = 'الأجندة';
  static const String agendaWeek = '17 – 23 ديسمبر';
  static const String myAgenda = 'أجندتي';
  static const String teamAgenda = 'الفريق';
  static const String newAppointment = 'حدث جديد';
  static const String appointmentResultTitle = 'نتيجة المعاينة';
  static const String resultHappened = 'حصل';
  static const String resultNoShow = 'ما جاش';
  static const String resultPostponed = 'اتأجل';
  static const String interestQuestion = 'العميل مهتم؟';
  static const String interestYes = 'مهتم';
  static const String interestNo = 'مش مهتم';
  static const String saveResultShort = 'حفظ النتيجة';
  static const String confirmationSentLabel = 'تأكيد الواتساب اتبعت';
  static const String confirmationPendingLabel = 'التأكيد لسه ما اتبعتش';
  static const String addAppointmentTitle = 'ميعاد جديد';
  static const String appointmentTypeLabel = 'النوع';
  static const String appointmentTimeLabel = 'الميعاد';
  static const String appointmentDurationLabel = 'المدة';
  static const String appointmentPlaceLabel = 'المكان';
  static const String appointmentLeadLabel = 'العميل';
  static const String sendConfirmationLabel = 'ابعت تأكيد على الواتساب';
  static const String remindCustomerLabel = 'تذكير للعميل قبلها بيوم';
  static const String remindEmployeeLabel = 'تذكير للموظف قبلها بساعة';
  static const String saveAndConfirm = 'حفظ وإرسال تأكيد';
  static const String typeViewing = 'معاينة';
  static const String typeOnline = 'ميتينج أونلاين';
  static const String typeCall = 'مكالمة';
  static const String typeOffice = 'في المكتب';
  static const String recordResult = 'سجل النتيجة';

  // Pipeline.
  static const String pipelineTitle = 'المراحل';
  static const String daysInStagePrefix = 'يوم';
  static const String lostStage = 'خسرناهم';
  static const String markLost = 'تعليم خسارة';
  static const String nextStage = 'المرحلة اللي بعد';
  static const String previousStage = 'المرحلة اللي قبل';
  static const String openChat = 'فتح المحادثة';
  static const String lossReasonTitle = 'سبب الخسارة';
  static const String moveToStageTitle = 'نقل المرحلة';

  // Conversations.
  static const String conversationsTitle = 'المحادثات';
  static const String filterAll = 'الكل';
  static const String filterMine = 'بتوعي';
  static const String filterHelping = 'بساعد فيها';
  static const String filterUnassigned = 'مش متعينة';
  static const String filterSnoozed = 'متأجلة';
  static const String filterClosed = 'مقفولة';
  static const String channelWhatsapp = 'واتساب';
  static const String stageAction = 'المرحلة';
  static const String assignAction = 'تعيين';
  static const String assistantAction = 'مساعد';
  static const String snoozeAction = 'تأجيل';
  static const String closeAction = 'إقفال';
  static const String replyTab = 'رد';
  static const String internalNoteTab = 'ملاحظة داخلية';
  static const String replyHint = 'اكتب رد…';
  static const String internalNoteHint =
      'اكتب ملاحظة داخلية، الفريق بس اللي يشوفها';
  static const String suggestReply = 'اقترح رد';
  static const String summarizeThread = 'لخّص';
  static const String cannedReplies = 'ردود جاهزة';
  static const String changeStageTitle = 'تغيير المرحلة';
  static const String assignTitle = 'تعيين المحادثة';
  static const String assistantTitle = 'إضافة مساعد';
  static const String snoozeTitle = 'تأجيل المحادثة';
  static const String closeTitle = 'إقفال المحادثة';
  static const String closeSubtitle = 'السبب إجباري عشان تقرير أسباب الخسارة';
  static const String saveAction = 'حفظ';
  static const String selectEmployee = 'اختار الموظف اللي هياخد المحادثة';
  static const String selectAssistant =
      'اختار سيلز يساعد من غير ما ياخد المحادثة';
  static const String cancelAction = 'إلغاء';
  static const String messagesCountSuffix = 'محادثة';

  // Setup flow (onboarding).
  static const String setupPreviewNote = 'معاينة تصميم - البيانات ما بتتبعتش';
  static const String languagePill = 'English';
  static const String pickerChoose = 'اختّر';
  static const String notSet = 'غير محدد';
  static const String continueAction = 'متابعة';

  static String setupStepLabel(int step, int total) =>
      'الخطوة ${ArabicDigits.of(step)} من ${ArabicDigits.of(total)}';

  // Setup: register.
  static const String registerStepTitle = 'الحساب';
  static const String registerEyebrow = 'تجربة سكنا';
  static const String registerTitle = 'إنشاء حساب';
  static const String registerSubtitle =
      'تابع العملاء والمعاينات والأهداف من مكان واحد.';
  static const String registerNameLabel = 'اسمك';
  static const String registerNameHint = 'اكتب اسمك';
  static const String registerEmailLabel = 'بريد العمل';
  static const String registerEmailHint = 'اكتب البريد الإلكتروني';
  static const String registerPhoneLabel = 'رقم الموبايل';
  static const String registerPhoneHint = 'اكتب رقم الموبايل';
  static const String registerPasswordLabel = 'كلمة المرور';
  static const String registerPasswordHint = 'اكتب كلمة مرور';
  static const String registerTrialPanel = 'تجربة مجانية ٣٠ يوم من غير فيزا';
  static const String registerHaveAccount = 'عندك حساب؟ سجل دخول';
  static const String registerAction = 'ابدأ';

  // Setup: company.
  static const String companyStepTitle = 'بيانات الشركة';
  static const String companyEyebrow = 'إعداد مساحة العمل';
  static const String companyTitle = 'بيانات الشركة';
  static const String companySubtitle =
      'ضيف البيانات الأساسية ومواعيد شغل فريقك.';
  static const String companyLogoTitle = 'شعار الشركة';
  static const String companyLogoEmpty = 'لم يُضف شعار';
  static const String companyLogoAction = 'رفع شعار';
  static const String companyNameLabel = 'اسم الشركة';
  static const String companyNameHint = 'اكتب اسم الشركة';
  static const String companyCityLabel = 'المدينة';
  static const String companyCityHint = 'اكتب المدينة';
  static const String companyTimezoneLabel = 'المنطقة الزمنية';
  static const String companyTeamSizeLabel = 'عدد فريق المبيعات';
  static const String companyAddBranch = 'إضافة فرع';
  static const String companyScheduleTitle = 'مواعيد الشغل';
  static const String companyScheduleFrom = 'من';
  static const String companyScheduleTo = 'إل';
  static const String companyScheduleNote =
      'هيستخدم المواعيد في التوزيع والرد الالي بره وقت الشغل.';
  static const String companyTimezoneSheet = 'اختار المنطقة الزمنية';
  static const String companyTeamSizeSheet = 'اختار عدد فريق المبيعات';

  // Setup: industry.
  static const String industryStepTitle = 'اختيار المجال';
  static const String industryEyebrow = 'إعداد مساحة العمل';
  static const String industryTitle = 'اختيار المجال';
  static const String industrySubtitle =
      'المجال بيحدد المراحل اللي هن جهزها لفريقك.';
  static const String industryRealEstate = 'عقارات';
  static const String industryRealEstateSubtitle = 'بيع وإيجار ووحدات';
  static const String industryClinics = 'عيادات';
  static const String industryClinicsSubtitle = 'حجوزات ومواعيد';
  static const String industryEducation = 'تعليم';
  static const String industryEducationSubtitle = 'طلبات التسجيل';
  static const String industryOther = 'مجال تاني';
  static const String industryOtherSubtitle = 'حسب شغل فريقك';
  static const String stagesCardTitle = 'مراحل العملاء في العقارات';
  static const String stagesCardBadge = 'اقتراح';
  static const String stagesCardNote = 'تقدر تعدّل المراحل بعدين من الإعدادات.';

  // Setup: whatsapp.
  static const String whatsappStepTitle = 'ربط واتساب الشركة';
  static const String whatsappEyebrow = 'إعداد مساحة العمل';
  static const String whatsappTitle = 'ربط واتساب الشركة';
  static const String whatsappSubtitle =
      'جهّز رقم الشركة علشان الرسائل توصل لفريقك.';
  static const String whatsappCardTitle = 'ربط جهاز';
  static const String whatsappCardBadge = 'عرض تجريبي';
  static const String whatsappQrNote = 'رمز توضيحي، ما بتعملش له مسح';
  static const String whatsappStepOne = 'افتح واتساب على موبايل الشركة';
  static const String whatsappStepTwo = 'اختر الأجهزة المرتبطة ثم ربط جهاز';
  static const String whatsappStepThree =
      'وجّه الكاميرا للرمز عند الربط الحقيقي';
  static const String whatsappSimulate = 'محاكاة المسح';
  static const String whatsappLinked = 'اتربط بنجاح';
  static const String whatsappSafetyTitle = 'سلامة رقم الشركة';
  static const String whatsappSafetyBody =
      'اتبع سياسات واتساب والربط الرسمي. مفيش ضمان ضد الحظر، وتقدر تضيف الربط الرسمي بعدين.';

  // Setup: team.
  static const String teamStepTitle = 'إضافة الفريق';
  static const String teamEyebrow = 'إعداد مساحة العمل';
  static const String teamTitle = 'إضافة الفريق';
  static const String teamSubtitle =
      'ضيف الموظفين واختار دور كل واحد والفريق تبعه.';
  static const String teamSeatsTitle = 'مقاعد الفريق';
  static const String teamSeatsSubtitle = 'المستخدم من الإجمالي';
  static const String teamSeatsUsedSuffix = 'مستخدم';
  static const String teamSeatsTotal = 'الإجمالي: غير محدد';
  static const String teamNewMemberTitle = 'موظف جديد';
  static const String teamNewMemberBadge = 'من القائمة';
  static const String teamEmailLabel = 'بريد الموظف';
  static const String teamEmailHint = 'اكتب البريد الإلكتروني';
  static const String teamRoleLabel = 'الدور';
  static const String teamTeamLabel = 'الفريق';
  static const String teamTeamHint = 'اكتب اسم الفريق';
  static const String teamAddMember = 'ضيف موظف كمان';
  static const String teamEmptyMembers = 'لم تُضف أعضاء بعد.';
  static const String teamPrivacyTitle = 'خصوصية أرقام العملاء';
  static const String teamPrivacyBody =
      'المستشار بيتواصل من جوه النظام، من غير ما يظهر له رقم العميل.';
  static const String roleManager = 'مدير فريق';
  static const String roleAdvisor = 'سيلز';
  static const String roleAssistant = 'مساعد';
  static const String teamRoleSheet = 'اختار دور الموظف';

  // Setup: assignment.
  static const String assignmentStepTitle = 'توزيع العملاء';
  static const String assignmentEyebrow = 'إعداد مساحة العمل';
  static const String assignmentTitle = 'توزيع العملاء';
  static const String assignmentSubtitle =
      'حدد مين يستلم العميل الجديد، وإيه يحصل لو الرد اتأخر.';
  static const String assignmentInstant = 'توزيع فوري';
  static const String assignmentInstantSubtitle = 'أول مستشار متاح';
  static const String assignmentRoundRobin = 'بالدور';
  static const String assignmentRoundRobinSubtitle = 'كل مستشار حسب دوره';
  static const String assignmentManual = 'يدوي';
  static const String assignmentManualSubtitle = 'المدير يعيّن العميل';
  static const String assignmentLeastBusy = 'الأقل شغل';
  static const String assignmentLeastBusySubtitle = 'أقل محادثات مفتوحة';
  static const String assignmentLateTitle = 'لو الرد اتأخر';
  static const String assignmentLateMinutesLabel = 'المدة بالدقايق';
  static const String assignmentLateMinutesHint = 'اكتب المدة';
  static const String assignmentLateTargetLabel = 'حوّل العميل إلى';
  static const String assignmentChatsTitle = 'حد المحادثات';
  static const String assignmentChatsLabel = 'أقصى عدد مفتوح لكل مستشار';
  static const String assignmentChatsHint = 'اكتب العدد';
  static const String assignmentNote =
      'تقدر تغيّر قواعد التوزيع بعدين لو طريقة شغل الفريق اتغيرت.';
  static const String assignmentLateTargetSheet = 'حوّل العميل إلى';

  // Setup: ready.
  static const String readyStepTitle = 'الحساب جاهز';
  static const String readyEyebrow = 'ملخص الإعداد';
  static const String plansStepTitle = 'الباقات';
  static const String plansEyebrow = 'الخطوة قبل الأخيرة';
  static const String plansTitle = 'اختار باقتك';
  static const String plansSubtitle =
      'تبدأ بتجربة مجانية، وتقدر تختار باقة مدفوعة دلوقتي أو في أي وقت بعدين.';
  static const String plansAction = 'التالي';
  static const String plansMonthly = 'شهري';
  static const String plansYearly = 'سنوي';

  static const String readyTitle = 'الحساب جاهز';
  static const String readySubtitle = 'راجع اختياراتك قبل ما تفتح الرئيسية.';
  static const String readyCardTitle = 'اتظبط إيه؟';
  static const String readyPlan = 'الباقة';
  static const String readyCompany = 'الشركة';
  static const String readyStages = 'مراحل العملاء';
  static const String readyWhatsapp = 'واتساب الشركة';
  static const String readyTeam = 'الموظفين';
  static const String readyAssignment = 'طريقة التوزيع';
  static const String readyWhatsappNotLinked = 'غير مربوط في المعاينة';
  static const String readyWhatsappLinked = 'مربوط في المعاينة';
  static const String readyNoTeam = 'لم تُضف موظفين';
  static const String readyNote =
      'بعد الربط الحقيقي، الرسائل بتظهر في المحادثات وبتتوزع حسب القاعدة اللي اخترتها.';
  static const String readyAction = 'إنشاء الحساب';

  static String readyStagesCount(String count) => '$count مراحل';

  static String readyTeamCount(String count) => '$count موظف';

  static String callResultSubtitle(String name) =>
      '$name · تسجيل على سجل التواصل';

  // Account (guide: الإعدادات ← حسابي).
  static const String accountEyebrow = 'الإعدادات';
  static const String accountTitle = 'حسابي';
  static const String accountSubtitle = 'بياناتك وحالتك والدور اللي داخل بيه.';
  static const String accountRole = 'الدور';
  static const String accountCompany = 'الشركة';
  static const String accountPhone = 'الموبايل';
  static const String accountLastSeen = 'آخر ظهور';
  static const String accountAppearance = 'المظهر';
  static const String accountSignOut = 'تسجيل الخروج';
  static const String accountSections = 'الأقسام';
  static const String accountSectionsHint =
      'كل شاشة في مكانها، مقسّمة أربع مجموعات.';
  static const String accountBarTitle = 'حسابي';
  static const String comingSoonTitle = 'الشاشة دي لسه مش متوصّلة بالخادم';
  static const String comingSoonBody =
      'شكلها جاهز، لكن مفيش endpoint ليها في العقد لسه. مش هنعرض بيانات وهمية '
      'عشان تبان شغالة.';
  static const String accountRoleDemo = 'تجريبي: تغيير الدور';
  static const String accountRoleDemoBody =
      'الشاشات والصلاحيات بتتغير على حسب الدور. ده للعرض بس، من غير باك إند.';
  static const String accountRoleNow = 'الدور الحالي';
  static const String accountNoProfile = 'مفيش حساب مسجل على الجهاز.';

  // Route guard.
  static const String notAllowedEyebrow = 'صلاحيات';
  static const String notAllowedTitle = 'مش مسموح';
  static const String notAllowedSubtitle =
      'الدور الحالي مش من حقه يفتح الشاشة دي.';
  static const String notAllowedRole = 'الدور الحالي';
  static const String notAllowedNeeds = 'محتاج صلاحية';
  static const String notAllowedOpen = 'الشاشة دي مفتوحة للكل';
  static const String notAllowedBack = 'رجوع';
  static const String notAllowedGoToday = 'روح على شغل النهارده';
  static const String notAllowedAsk =
      'اطلب من مدير الفريق يفتحهالك من الإعدادات.';
  static const String loginRoleTitle = 'اختار الدور للتجربة، من غير باك إند';
  static const String loginRoleDemo = 'تجريبي';

  // Goals step (guide: تحديد الأهداف).
  static const String goalsStepTitle = 'تحديد الأهداف';
  static const String goalsEyebrow = 'خطة المبيعات';
  static const String goalsTitle = 'تحديد الأهداف';
  static const String goalsSubtitle = 'اضبط هدف الشهر وقسمه على الفريق.';
  static const String goalsCompanyTarget = 'هدف الشهر للشركة';
  static const String goalsCompanyTargetHint = 'قيمة المبيعات بالجنيه';
  static const String goalsAmountHint = 'اكتب القيمة';
  static const String goalsDeals = 'عدد الصفقات';
  static const String goalsViewings = 'عدد المعاينات';
  static const String goalsCountHint = 'اكتب العدد';
  static const String goalsAdvisorsTitle = 'أهداف المستشارين';
  static const String goalsPerAdvisor = 'هدف لكل مستشار';
  static const String goalsEqualSplit = 'توزيع متساوي';
  static const String goalsAdvisorsNote =
      'ضيف مستشارين في خطوة الفريق علشان توزّع هدف الصفقات.';
  static const String goalsSummaryTitle = 'ملخص الهدف';
  static const String goalsSummaryLive = 'بيتحدث مع إدخالك';
  static const String goalsSummarySales = 'مبيعات';
  static const String goalsSummaryCounts = 'صفقات · معاينات';
  static const String goalsCardTitle = 'كارت الهدف في الرئيسية';
  static const String goalsCardHint = 'نسبة إنجاز توضيحية';
  static const String goalsSave = 'حفظ الأهداف';
  static const String readyGoal = 'هدف الشهر';

  // Employee profile (guide: بروفايل الموظف).
  static const String staffProfileTitle = 'بروفايل الموظف';
  static const String staffEyebrow = 'فريق المبيعات';
  static const String staffSubtitle = 'أرقامه ووقت شغله وحضوره وآخر أعماله.';
  static const String staffLastLogin = 'آخر دخول';
  static const String staffCustomers = 'عدد عملائه';
  static const String staffReplySpeed = 'سرعة رده';
  static const String staffMonthViewings = 'معاينات الشهر';
  static const String staffDeals = 'تعاقداته';
  static const String staffWorkTime = 'وقت الشغل النهارده';
  static const String staffAvailable = 'متاح';
  static const String staffBusy = 'مشغول';
  static const String staffBreak = 'بريك';
  static const String staffOffline = 'غير متصل';
  static const String staffAttendance = 'سجل الحضور';
  static const String staffAttendanceSource = 'من الموبايل';
  static const String staffCheckIn = 'حضور';
  static const String staffCheckOut = 'انصراف';
  static const String staffStillIn = 'لسه في الشغل';
  static const String staffActivity = 'آخر حاجة عملها';

  // Today's work (guide: شغل النهارده).
  static const String todayTitle = 'شغل النهارده';
  static const String todayEyebrow = 'خطة اليوم';
  static const String todaySubtitle =
      'كل اللي المفروض تعمله النهارده في مكان واحد.';
  static const String todayTasks = 'المهام';
  static const String todayDone = 'خلص';
  static const String todayLate = 'المتأخر';
  static const String todayViewings = 'المعاينات';
  static const String todayFilterAll = 'الكل';
  static const String todayFilterLate = 'المتأخر';
  static const String todayFilterReplies = 'ردود';
  static const String todayFilterFollowUps = 'متابعات';
  static const String todayFilterViewings = 'معاينات';
  static const String todayEmpty = 'مفيش مهام في الفلتر ده.';
  static const String todayMonthNumbers = 'أرقامك الشهر ده';
  static const String todayMonthLeads = 'ليد جديد';
  static const String todayMonthDeals = 'تعاقد';
  static const String todayMonthReply = 'سرعة الرد';
  static const String todayRank = 'ترتيبك في الفريق';
  static const String todayManagerMessage = 'رسالة من المدير';
  static const String todayTaskReply = 'رد';
  static const String todayTaskFollowUp = 'متابعة';
  static const String todayTaskViewing = 'معاينة';
  static const String todayTaskSystem = 'النظام';

  /// "2 س 15 د" style duration used by the work-time card.
  static String duration(int minutes) {
    final int hours = minutes ~/ 60;
    final int rest = minutes % 60;
    if (hours == 0) {
      return '${ArabicDigits.of(rest)} د';
    }
    if (rest == 0) {
      return '${ArabicDigits.of(hours)} س';
    }
    return '${ArabicDigits.of(hours)} س ${ArabicDigits.of(rest)} د';
  }

  /// "2:15 د" style reply speed, kept short so cards never clip it.
  static String replySpeed(int seconds) {
    final String rest = (seconds % 60).toString().padLeft(2, '0');
    return '${ArabicDigits.of(seconds ~/ 60)}:${ArabicDigits.of(int.parse(rest))} د';
  }

  static String teamRank(int rank, int size) =>
      '${ArabicDigits.of(rank)} من ${ArabicDigits.of(size)}';

  // ---------------------------------------------------------------------------
  // الأجندة
  // ---------------------------------------------------------------------------
  static const String agendaEyebrow = 'خطة اليوم';
  static const String agendaHeroTitle = 'مهام اليوم';
  static const String agendaSubtitle = 'معاينات ومكالمات ومهام في مكان واحد.';
  static const String agendaTabAgenda = 'أجندة اليوم';
  static const String agendaTabTasks = 'مهامي';
  static const String agendaWeekRange = '13 إلى 19 ديسمبر';
  static const String agendaAddAppointment = 'إضافة موعد';
  static const String agendaDetailsTitle = 'تفاصيل الميعاد';
  static const String agendaConfirmationSent = 'التأكيد اتبعت للعميل';
  static const String agendaConfirmationPending = 'التأكيد لسه ما اتبعتش';
  static const String agendaResultTitle = 'حصل؟ النتيجة إيه؟';
  static const String agendaOutcomeAttended = 'حضر';
  static const String agendaOutcomeNoShow = 'ما جاش';
  static const String agendaOutcomePostponed = 'اتأجل';
  static const String agendaInterestTitle = 'العميل مهتم؟';
  static const String agendaInterestYes = 'مهتم';
  static const String agendaInterestNo = 'مش مهتم';
  static const String agendaRecordResult = 'سجل النتيجة';
  static const String agendaResultSaved = 'النتيجة اتسجلت والمتابعة اتظبطت';

  static const String appointmentNew = 'إضافة ميعاد جديد';
  static const String appointmentCustomer = 'العميل';
  static const String appointmentTitle = 'العنوان';
  static const String appointmentTime = 'الميعاد';
  static const String appointmentDuration = 'المدة';
  static const String appointmentType = 'النوع';
  static const String appointmentPlace = 'المكان';
  static const String appointmentEmployee = 'الموظف';
  static const String appointmentSave = 'حفظ وإرسال تأكيد';
  static const String appointmentEmployeeBusy = 'الموظف مشغول في الميعاد ده';
  static const String appointmentEmployeeFree = 'الموظف فاضي في الميعاد ده';
  static const String appointmentConfirmWhatsapp =
      'هيتبعت للعميل تأكيد على واتساب';
  static const String appointmentSaved = 'الميعاد اتضاف والتأكيد اتبعت';
  static const String appointmentHintTime = 'اختار الميعاد';
  static const String appointmentHintDuration = 'اختار المدة';
  static const String appointmentHintType = 'اختار النوع';
  static const String appointmentHintEmployee = 'اختار الموظف';
  static const String appointmentHintCustomer = 'اختار العميل';

  static const String typeViewingAgenda = 'معاينة';
  static const String typeOnlineMeeting = 'ميتينج أونلاين';
  static const String typeCallAgenda = 'مكالمة';
  static const String typeOfficeAgenda = 'زيارة مكتب';

  /// "3 مواعيد" / "موعد واحد" header count.
  static String appointmentCount(int count) {
    if (count == 0) {
      return 'مفيش مواعيد';
    }
    if (count == 1) {
      return 'موعد واحد';
    }
    if (count == 2) {
      return 'موعدين';
    }
    return '${ArabicDigits.of(count)} مواعيد';
  }

  // ---------------------------------------------------------------------------
  // المشاريع والوحدات
  // ---------------------------------------------------------------------------
  static const String projectsTitle = 'المخزون المتاح';
  static const String projectsSubtitle =
      'كل المشاريع اللي الشركة بتبيعها في مكان واحد.';
  static const String projectsEyebrow = 'العقارات';
  static const String projectsImportExcel = 'استيراد وحدات';
  static const String projectsNew = 'مشروع جديد';
  static const String projectsMinPrice = 'أقل سعر';
  static const String projectsAvailable = 'متاح';
  static const String projectsReserved = 'محجوز';
  static const String projectsSold = 'مباع';
  static const String projectsSoldShare = 'اتباع من المشروع';
  static const String unitsTitle = 'الوحدات';
  static const String unitsFilterAll = 'الكل';
  static const String unitsFilterAvailable = 'متاحة';
  static const String unitsFilterReserved = 'محجوزة';
  static const String unitsFilterSold = 'مباعة';
  static const String unitsEmpty = 'مفيش وحدات بالحالة دي';
  static const String unitFloor = 'الدور';
  static const String unitArea = 'المساحة';
  static const String unitPrice = 'السعر';
  static const String unitDownPayment = 'المقدم';
  static const String unitInstallment = 'التقسيط';
  static const String unitMeter = 'م';
  static const String unitYear = 'سنة';
  static const String unitReservedBy = 'محجوزة لـ';
  static String unitReservedFor(String name) => 'محجوزة ل$name';
  static String unitSoldTo(String name) => 'مباعة ل$name';
  static const String matchTitle = 'مطابقة الوحدات مع عميل';
  static const String matchEyebrow = 'مطابقة';
  static const String matchSubtitle =
      'اختار عميل والسيستم يرتب الوحدات اللي تناسبه.';
  static const String matchCustomer = 'العميل';
  static const String matchCustomerHint = 'اختار العميل';
  static const String matchPercent = 'نسبة التطابق';
  static const String matchSend = 'ابعتها للعميل';
  static const String matchSent = 'اتبعتت';
  static const String matchCompare = 'قارن الوحدات اللي اتبعتت';
  static const String matchSentToast = 'الوحدة اتبعتت للعميل على واتساب';
  static const String matchEmptyTitle = 'اختار عميل نطابق له الوحدات';
  static const String matchEmptyBody =
      'هنرتب الوحدات المتاحة على حسب ميزانيته والمنطقة ونوع الوحدة.';
  static const String matchRecent = 'أحدث العملاء';
  static const String matchLoading = 'بندوّر على وحدات مناسبة...';
  static const String matchNoResultTitle = 'مفيش وحدة مناسبة';
  static const String matchNoResultBody =
      'مفيش وحدة متاحة جوه ميزانية العميل في المشاريع الحالية.';
  static const String matchAddCustomer = 'أضف عميل';
  static const String matchNoCustomersTitle = 'مفيش عملاء لسه';
  static const String matchNoCustomersBody =
      'ضيف عميل الأول وبعدها نقدر نطابق له الوحدات.';

  // ---------------------------------------------------------------------------
  // استيراد عملاء من Excel
  // ---------------------------------------------------------------------------
  static const String excelTitle = 'استيراد عملاء';
  static const String excelBody =
      'لو عندك عملاء في ملف، دخلهم مرة واحدة والسيستم يظبطهم.';
  static const String excelPickFile = 'اختار ملف العملاء';
  static const String excelPickFileBody =
      'الملف يكون بصيغة جدول، وأول صف فيه أسماء الأعمدة.';
  static const String excelChooseFile = 'اختار الملف';
  static const String excelFileName = 'عملاء-الشركة.xlsx';
  static const String excelFileRows = '245 صف · اتقرا بالكامل';
  static const String excelReady = 'جاهز';
  static const String excelMappingTitle = 'مطابقة الأعمدة';
  static const String excelDuplicatesNote =
      '12 رقم موجود قبل كده هيتحدث بدل ما يتكرر.';
  static const String excelDistribution = 'توزيع على الفريق';
  static const String excelDistributionHint = 'اختار طريقة التوزيع';
  static const String excelDistributionNone = 'من غير توزيع';
  static const String excelDistributionAuto = 'توزيع أوتوماتيك على الفريق';
  static const String excelStart = 'ابدأ الاستيراد';
  static const String excelStarted = 'الاستيراد بدأ، هنبلغك لما يخلص';

  // ---------------------------------------------------------------------------
  // الإشعارات
  // ---------------------------------------------------------------------------
  static const String notificationsCenter = 'مركز الإشعارات';
  static const String notificationsEyebrow = 'تحديثات الشغل';
  static const String notificationsTitle = 'الإشعارات';
  static const String notificationsToday = 'النهارده';
  static const String notificationsYesterday = 'أمس';
  static const String notificationsMarkAll = 'علّم الكل كمقروء';
  static const String notificationsAllRead = 'كل الإشعارات اتقرت.';

  // ---------------------------------------------------------------------------
  // ملاحظات العميل وحجز معاينة
  // ---------------------------------------------------------------------------
  static const String notesTitle = 'ملاحظات العميل';
  static const String notesBody =
      'كل الملاحظات اللي اتكتبت على العميل، ومين كتبها وامتى.';
  static const String notesAdd = 'ملاحظة جديدة';
  static const String notesHint = 'اكتب ملاحظة للفريق، العميل مش هيشوفها';
  static const String notesSave = 'احفظ الملاحظة';
  static const String notesEmptyTitle = 'مفيش ملاحظات لسه';
  static const String notesEmptyBody =
      'أول ملاحظة تكتبها هتظهر هنا لكل الفريق.';
  static const String bookingTitle = 'حجز معاينة';
  static const String bookingAttendees = 'اللي هيحضروا';
  static const String bookingAttendeesHint = 'اختار اللي هيحضروا';
  static const String bookingSendConfirmation = 'ابعت للعميل تأكيد على واتساب';
  static const String bookingRemindDay = 'فكّر العميل قبلها بيوم';
  static const String bookingRemindEmployee = 'فكّر الموظف قبلها بساعة';
  static const String bookingSave = 'احجز المعاينة';
  static const String bookingSaved = 'المعاينة اتحجزت واتسجلت في المحادثة';

  // ---------------------------------------------------------------------------
  // الرسائل الجماعية
  // ---------------------------------------------------------------------------
  static const String broadcastTitle = 'الرسائل الجماعية';
  static const String broadcastBody =
      'رسايل بتتبعت لمجموعة عملاء مرة واحدة، زي عرض جديد أو دعوة.';
  static const String broadcastNew = 'رسالة جديدة';
  static const String broadcastScheduled = 'مجدولة';
  static const String broadcastSending = 'بتتبعت';
  static const String broadcastDone = 'خلصت';
  static const String broadcastAudience = 'الجمهور';
  static const String broadcastSent = 'اتبعتت';
  static const String broadcastDelivered = 'وصلت';
  static const String broadcastRead = 'اتقرت';
  static const String broadcastReplies = 'ردود';
  static const String broadcastComposeTitle = 'رسالة جديدة';
  static const String broadcastStepAudience = 'الجمهور';
  static const String broadcastStepMessage = 'الرسالة';
  static const String broadcastStepSchedule = 'الميعاد';
  static const String broadcastStepReview = 'المراجعة';
  static const String broadcastStage = 'المرحلة';
  static const String broadcastArea = 'المنطقة';
  static const String broadcastLastContact = 'آخر تواصل';
  static const String broadcastAny = 'أي حاجة';
  static const String broadcastExcludeOptOut = 'استبعد اللي طلبوا إيقاف';
  static const String broadcastExcludeNotInterested =
      'استبعد اللي اتقفل معاهم مش مهتم';
  static const String broadcastNext = 'الخطوة اللي بعدها';
  static const String broadcastMessage = 'نص الرسالة';
  static const String broadcastMessageHint = 'اكتب الرسالة اللي هتوصل للعميل';
  static const String broadcastMessageEmpty = 'لسه مفيش رسالة';
  static const String broadcastVarName = r'$الاسم';
  static const String broadcastVarProject = r'$المشروع';
  static const String broadcastAttach = 'ارفق صورة أو ملف';
  static const String broadcastAttachmentDone = 'ملف مرفق';
  static const String broadcastPreview = 'شكلها على واتساب';
  static const String broadcastPreviewEmpty =
      'الرسالة هتظهر هنا زي ما العميل هيشوفها.';
  static const String broadcastWhen = 'تبعت إمتى';
  static const String broadcastNow = 'دلوقتي';
  static const String broadcastSender = 'من رقم';
  static const String broadcastSenderHint = 'اختار الرقم';
  static const String broadcastProtection = 'حماية الرقم من الحظر';
  static const String broadcastProtectionBody =
      'حد أقصى 60 رسالة في الساعة، وفواصل بين الرسايل.';
  static const String broadcastFinishIn = 'هتخلص بعد';
  static const String broadcastReviewAudience = 'الجمهور';
  static const String broadcastReviewMessage = 'الرسالة';
  static const String broadcastReviewSender = 'الرقم';
  static const String broadcastReviewWhen = 'الميعاد';
  static const String broadcastReviewProtection = 'الحماية';
  static const String broadcastScheduleSend = 'جدولة الإرسال';
  static const String broadcastScheduledToast =
      'الحملة اتجدولت وهتظهر في القائمة';

  static String broadcastAudienceCount(int count) => '$count عميل مطابق للشروط';

  static const String drawerSearch = 'ابحث عن عميل أو وحدة أو رسالة';
  static const String drawerLanguage = 'اللغة: العربية';
  static const String drawerRestart = 'ابدأ العرض من الأول';
  static const String drawerGroupDaily = 'الشغل اليومي';
  static const String drawerGroupProperty = 'العقارات';
  static const String drawerGroupGrowth = 'النمو والذكاء';
  static const String drawerGroupSystem = 'النظام';

  static String notificationsUnread(int count) => count == 1
      ? 'عندك إشعار واحد مش مقروء.'
      : 'عندك ${ArabicDigits.of(count)} إشعارات مش مقروءة.';

  /// "2,450,000 ج" — prices stay Western digits and grouped.
  static String money(int value) {
    final String digits = value.toString();
    final StringBuffer out = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) {
        out.write(',');
      }
      out.write(digits[i]);
    }
    return '$out ج';
  }

  // AI screens.
  static const String aiAgentTitle = 'الرد الآلي';
  static const String aiAgentBody =
      'بيرد على العملاء بالمراسلة لما مفيش سيلز متاح، بيسألهم أسئلة التأهيل، وبعدين بيسلّم العميل لسيلز مع ملخص.';
  static const String aiAgentSwitch = 'الرد الآلي شغال';
  static const String aiAgentSwitchHint = 'تقدر توقفه في أي وقت وترجع تشغله.';
  static const String aiAgentOn = 'شغال';
  static const String aiAgentOff = 'متوقف';
  static const String aiAgentWhen = 'بيشتغل إمتى';
  static const String aiAgentWhenHint = 'اختار الحالات اللي يرد فيها لوحده.';
  static const String aiAgentQuestions = 'أسئلة التأهيل';
  static const String aiAgentQuestionsHint =
      'من الإجابات بيملا بيانات العميل لوحده: النوع والمنطقة والميزانية والدفع.';
  static const String aiAgentHandoff = 'التسليم لسيلز';
  static const String aiAgentHandoffHint =
      'بيسلّم العميل لسيلز مع ملخص المحادثة أول ما يخلص الأسئلة أو لو العميل طلب حد من الفريق.';
  static const String aiAgentTrial = 'تجربة محادثة';
  static String aiAgentTrialStep(int step) => 'الخطوة $step';
  static const String aiAgentNext = 'الرسالة اللي بعدها';
  static const String aiAgentLogged =
      'كل رد من الرد الآلي بيتسجل عند العميل، والسيلز يقدر يعدّل أي رد قبل ما يتبعت.';

  static const String aiKnowledgeTitle = 'قاعدة المعرفة';
  static const String aiKnowledgeBody = 'الملفات اللي الرد الآلي بيرد منها.';
  static const String aiKnowledgeUpload = 'ارفع ملف';
  static const String aiKnowledgeFiles = 'الملفات';
  static const String aiKnowledgeQuestions = 'أسئلة شائعة';
  static const String aiKnowledgeFallback =
      'لو الرد الآلي ملقاش إجابة في الملفات دي، بيحوّل لسيلز بدل ما يخمّن.';

  static const String aiAssistantTitle = 'مساعد السيلز';
  static const String aiAssistantBody =
      'مميزات بتساعد السيلز وهو شغال، وكل واحدة ليها تشغيل وإيقاف.';

  static const String aiUsageTitle = 'استخدام الذكاء الاصطناعي';
  static const String aiUsageBody = 'أرقام الشهر ده.';
  static const String aiUsageFunnel = 'من أول رد لحد التسليم';
  static const String aiUsageStarted = 'محادثات رد عليها';
  static const String aiUsageQualified = 'عملاء اتأهلوا';
  static const String aiUsageHanded = 'اتسلّموا لسيلز';
  static const String aiUsageLogged =
      'كل رد بيتسجل عند العميل، والسيلز يقدر يعدّل أي رد قبل ما يتبعت.';

  static const String automationTitle = 'الأوتوميشن';
  static const String automationBody =
      'هنا بتعمل قواعد النظام ينفذها لوحده من غير ما حد يتدخل. كل قاعدة شكلها: لما يحصل كذا ← لو كذا ← اعمل كذا.';
  static const String automationRules = 'القواعد';
  static String automationRuns(int count) => 'اشتغلت $count مرة';
  static String automationSelectedRule(String name) => 'خطوات القاعدة: $name';
  static const String automationAddStep = 'إضافة خطوة';
  static const String automationTemplates = 'قوالب جاهزة';
  static const String automationStarts = 'الحاجات اللي ممكن تبدأ قاعدة';
  static const String automationConditions = 'الشروط';
  static const String automationActions = 'الأفعال';

  static const String consoleTitle = 'الشركات المشتركة';
  static const String consoleBody =
      'لوحة أصحاب السيستم. الشركات المشتركة نفسها مش بتشوفها.';
  static const String consoleCompaniesCount = 'شركة مشتركة';
  static const String consoleTrialCount = 'في فترة التجربة';
  static const String consoleUsersCount = 'مستخدم';
  static const String consoleNumbersCount = 'رقم واتساب';
  static const String consoleTable = 'الشركات';
  static const String consolePlan = 'الباقة';
  static const String consoleField = 'المجال';
  static const String consoleUsersNumbers = 'المستخدمين والأرقام';
  static const String consoleState = 'الحالة';
  static const String consoleTrial = 'تجربة';
  static const String consoleActive = 'نشطة';
  static String consoleUsersNumbersValue(int users, int numbers) =>
      '$users مستخدم · $numbers رقم';
  static String consoleDetails(String name) => 'تفاصيل $name';
  static const String consoleChangePlan = 'تغيير الباقة';
  static const String consoleExtendTrial = 'مد فترة التجربة';
  static const String consoleSupportLogin = 'دخول كدعم';
  static const String consoleSupportHint =
      'الدخول كدعم بيحصل بموافقة الشركة وبيتسجل في سجل النشاط.';
  static const String consoleActivate = 'تفعيل الحساب';
  static const String consoleSuspend = 'إيقاف الحساب';

  static const String consolePlansTitle = 'الباقات';
  static const String consolePlansBody =
      'الباقات اللي بنبيع بيها، وكل باقة فيها إيه، وكام شركة مشتركة فيها.';

  /// 3 to 10 take the plural, everything else the singular.
  static String consolePlanCompanies(int count) =>
      count >= 3 && count <= 10 ? '$count شركات' : '$count شركة';
  static const String consolePlanPrice = 'السعر لسه بيتحدد';

  static const String consoleSignupsTitle = 'التسجيلات';
  static const String consoleSignupsBody =
      'رحلة الشركات الجديدة من أول ما بتزور صفحة التسجيل لحد ما بتدفع، وفي أنهي خطوة بيقفوا.';
  static String consoleDropOff(String percent) => 'بيكمّل $percent لحد اللي بعده';
  static const String consoleSignupsHint =
      'أكبر وقفة عند ربط واتساب: 45% بيسيبوا عندها. تحسين الخطوة دي بيرفع عدد اللي بيدفعوا.';

  static const String settingsTitle = 'الإعدادات';
  static const String settingsBody = 'بيانات الشركة الأساسية وأقسام الإعدادات.';
  static const String settingsName = 'اسم الشركة';
  static const String settingsFieldLabel = 'المجال';
  static const String settingsTimezone = 'المنطقة الزمنية';
  static const String settingsLanguage = 'اللغة';
  static const String settingsWorkHours = 'مواعيد الشغل';
  static const String settingsHolidays = 'الإجازات';
  static const String settingsSections = 'الأقسام';
  static const String settingsCompany = 'الشركة';
  static const String settingsStaff = 'الموظفين';
  static const String settingsRoles = 'الأدوار والصلاحيات';
  static const String settingsChannels = 'القنوات';
  static const String settingsRouting = 'قواعد التوزيع';
  static const String settingsStages = 'المراحل';
  static const String settingsFields = 'الحقول المخصصة';
  static const String settingsReplies = 'الردود الجاهزة والمهام';
  static const String settingsNotifications = 'الإشعارات';
  static const String settingsAudit = 'سجل المراجعة';
  static const String settingsBilling = 'الاشتراك';

  static const String settingsStaffBody =
      'كل المستخدمين: الدور، والفريق، والحالة، وآخر ظهور.';
  static const String settingsInviteStaff = 'دعوة موظف';
  static const String settingsTeams = 'الفرق';
  static const String settingsRolesBody =
      'كل دور يقدر يعمل إيه. اضغط على أي مربع عشان تدّي الصلاحية أو تشيلها.';
  static const String settingsNewRole = 'دور جديد';

  static const String settingsChannelsBody =
      'كل أرقام الواتساب المربوطة وحالة كل رقم.';
  static const String settingsChannelConnected = 'متصل';
  static const String settingsChannelBroken = 'فاصل';
  static const String settingsChannelRescan = 'اعمل مسح الكود تاني';
  static const String settingsChannelMore = 'قنوات تانية';
  static const String settingsChannelFacebook = 'فيسبوك';
  static const String settingsChannelInstagram = 'إنستجرام';
  static const String settingsChannelWebForm = 'فورم الموقع';
  static const String settingsChannelOfficial = 'الواتساب الرسمي';
  static const String settingsChannelSoon = 'قريبًا';

  static const String settingsRoutingBody =
      'لكل مصدر: الليدز بتتوزع بأنهي طريقة، وعلى مين، وتتسحب بعد قد إيه، وتروح لمين.';
  static const String settingsRoutingHow = 'طريقة التوزيع';
  static const String settingsRoutingTo = 'على مين';
  static const String settingsRoutingPull = 'تتسحب بعد';
  static const String settingsRoutingThen = 'تروح لمين بعد كده';
  static const String settingsRoutingExtra = 'قواعد إضافية';

  static const String settingsStagesBody =
      'مراحل البيع بالترتيب وألوانها، وأسباب الخسارة. اسحب المرحلة عشان تغيّر ترتيبها.';
  static const String settingsNewStage = 'مرحلة جديدة';
  static const String settingsLossReasons = 'أسباب الخسارة';

  static const String settingsFieldsBody =
      'البيانات الإضافية اللي بتتسجل عن كل عميل، زي الميزانية والمنطقة ونوع الوحدة والدفع والغرض.';
  static const String settingsNewField = 'حقل جديد';
  static const String settingsFieldType = 'النوع';
  static const String settingsFieldRequired = 'إجباري';

  static const String settingsRepliesBody =
      'الردود اللي السيلز بيستخدمها بـ / في المحادثة، وجنب كل رد اتستخدم كام مرة.';
  static String settingsReplyUsed(int count) => 'اتستخدم $count مرة';
  static const String settingsNewReply = 'رد جديد';
  static const String settingsTags = 'التاجز';

  static const String settingsNotificationsBody =
      'كل موظف يختار الإشعارات اللي توصله، وتوصله فين: في السيستم، أو على الموبايل، أو على الإيميل.';
  static const List<String> settingsNotificationChannels = <String>[
    'في السيستم',
    'الموبايل',
    'الإيميل',
  ];

  static const String settingsAuditBody =
      'مين غيّر إيه في الإعدادات وإمتى: تغيير قاعدة توزيع، أو دعوة موظف، أو تصدير، أو تغيير صلاحية.';
  static const String settingsBillingPlan = 'الباقة الحالية';
  static const String settingsBillingRenewal = 'بتتجدد في 1 يناير';
  static const String settingsBillingUsage = 'استهلاك الحساب الشهر ده';
  static const String settingsBillingUpgrade = 'ترقية الباقة';
  static const String billingUnavailable = 'الاشتراك مش متاح في النسخة دي.';
  static const String billingRetry = 'حاول تاني';
  static const String billingNoPlans = 'مفيش باقات متاحة دلوقتي.';
  static const String billingActive = 'الاشتراك شغال.';
  static const String billingChoosePlan = 'اختار الباقة';
  static const String billingCurrentPlan = 'الباقة الحالية';
  static const String billingRequestMonthly = 'اطلب شهري';
  static const String billingRequestYearly = 'اطلب سنوي';
  static String billingTrialNote(int days) =>
      'باقي ${ArabicDigits.of(days)} يوم في التجربة';
  static String billingTrialDays(int days) =>
      'تجربة — باقي ${ArabicDigits.of(days)} يوم';
  static String billingRequestSent(String plan) =>
      'طلبك على باقة $plan وصل لصاحب المنصة، وهيتفعّل بعد الموافقة.';

  // Reports.
  static const List<String> reportFilters = <String>[
    'الشهر',
    'الفريق',
    'القناة',
  ];
  static const String reportExport = 'تصدير';
  static const String reportsEyebrow = 'تحليل الأداء';
  static const String reportsBarTitle = 'التقارير';
  static const String reportMonth = 'نوفمبر';
  static const String reportFunnel = 'تقرير المراحل';
  static const String reportFunnelBody =
      'كام عميل وصل لكل مرحلة، ونسبة اللي بيعدّوا من مرحلة للي بعدها، ومتوسط الأيام اللي العميل بيقعدها في كل مرحلة.';
  static const String reportStages = 'المراحل';
  static const String reportFirstStage = 'أول مرحلة';
  static String reportPassRate(String percent) => 'بيكمّل $percent';
  static String reportAvgDays(String days) => 'متوسط $days';

  static const String reportSources = 'تقرير الإعلانات والمصادر';
  static const String reportSourcesBody =
      'كل مصدر جاب كام ليد، وكام منهم اتأهل وعمل معاينة واتعاقد.';
  static const String reportBySource = 'بالمصدر';
  static const List<String> reportSourceHeads = <String>[
    'ليدز',
    'اتأهل',
    'معاينة',
    'تعاقد',
  ];
  static const String reportByCampaign = 'بالحملة';
  static String reportCampaignLeads(int count) => '$count ليد';
  static String reportCampaignDeals(int count) => '$count تعاقد';

  static const String reportConversations = 'تقرير المحادثات';
  static const String reportConversationsBody =
      'اتفتح كام محادثة واتقفل كام، وأكتر أيام وساعات بتيجي فيها رسايل.';
  static const String reportOpenedClosed = 'المحادثات';
  static const String reportOpened = 'محادثات اتفتحت';
  static const String reportClosed = 'محادثات اتقفلت';
  static const String reportOpenNow = 'مفتوح دلوقتي';
  static const String reportBusiestHours = 'أكتر الساعات';
  static const String reportPeak = 'الذروة 3 م';
  static const String reportBusiestDays = 'أكتر الأيام: التلات والأربع.';

  static const String reportResponse = 'تقرير سرعة الرد';
  static const String reportResponseBody =
      'متوسط أول رد للفريق 8 دقايق، ووقت الإغلاق لكل موظف، وكام عميل اترد عليه في أول 5 دقايق، وكام عميل استنى أكتر من ساعة.';
  static const String reportPerEmployee = 'لكل موظف';
  static const String reportFirstReply = 'أول رد';
  static const String reportTeamAvg = 'متوسط الفريق: 8 دقايق';
  static const String reportCloseTime = 'وقت الإغلاق';
  static const String reportWithin5 = 'اترد في 5 دقايق';
  static const String reportOverHour = 'استنى أكتر من ساعة';

  static const String reportTeam = 'تقرير الفريق';
  static const String reportTeamBody =
      'أداء كل موظف: عدد عملائه ومحادثاته وسرعة رده ومعايناته وتعاقداته.';
  static const String reportTeamTable = 'أداء الفريق';
  static const String reportEmployee = 'الموظف';
  static const List<String> reportTeamHeads = <String>[
    'عملاء',
    'محادثات',
    'سرعة الرد',
    'معاينات',
    'تعاقدات',
  ];

  static const String reportLeaderboard = 'تقرير الترتيب';
  static const String reportLeaderboardBody =
      'ترتيب فريق السيلز الشهر ده بنقاط محسوبة من التعاقدات والمعاينات وسرعة الرد.';
  static const String reportLeaderboardList = 'الترتيب';
  static String reportPoints(int points) => '$points نقطة';
  static String reportLeaderboardDetail(int deals, int viewings) =>
      '$deals تعاقد · $viewings معاينة';

  static const String reportDistribution = 'تقرير التوزيع';
  static const String reportDistributionBody =
      'كام ليد اتوزع أوتوماتيك، وكام اتسحب، وكام راح للذكاء الاصطناعي.';
  static const String reportDistributionTotals = 'التوزيع';
  static const String reportAutoAssigned = 'اتوزع أوتوماتيك';
  static const String reportWithdrawn = 'اتسحب من الموظفين';
  static const String reportWentToAi = 'راح للذكاء الاصطناعي';
  static const String reportDistributionPerEmployee = 'لكل موظف';
  static const List<String> reportDistributionHeads = <String>[
    'استلم',
    'اتسحب منه',
    'من البنك',
  ];

  static const String reportLoss = 'تقرير أسباب الخسارة';
  static const String reportLossBody =
      'ليه بنخسر العملاء. الأرقام جاية من السبب اللي بيتكتب لما العميل يتعلّم خسارة.';
  static const String reportLossReasons = 'الأسباب';
  static const String reportLossTotal = '200 عميل خسرناه';
  static String reportLossCount(int count) => '$count عميل';

  static const String reportViewings = 'تقرير المعاينات';
  static const String reportViewingsHeadline = 'المعاينات';
  static const String reportViewingsBody =
      'اتحجز كام معاينة، وحصل منهم كام، وكام عميل ما جاش، ونسبة اللي دخلوا تفاوض بعد المعاينة.';
  static const String reportViewingsTotals = 'المعاينات';
  static const String reportViewingBooked = 'اتحجز';
  static const String reportViewingHappened = 'حصل';
  static const String reportViewingNoShow = 'ما جاش';
  static const String reportViewingToNegotiation = 'دخل تفاوض بعد المعاينة';
  static String reportViewingPercent(String percent) => '$percent من اللي حضروا';
  static String reportViewingCount(int count) => '$count عميل';
  static const String reportByProject = 'بالمشروع';
  static const String reportProject = 'المشروع';
  static const List<String> reportViewingHeads = <String>[
    'اتحجز',
    'حصل',
    'ما جاش',
  ];

  static const String reportFollowUps = 'تقرير المتابعات المتأخرة';
  static const String reportFollowUpsBody =
      'مين عنده متابعات فاتت ميعادها، وعنده كام، وأقدم واحدة بقالها قد إيه، ومع أنهي عملاء.';
  static const String reportOverdue = 'المتابعات المتأخرة';
  static const String reportOverdueTotal = '18 متابعة متأخرة';
  static String reportOverdueOldest(String days) => 'أقدم واحدة بقالها $days';
  static String reportOverdueCustomers(String names) => 'عملاء: $names';

  static const String reportBroadcast = 'تقرير الرسائل الجماعية';
  static const String reportBroadcastBody =
      'أداء كل رسالة جماعية: اتبعتت لكام، والنسبة اللي قريت والنسبة اللي ردّت، وكام واحد طلب إيقاف.';
  static const String reportBroadcastList = 'الرسائل';
  static String reportBroadcastSent(int count) => 'اتبعتت لـ $count';
  static const String reportBroadcastRead = 'قريت';
  static const String reportBroadcastReplied = 'ردّوا';
  static const String reportBroadcastStopped = 'طلبوا إيقاف';

  static const String reportCsat = 'تقرير تقييم العملاء';
  static const String reportCsatBody =
      'متوسط تقييم العملاء بعد التعاقد، وكام تقييم أقل من 3، والتقييم مقسم على الموظفين.';
  static const String reportCsatAverage = 'متوسط التقييم';
  static const String reportCsatOutOf5 = 'من 5';
  static const String reportCsatLow = 'تقييم أقل من 3';
  static String reportCsatCount(int count) => '$count تقييم';
  static const String reportCsatPerEmployee = 'لكل موظف';
  static const List<String> reportCsatHeads = <String>[
    'التقييم',
    'التقييمات',
    'أقل من 3',
  ];

  static const String reportSla = 'تقرير سرعة الاستجابة';
  static const String reportSlaBody =
      'نسبة المحادثات اللي اترد عليها في أول 10 دقايق لكل موظف، وكام محادثة اتأخرت.';
  static const String reportSlaOverall = 'الالتزام بالوقت';
  static const String reportSlaHeadline = 'من المحادثات اترد عليها في 10 دقايق';
  static const String reportSlaLate = 'محادثة اتأخرت';
  static const List<String> reportSlaHeads = <String>[
    'في الوقت',
    'اتأخرت',
    'النسبة',
  ];

  static const String reportAttendance = 'تقرير الحضور';
  static const String reportAttendanceBody =
      'حضور وانصراف كل موظف من الموبايل بالموقع: عدد أيام الحضور، ومتوسط ميعاد الحضور والانصراف، وعدد مرات التأخير.';
  static const String reportAttendanceTable = 'حضور الفريق';
  static const List<String> reportAttendanceHeads = <String>[
    'أيام',
    'الحضور',
    'الانصراف',
    'التأخير',
  ];

  static const String customerHistory = 'سجل العميل';
  static const String customerHistoryBody =
      'كل حاجة حصلت مع العميل من أول يوم، بالوقت: جه منين، واتعيّن لمين، واتسحب من مين، ومين غيّر المرحلة، والذكاء الاصطناعي ملأ إيه.';
  static const String customerHistoryTimeline = 'اللي حصل';
  static const String customerHistorySince = '\u200Fمن 12 نوفمبر';
  static const String customerHistoryName = 'سارة عبد الله';
  static const String customerHistoryExport = 'تصدير السجل';

  // Page header modules.
  static const String settingsBarTitle = 'الإعدادات';
  static const String settingsEyebrow = 'ضبط الحساب والفريق';
  static const String consoleBarTitle = 'لوحة صاحب السيستم';
  static const String consoleEyebrow = 'إدارة المنصة';
  static const String aiBarTitle = 'الذكاء الاصطناعي';
  static const String aiEyebrow = 'المساعد الذكي';
  static const String conversationsBarTitle = 'الرسائل';
  static const String conversationsEyebrow = 'التواصل مع العملاء';
  static const String broadcastBarTitle = 'الحملات';
  static const String broadcastEyebrow = 'رسايل الواتساب';
  static const String leadsBarTitle = 'العملاء';
  static const String projectsBarTitle = 'المشاريع';
  static const String agendaBarTitle = 'الأجندة';
  static const String automationBarTitle = 'الشغل التلقائي';
  static const String automationEyebrow = 'قواعد بتشتغل لوحدها';
  static const String settingsCompanyHeadline = 'بيانات الشركة';
}
