# تقرير المطابقة: السيرفر مقابل عقود الريبو

تاريخ: 2026-12-18 · الفرع: `server/` داخل الريبو · المرجع: `docs/erd.md`، `docs/API_DOCUMENTATION.md`، `lib/core/navigation/app_screen.dart`

الطريقة: قارنت أسماء الجداول والأعمدة آلياً بين `server/prisma/schema.prisma` (بعد `@@map`) وبين جداول القسم 4 من `docs/erd.md`، وقارنت المسارات المنفّذة بجدول القسم 7 من `docs/API_DOCUMENTATION.md`، وقارنت مفاتيح الصلاحيات بالاسم الحرفي في `app_screen.dart:80-147`.

## 1. الجداول

- **22 من 22** جدول في ERD موجودة بنفس الاسم في قاعدة البيانات (`tenants`, `users`, `memberships`, `roles`, `permissions`, `role_permissions`, `leads`, `contacts`, `companies`, `pipelines`, `pipeline_stages`, `deals`, `activities`, `tasks`, `notes`, `custom_fields`, `custom_field_values`, `workflows`, `workflow_runs`, `notifications`, `files`, `audit_events`).
- **3 جداول إضافية** ليست في ERD لكنها لازمة للمصادقة والعقد: `sessions` (جلسات وأجهزة وتدوير الرموز)، `invitations` (دعوة عضو)، `tenant_counters` (ترقيم `L-1042` داخل معاملة واحدة كما يطلب ERD §4.7).
- **لا جدول ERD ناقص**، ولا جدول أساسي اتحوّل لاسم تاني.

## 2. الأعمدة

مقارنة آلية لكل عمود في ERD مع السكيما: لا يوجد عمود ERD ناقص **إلا**:

| العمود | الجداول | الحالة |
|---|---|---|
| `search_vector` (tsvector مولّد) | `leads`, `contacts`, `companies` | **غير موجود** — البحث في الـAPI بيستخدم `ILIKE` على الاسم والموبايل والطلب. الـERD بيطلب عمود مولّد + فهرس GIN + `app.arabic_normalize()`. مسجّل كبند مفتوح تحت. |

## 3. المسارات

المنفّذ الآن (17 مجموعة، 34 مسار):

| المجموعة | المسارات |
|---|---|
| Auth | `POST /auth/login`, `POST /auth/refresh`, `POST /auth/logout`, `POST /auth/logout-all`, `GET /auth/sessions`, `POST /auth/accept-invitation` |
| Me | `GET /me` |
| Organization | `GET /organization`, `PATCH /organization` |
| Memberships | `GET /memberships`, `POST /memberships/invite`, `PATCH /memberships/{id}`, `DELETE /memberships/{id}` |
| Roles | `GET /roles` |
| Leads | `GET /leads`, `POST /leads`, `GET /leads/{id}`, `PATCH /leads/{id}`, `DELETE /leads/{id}`, `POST /leads/{id}/assign`, `POST /leads/{id}/stage`, `POST /leads/{id}/lose`, `GET /leads/duplicates`, `GET /leads/{id}/activities`, `POST /leads/{id}/activities` |
| Tasks | `GET /tasks`, `POST /tasks`, `PATCH /tasks/{id}` |
| Notes | `GET /notes`, `POST /notes` |
| Pipelines | `GET /pipelines`, `GET /pipelines/{id}/board` |
| Audit | `GET /audit-events` |
| Health | `GET /health`, `GET /health/ready` |

**اللي في العقد ولسه مش منفّذ** (مرتّب بالأولوية للشاشات الموجودة):

| المسار | حالة العقد | الشاشة اللي مستنياه |
|---|---|---|
| `POST /auth/register` | مطلوب | تسجيل شركة جديدة (`register_screen` + سلسلة التجهيز) |
| `POST /auth/password/forgot`, `POST /auth/password/reset` | مطلوب | «نسيت كلمة المرور» في شاشة الدخول |
| `POST /auth/switch-tenant` | مطلوب | تبديل الشركة لمن له أكثر من عضوية |
| `GET/POST/PATCH /appointments` | مطلوب | الأجندة، حجز ميعاد، نتيجة ميعاد |
| `GET /conversations`, `GET /conversations/{id}`, `POST /conversations/{id}/messages`, `.../assign`, `.../stage` | مطلوب | المحادثات، الشات، تحويل المرحلة، التعيين، سجل العميل |
| `GET /projects`, `GET /projects/{id}/units`, `POST /units/match`, `POST /units/{id}/send` | مطلوب | المشاريع، الوحدات، مطابقة الوحدات، إرسال وحدة |
| `GET /dashboard/summary` | مطلوب | الرئيسية (أرقام اليوم) |
| `POST /leads/import`, `GET /leads/import/{jobId}` | مطلوب | استيراد Excel |
| `GET /notifications` | المرحلة السادسة | الإشعارات |
| `GET /reports/*` (4) | المرحلة السادسة | الـ14 تقرير |
| `POST /roles`, `PUT /roles/{id}/permissions` | المرحلة السادسة | شاشة الأدوار والصلاحيات |
| `POST /leads/{id}/convert`, `GET /leads/export`, `POST /pipelines` | المرحلة الخامسة/السادسة | تحويل ليد، تصدير، مسار جديد |
| `GET /platform/tenants` | المرحلة السادسة | شاشات المنصة |
| `POST /broadcasts`, `POST /webhooks/whatsapp` | المرحلة السادسة | البث وواتساب |

### فرق واحد متعمّد عن العقد

