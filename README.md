# Sakna CRM

A CRM for Arabic-speaking real-estate sales teams: leads, calls, unit matching, agenda, reports and team targets. This repository covers the mobile app.

The screens below are the approved design. The Flutter app is being built from them and the CRM guide.

![Sakna CRM](design/mobile/10-home.png)

## App screens (built so far)

66 of the 71 guide screens are built and rendered from the Flutter app at 390x844, right-to-left Arabic, plus four screens that go beyond the guide (monthly goals, call result, lead card, account). These are the implementation; the design galleries further down are the approved reference.

Added since the first batch: the agenda (weekly view and the new-appointment form), projects and units (project list, unit table with status filter, matching units to a customer), the Excel customer import, the notification centre, the side drawer, the customer notes and book-a-viewing screens, bulk messaging (campaign list and the four-step composer), the four AI screens (auto-reply agent with a conversation trial, knowledge base, sales assistant switches, monthly usage), the automation rules screen, the system-owner console (companies, plans, signups), and the first four settings screens (company, staff, roles and permissions, channels, lead routing, stages, custom fields, ready replies and tags, notification preferences, the audit log, the subscription), the fourteen reports (funnel, sources and ads, conversations, response speed, team, leaderboard, distribution, loss reasons, viewings, overdue follow-ups, broadcast, CSAT, SLA, attendance), and the customer history tab.

| # | Screen | File |
|---|---|---|
| 1 | Register | [`01-register.png`](app/screens/01-register.png) |
| 2 | Company details | [`02-company.png`](app/screens/02-company.png) |
| 3 | Industry | [`03-industry.png`](app/screens/03-industry.png) |
| 4 | Connect WhatsApp | [`04-whatsapp.png`](app/screens/04-whatsapp.png) |
| 5 | Team | [`05-team.png`](app/screens/05-team.png) |
| 6 | Monthly goals | [`06-goals.png`](app/screens/06-goals.png) |
| 7 | Lead assignment | [`07-assignment.png`](app/screens/07-assignment.png) |
| 8 | Ready | [`08-ready.png`](app/screens/08-ready.png) |
| 9 | Login | [`09-login.png`](app/screens/09-login.png) |
| 10 | Home | [`10-home.png`](app/screens/10-home.png) |
| 11 | Leads | [`11-leads.png`](app/screens/11-leads.png) |
| 12 | Lead profile | [`12-lead-profile.png`](app/screens/12-lead-profile.png) |
| 13 | Call result | [`13-call-result.png`](app/screens/13-call-result.png) |
| 14 | Conversations | [`14-conversations.png`](app/screens/14-conversations.png) |
| 15 | Conversation | [`15-chat.png`](app/screens/15-chat.png) |
| 16 | Change stage | [`16-change-stage.png`](app/screens/16-change-stage.png) |
| 17 | Assign and add assistant | [`17-assign.png`](app/screens/17-assign.png) |
| 18 | Pipeline board | [`18-pipeline.png`](app/screens/18-pipeline.png) |
| 19 | Lead card | [`19-lead-card.png`](app/screens/19-lead-card.png) |
| 20 | Loss reason | [`20-loss-reason.png`](app/screens/20-loss-reason.png) |
| 21 | Employee profile | [`21-employee-profile.png`](app/screens/21-employee-profile.png) |
| 22 | Today's work | [`22-today-work.png`](app/screens/22-today-work.png) |
| 23 | Bulk messages | [`23-broadcast-list.png`](app/screens/23-broadcast-list.png) |
| 24 | New bulk message | [`24-broadcast-composer.png`](app/screens/24-broadcast-composer.png) |
| 25 | Auto-reply agent | [`25-ai-agent.png`](app/screens/25-ai-agent.png) |
| 26 | Knowledge base | [`26-ai-knowledge.png`](app/screens/26-ai-knowledge.png) |
| 27 | Sales assistant | [`27-ai-assistant.png`](app/screens/27-ai-assistant.png) |
| 28 | AI usage | [`28-ai-usage.png`](app/screens/28-ai-usage.png) |
| 29 | Automation | [`29-automation.png`](app/screens/29-automation.png) |
| 30 | Company console | [`30-console-companies.png`](app/screens/30-console-companies.png) |
| 31 | Plans | [`31-console-plans.png`](app/screens/31-console-plans.png) |
| 32 | Signups | [`32-console-signups.png`](app/screens/32-console-signups.png) |
| 33 | Company settings | [`33-settings-company.png`](app/screens/33-settings-company.png) |
| 34 | Staff | [`34-settings-staff.png`](app/screens/34-settings-staff.png) |
| 35 | Roles and permissions | [`35-settings-roles.png`](app/screens/35-settings-roles.png) |
| 36 | Channels | [`36-settings-channels.png`](app/screens/36-settings-channels.png) |
| 37 | Lead routing | [`37-settings-routing.png`](app/screens/37-settings-routing.png) |
| 38 | Stages | [`38-settings-stages.png`](app/screens/38-settings-stages.png) |
| 39 | Custom fields | [`39-settings-fields.png`](app/screens/39-settings-fields.png) |
| 40 | Ready replies and tags | [`40-settings-replies.png`](app/screens/40-settings-replies.png) |
| 41 | Notification preferences | [`41-settings-notifications.png`](app/screens/41-settings-notifications.png) |
| 42 | Audit log | [`42-settings-audit.png`](app/screens/42-settings-audit.png) |
| 43 | Subscription | [`43-settings-billing.png`](app/screens/43-settings-billing.png) |
| 44 | Stage funnel report | [`44-report-funnel.png`](app/screens/44-report-funnel.png) |
| 45 | Sources report | [`45-report-sources.png`](app/screens/45-report-sources.png) |
| 46 | Conversations report | [`46-report-conversations.png`](app/screens/46-report-conversations.png) |
| 47 | Response speed report | [`47-report-response.png`](app/screens/47-report-response.png) |
| 48 | Team report | [`48-report-team.png`](app/screens/48-report-team.png) |
| 49 | Leaderboard report | [`49-report-leaderboard.png`](app/screens/49-report-leaderboard.png) |
| 50 | Distribution report | [`50-report-distribution.png`](app/screens/50-report-distribution.png) |
| 51 | Loss reasons report | [`51-report-loss.png`](app/screens/51-report-loss.png) |
| 52 | Viewings report | [`52-report-viewings.png`](app/screens/52-report-viewings.png) |
| 53 | Overdue follow-ups report | [`53-report-followups.png`](app/screens/53-report-followups.png) |
| 54 | Broadcast report | [`54-report-broadcast.png`](app/screens/54-report-broadcast.png) |
| 55 | CSAT report | [`55-report-csat.png`](app/screens/55-report-csat.png) |
| 56 | SLA report | [`56-report-sla.png`](app/screens/56-report-sla.png) |
| 57 | Attendance report | [`57-report-attendance.png`](app/screens/57-report-attendance.png) |
| 58 | Customer history | [`58-customer-history.png`](app/screens/58-customer-history.png) |

