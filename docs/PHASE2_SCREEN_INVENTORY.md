# الشاشات غير الموصولة: 41 شاشة، والـendpoint بتاع كل واحدة

اتحسبت آلياً من رسم الاستيراد: كل ملف في `lib/` مش مستورده أي ملف تاني. النتيجة 46 ملف: **41 شاشة** + `app_side_drawer.dart` + `brand_mark.dart` + `console_web_mockups.dart` + الـmock repositories الاتنين (بقوا للاختبارات بس بعد ما `main.dart` بقى على الـAPI).

الحالة معناها:
- **متاح** = الـendpoint موجود في السيرفر دلوقتي ومتحقق منه باختبار.
- **مكتوب مش منفّذ** = موجود في `API_DOCUMENTATION.md` ولسه محتاج بناء.
- **مش في العقد** = الشاشة بتعرض/تعدّل حاجة ملهاش مسار في العقد خالص.

| # | الشاشة | الـendpoint | الحالة |
|---|---|---|---|
| 1 | `settings_company_screen` | `GET/PATCH /organization` | متاح |
| 2 | `settings_staff_screen` | `GET /memberships`, `POST /memberships/invite`, `PATCH /memberships/{id}`, `DELETE /memberships/{id}` | متاح |
| 3 | `settings_roles_screen` | `GET /roles` (قراءة) · التعديل: `POST /roles`, `PUT /roles/{id}/permissions` | متاح قراءة / مكتوب مش منفّذ كتابة |
| 4 | `settings_audit_screen` | `GET /audit-events` | متاح |
| 5 | `customer_notes_screen` | `GET /notes`, `POST /notes` | متاح |
| 6 | `customer_history_screen` | `GET /leads/{id}/activities` (+ `GET /conversations/{id}` لسجل الرسائل) | متاح جزئياً |
| 7 | `agenda_screen` | `GET /appointments` | مكتوب مش منفّذ |
| 8 | `book_appointment_screen` | `POST /appointments` | مكتوب مش منفّذ |
| 9 | `excel_import_screen` | `POST /leads/import`, `GET /leads/import/{jobId}` | مكتوب مش منفّذ |
| 10 | `projects_screen` | `GET /projects` | مكتوب مش منفّذ |
| 11 | `unit_match_screen` | `POST /units/match`, `POST /units/{id}/send` | مكتوب مش منفّذ |
| 12 | `notifications_screen` | `GET /notifications` | مكتوب مش منفّذ |
| 13 | `broadcast_list_screen` | `POST /broadcasts` | مكتوب مش منفّذ |
| 14 | `console_plans_screen` | `GET /platform/tenants` (جزئي) | مكتوب مش منفّذ |
| 15 | `console_signups_screen` | `GET /platform/tenants` (جزئي) | مكتوب مش منفّذ |
| 16 | `report_funnel_screen` | `GET /reports/pipeline` | مكتوب مش منفّذ |
| 17 | `report_sources_screen` | `GET /reports/leads?groupBy=source` | مكتوب مش منفّذ |
| 18 | `report_team_screen` | `GET /reports/team` | مكتوب مش منفّذ |
| 19 | `report_conversations_screen` | — | مش في العقد |
| 20 | `report_response_screen` | — | مش في العقد |
| 21 | `report_leaderboard_screen` | — | مش في العقد |
| 22 | `report_distribution_screen` | — | مش في العقد |
| 23 | `report_loss_screen` | — | مش في العقد |
| 24 | `report_viewings_screen` | — | مش في العقد |
| 25 | `report_followups_screen` | — | مش في العقد |
| 26 | `report_csat_screen` | — | مش في العقد |
| 27 | `report_sla_screen` | — | مش في العقد |
| 28 | `report_attendance_screen` | — | مش في العقد |
| 29 | `report_broadcast_screen` | — | مش في العقد |
| 30 | `settings_channels_screen` | — | مش في العقد |
| 31 | `settings_routing_screen` | — | مش في العقد |
| 32 | `settings_replies_screen` | — | مش في العقد |
| 33 | `settings_notifications_screen` | — | مش في العقد |
| 34 | `settings_fields_screen` | — (الجدول موجود: `custom_fields`) | مش في العقد |
| 35 | `settings_stages_screen` | `GET /pipelines` قراءة فقط، مفيش كتابة | مكتوب مش منفّذ جزئياً |
| 36 | `settings_billing_screen` | — (`billing.view` موجودة، مفيش مسار) | مش في العقد |
| 37 | `automation_screen` | — (`automation.manage`) | مش في العقد |
| 38 | `ai_agent_screen` | — (`ai.manage`) | مش في العقد |
| 39 | `ai_assistant_screen` | — | مش في العقد |
| 40 | `ai_knowledge_screen` | — | مش في العقد |
| 41 | `ai_usage_screen` | — | مش في العقد |

## الخلاصة بالأرقام

- **5 شاشات جاهزة للربط دلوقتي** ببيانات حقيقية (1–5)، وواحدة نصف جاهزة (6).
- **10 شاشات** الـendpoint بتاعها مكتوب في العقد ومحتاج بناء (7–16، وبعضها جزئي).
- **25 شاشة** ملهاش أي مسار في العقد (17–41): التقارير الـ11 اللي مش في العقد، إعدادات القنوات والردود والتوجيه والإشعارات والحقول، الفاتورة، الأتمتة، والأربع شاشات AI.

يعني **مش هينفع أوصّل 41 شاشة ببيانات حقيقية** قبل ما الـAPI يغطي 35 منهم على الأقل. الترتيب اللي أنصح بيه: (أ) أبني مسارات المحادثات والأجندة والمشاريع والوحدات والـdashboard، (ب) أوصّل الشاشات الستة الجاهزة + العشر اللي ليها عقد، (ج) نقرر معاك مصير الـ25 الباقية: إما تتشال من التنقل لحد ما يبقى ليها مسار، أو نضيف مساراتها للعقد الأول.

## الـmocks

`main.dart` بقى بيوصل: `ApiSessionRepository` + `ApiLeadsRepository`. الباقي (`MockHomeRepository`, `MockConversationRepository`, `MockOnboardingRepository`, `MockStaffRepository`, `MockTodayRepository`, `MockAgendaRepository`, `MockProjectsRepository`) لسه موصّل، لأن مساراتها لسه مش موجودة — دي بالظبط الشاشات اللي فوق. `MockSessionRepository` و`MockLeadsRepository` خرجوا من التطبيق وبقوا مستخدمين في الاختبارات بس.