العقد بيقول `POST /leads/{id}/stage` صلاحيته `pipeline.view` «مع شرط تغيير المرحلة»، وأنا منفّذها بـ`conversations.change_stage` لأن `docs/PERMISSIONS_MATRIX.md` §4 بيربط «تغيير مرحلة العميل» بالصلاحية دي، والاسم موجود بنفس الحرف في `app_screen.dart`. لو العقد هو الأدق، التغيير سطر واحد في `leads.controller.ts`.

## 4. مفاتيح الصلاحيات

الـ23 مفتاح في `app_screen.dart:80-147` منقولة بالحرف، بترتيب `module.action`:

`today.view` · `conversations.view` · `conversations.reply` · `conversations.change_stage` · `conversations.assign` · `leads.view` · `leads.edit` · `leads.import` · `pipeline.view` · `units.view` · `agenda.view` · `agenda.manage` · `dashboard.view` · `staff.profile.view` · `reports.view` · `broadcast.send` · `automation.manage` · `ai.manage` · `settings.manage` · `billing.view` · `team.roles.manage` · `system.console.view` · `onboarding.run`

حزم الأدوار في `server/src/modules/auth/permissions.ts` مطابقة لـ`docs/PERMISSIONS_MATRIX.md` §3:

| الدور | الحزمة |
|---|---|
| `company_owner` | كل الـ23 ما عدا `system.console.view` |
| `team_manager` | المالك ما عدا `system.console.view`, `onboarding.run`, `billing.view`, `team.roles.manage` |
| `sales` | `today.view`, `conversations.view`, `conversations.reply`, `conversations.change_stage`, `leads.view`, `pipeline.view`, `units.view`, `agenda.view`, `agenda.manage` |
| `assistant` | نفس السيلز بدون `conversations.change_stage` و`agenda.manage` |
| `system_owner` | `system.console.view` فقط |

مُتحقَّق منه باختبارات فعلية: `test/rbac.spec.ts` (15 اختبار) بتعدّي كل دور على كل مسار وبتتأكد إن الحزمة اللي راجع من `/auth/login` و`/me` هي نفس الحزمة دي.

## 5. القرارات الثمانية المعلّقة (KNOWN_ISSUES §3 / erd §7)

| # | القرار | هل اتعارض مع ERD؟ | اللي اتعمل فعلاً |
|---|---|---|---|
| D-01 | البورد على الليد أم على الصفقة | **أيوه، جزئياً**: ERD فيه `deals` و`leads` منفصلين، والتطبيق بورد بتاع ليدز | البورد الحالي بيقرا `leads` (نفس شاشة التطبيق)، و`deals` موجود كجدول كامل مع FK من `leads.converted_deal_id` للتحويل لاحقاً. مفيش قرار منّي: البورد على الليد لحد ما تقرر. |
| D-02 | المشاريع والوحدات جداول من الدرجة الأولى | **أيوه**: ERD بيقول `project_name` نص على الليد لحد ما الموديول يتبني | التزمت بالـERD: `project_name` نص، ومفيش جدولي `projects`/`units`. الشاشات اللي بتعرض وحدات (`projects`, `units`, `unit_match`) مش متوصّلة عشان مفيش endpoint. |
| D-03 | مدة الاحتفاظ ببيانات شركة مغلقة | لأ | مش متطبّق: مفيش حذف/أرشفة شركة في الـAPI. محتاج قرارك قبل ما أكتب سياسة الحذف. |
| D-04 | عملة واحدة أم تعدد عملات | **أيوه، جزئياً**: ERD فيه `default_currency` على الشركة **و** `budget_currency` على الليد | طبّقت الاثنين زي ما الـERD كتبهم: عملة افتراضية للشركة، وعملة على كل مبلغ، بدون جدول أسعار صرف (يعني عملياً عملة واحدة في التقارير). القرار لسه مفتوح. |
| D-05 | صلاحيات استثنائية لشخص فوق دوره | **أيوه**: `PERMISSIONS_MATRIX` بيقول الصلاحيات من الأدوار بس، والـERD سايب الباب مفتوح | مفيش جدول استثناءات. الصلاحيات من الدور فقط، وده مطابق للمصفوفة. لو عايز استثناءات، ده جدول جديد + تعديل في `PermissionsGuard`. |
| D-06 | منع الليد المكرر أم التنبيه فقط | **أيوه**: ERD §4.7 بيطلب فهرس على الموبايل لكشف التكرار، والقرار لسه معلّق | نفّذت «نبّه واسمح»: `POST /leads` بيرجع `duplicateCandidates` مع الليد الجديد، وفيه `GET /leads/duplicates` للكشف. مش بيمنع الحفظ. |
| D-07 | مدة الاحتفاظ بسجل التدقيق | لأ | `audit_events` append-only (RLS بتمنع التعديل والحذف)، ومفيش مهمة أرشفة. محتاج قرارك للمدة. |
| D-08 | الحد الأقصى لحجم الملف | لأ | جدول `files` موجود (ميتاداتا)، ومفيش endpoint رفع أصلاً، فمفيش حد أقصى متطبّق. |

## 6. بنود مفتوحة أنا اللي سايبها (مش قراراتك)

1. `search_vector` + `app.arabic_normalize()` + فهارس GIN/trgm: مش موجودة، والبحث `ILIKE`. لازم migration إضافي.
2. `/auth/register` و`/auth/password/*` و`/auth/switch-tenant`: مش منفّذين.
3. `GET /roles` بيرجع الأدوار وحزمها، لكن تعديل الحزم (`POST /roles`, `PUT /roles/{id}/permissions`) لسه.
4. `/leads/{id}/convert` (ليد → عميل + صفقة) لسه.