<img src="app/screens/01-register.png" width="170"> <img src="app/screens/02-company.png" width="170"> <img src="app/screens/03-industry.png" width="170"> <img src="app/screens/04-whatsapp.png" width="170"> <img src="app/screens/05-team.png" width="170"> <img src="app/screens/06-goals.png" width="170">
<img src="app/screens/07-assignment.png" width="170"> <img src="app/screens/08-ready.png" width="170"> <img src="app/screens/09-login.png" width="170"> <img src="app/screens/10-home.png" width="170"> <img src="app/screens/11-leads.png" width="170"> <img src="app/screens/12-lead-profile.png" width="170">
<img src="app/screens/13-call-result.png" width="170"> <img src="app/screens/14-conversations.png" width="170"> <img src="app/screens/15-chat.png" width="170"> <img src="app/screens/16-change-stage.png" width="170"> <img src="app/screens/17-assign.png" width="170"> <img src="app/screens/18-pipeline.png" width="170">
<img src="app/screens/19-lead-card.png" width="170"> <img src="app/screens/20-loss-reason.png" width="170"> <img src="app/screens/21-employee-profile.png" width="170"> <img src="app/screens/22-today-work.png" width="170"> 

## Mobile app screens (18)

Designed at 390×844, right-to-left Arabic. A new user registers, walks through seven setup steps, and lands in the workspace.

### Onboarding (8)

| # | Screen | File |
|---|---|---|
| 1 | Register | [`01-register.png`](design/mobile/01-register.png) |
| 2 | Company details | [`02-company.png`](design/mobile/02-company.png) |
| 3 | Industry | [`03-industry.png`](design/mobile/03-industry.png) |
| 4 | Connect WhatsApp | [`04-whatsapp.png`](design/mobile/04-whatsapp.png) |
| 5 | Team | [`05-team.png`](design/mobile/05-team.png) |
| 6 | Goals | [`06-goals.png`](design/mobile/06-goals.png) |
| 7 | Lead assignment | [`07-assignment.png`](design/mobile/07-assignment.png) |
| 8 | Ready | [`08-ready.png`](design/mobile/08-ready.png) |

<img src="design/mobile/01-register.png" width="170"> <img src="design/mobile/02-company.png" width="170"> <img src="design/mobile/03-industry.png" width="170"> <img src="design/mobile/04-whatsapp.png" width="170"> <img src="design/mobile/05-team.png" width="170"> <img src="design/mobile/06-goals.png" width="170">
<img src="design/mobile/07-assignment.png" width="170"> <img src="design/mobile/08-ready.png" width="170">

### The app (10)

| # | Screen | File |
|---|---|---|
| 9 | Login | [`09-login.png`](design/mobile/09-login.png) |
| 10 | Home | [`10-home.png`](design/mobile/10-home.png) |
| 11 | Leads | [`11-leads.png`](design/mobile/11-leads.png) |
| 12 | Lead detail | [`12-lead.png`](design/mobile/12-lead.png) |
| 13 | Call result | [`13-call-result.png`](design/mobile/13-call-result.png) |
| 14 | Unit matches | [`14-matches.png`](design/mobile/14-matches.png) |
| 15 | Agenda | [`15-agenda.png`](design/mobile/15-agenda.png) |
| 16 | Reports | [`16-reports.png`](design/mobile/16-reports.png) |
| 17 | Notifications | [`17-notifications.png`](design/mobile/17-notifications.png) |
| 18 | Account | [`18-account.png`](design/mobile/18-account.png) |

<img src="design/mobile/09-login.png" width="170"> <img src="design/mobile/10-home.png" width="170"> <img src="design/mobile/11-leads.png" width="170"> <img src="design/mobile/12-lead.png" width="170"> <img src="design/mobile/13-call-result.png" width="170"> <img src="design/mobile/14-matches.png" width="170">
<img src="design/mobile/15-agenda.png" width="170"> <img src="design/mobile/16-reports.png" width="170"> <img src="design/mobile/17-notifications.png" width="170"> <img src="design/mobile/18-account.png" width="170">

### Conversations (4 of 11 designed)

The first screens of the conversations group, on the same design system.

| # | Screen | File |
|---|---|---|
| 19 | Conversations inbox | [`01-conversations.png`](design/mobile/conversations/01-conversations.png) |
| 20 | Conversation | [`02-chat.png`](design/mobile/conversations/02-chat.png) |
| 21 | Change stage | [`03-change-stage.png`](design/mobile/conversations/03-change-stage.png) |
| 22 | Assign and add assistant | [`04-assign.png`](design/mobile/conversations/04-assign.png) |

<img src="design/mobile/conversations/01-conversations.png" width="170"> <img src="design/mobile/conversations/02-chat.png" width="170"> <img src="design/mobile/conversations/03-change-stage.png" width="170"> <img src="design/mobile/conversations/04-assign.png" width="170">

## What is still to build

The screen inventory comes from the CRM guide, which describes 71 screens one by one. 27 are built; 44 remain.

| Group | Screens | Built | Remaining |
|---|---:|---:|---:|
| Sign-in and setup | 7 | 7 | 0 |
| Structure and navigation | 4 | 4 | 0 |
| Conversations | 12 | 6 | 6 |
| Customers | 3 | 3 | 0 |
| Stages | 2 | 2 | 0 |
| Agenda | 2 | 2 | 0 |
| Projects and units | 3 | 3 | 0 |
| Bulk messaging | 5 | 0 | 5 |
| Automation | 1 | 0 | 1 |
| AI | 4 | 0 | 4 |
| Reports | 14 | 0 | 14 |
| Settings | 11 | 0 | 11 |
| Owner console | 3 | 0 | 3 |
| **Total** | **71** | **27** | **44** |

Four screens are built beyond the guide, from the design set: monthly goals in setup, call result, the lead card, and the account tab.

## Design system

Four looks ship in the app; the user picks one under "المظهر" in the account tab and the choice is remembered. The default is the sky blue.

| Token | Burgundy | Graphite | Sky | Green |
|---|---|---|---|---|
| Primary | `#6E1D2F` | `#0F0F12` | `#17648F` | `#0B3122` |
| Secondary | `#8E2A3E` | `#4C4E5A` | `#3C667F` | `#105A4B` |
| Gold | `#D9A05B` | `#C9CBD1` | `#F0B24A` | `#F1CC79` |
| Surface | `#FFFFFF` | `#1C1C21` | `#FFFFFF` | `#FFFFFF` |
| Background | `#FBF5F2` | `#14141A` | `#F4FAFF` | `#F2F3F5` |
| Muted text | `#8A6A70` | `#9A9AA6` | `#4A7893` | `#64746E` |

Every colour comes from `AppPalette`; widgets read the tokens and never hard-code a value. Muted text is kept at 4.5:1 or better against its card in all four looks. 16px card radius, 24px grid gap, 32px page margin, designed at 390×844.

## Status

- Build: 27 of 71 screens from the CRM guide are built and rendering, plus 4 screens beyond the guide.
- Specification coverage: of 59 items, 14 are fully covered, 12 are partially covered, and 33 are missing. These figures come from a separate audit kept outside this repository.
- Flutter app: in progress (agenda, projects, units, customer import and the four themes are in).
- Backend: not started.

All names, phone numbers, budgets and units in the screens are sample data for design review.

# sakna_crm

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
