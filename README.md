# Sakna CRM

A CRM for Arabic-first real-estate sales teams, built in Flutter: WhatsApp conversations, leads and a pipeline, units and matching, an agenda, fourteen reports, team permissions, and a console for the platform owner.

**Stack:** Flutter 3 (Dart) · Material widgets · clean architecture (`domain` / `data` / `presentation` per feature) · custom design system (`AppPalette`, four themes) · golden-image tests · right-to-left Arabic at 390x844.

## What it does and who it is for

Three kinds of user share one product.

- **The company** signs up, connects its WhatsApp number, adds the team and works every customer conversation in one place. Each lead carries a stage, an owner, an agenda and the units that fit it.
- **The team** gets a workspace shaped by its permissions: the owner sees the whole company, a manager runs the same settings except the roles grid and the subscription, a rep sees today’s work and the customers, an assistant reads and replies.
- **The platform owner** has a separate console for the subscribed companies, the plans and the signup funnel. That role carries no permission inside a company.

All data in this repository is demo data held in memory inside the app. There is no backend yet, so every screen opens on fixtures and nothing is persisted.

## Features by module

| Module | What it covers |
|---|---|
| Sign-up and setup | Create the account, company details, field, WhatsApp link, team, monthly goals, lead routing, ready |
| Sign-in and permissions | Email sign-in, five role bundles, a guard that blocks a screen the role may not open |
| Dashboard and navigation | Company dashboard, notification centre, side menu, bottom tabs per role, the account tab |
| Today and team | The rep’s day, the employee profile with workload and attendance |
| Conversations | Inbox with three panes, the thread, stage change, assignment, customer notes, customer history |
| Leads and pipeline | Lead table, lead profile, call result, lead card, loss reason, kanban board, Excel import |
| Agenda and viewings | Week agenda, new appointment, book a viewing from the conversation |
| Projects and units | Projects, the unit table, unit matching for a customer |
| Bulk messaging | Campaign list and the four-step composer with the WhatsApp preview |
| AI | Auto-reply agent, knowledge base, sales assistant switches, monthly AI usage |
| Automation | Workflow rules: when this happens, if this, do that |
| Reports | Funnel, sources, conversations, response speed, team, leaderboard, distribution, loss, viewings, follow-ups, campaigns, CSAT, SLA, attendance |
| Settings | Company, staff, roles and permissions, channels, routing, stages, custom fields, ready replies, notifications, audit log, subscription |
| Platform console | Companies, plans, signups |
| Themes | Burgundy (default), graphite, sky, green |

## Screens by role

Every frame below is rendered from the app: 390x844, right-to-left, one folder per role, numbered in the order a person walks that role’s flow. A screen that more than one role can open lives in each of their folders. The three web-console mockups are 1440x900.

### Company owner — 66 frames

Everything the owner of a real-estate company can open, from the first setup step to the subscription.

| # | Screen | File | What it shows |
|---|---|---|---|
| 1 | **Sign in**<br><img src="docs/screenshots/owner/01-owner-login.png" width="150"> | [`01-owner-login.png`](docs/screenshots/owner/01-owner-login.png) | Email and password, or a demo role, on the way into the workspace. |
| 2 | **Create account**<br><img src="docs/screenshots/owner/02-owner-register.png" width="150"> | [`02-owner-register.png`](docs/screenshots/owner/02-owner-register.png) | The first page a new company sees: what the system does, the sign-up form, 14-day trial with no card. |
| 3 | **Company details**<br><img src="docs/screenshots/owner/03-owner-company.png" width="150"> | [`03-owner-company.png`](docs/screenshots/owner/03-owner-company.png) | Setup step 1: company name, field, timezone, language and working hours. |
| 4 | **Choose the field**<br><img src="docs/screenshots/owner/04-owner-industry.png" width="150"> | [`04-owner-industry.png`](docs/screenshots/owner/04-owner-industry.png) | Setup step 2: the company picks its field and sees the lead stages the system will set up for it. |
| 5 | **Connect WhatsApp**<br><img src="docs/screenshots/owner/05-owner-whatsapp.png" width="150"> | [`05-owner-whatsapp.png`](docs/screenshots/owner/05-owner-whatsapp.png) | Setup step 3: link the company number by QR code so customer messages land in the system. |
| 6 | **Add the team**<br><img src="docs/screenshots/owner/06-owner-team.png" width="150"> | [`06-owner-team.png`](docs/screenshots/owner/06-owner-team.png) | Setup step 4: invite the employees; each one gets an email to set a password. |
| 7 | **Monthly goals**<br><img src="docs/screenshots/owner/07-owner-goals.png" width="150"> | [`07-owner-goals.png`](docs/screenshots/owner/07-owner-goals.png) | Setup step 5: the month targets for the team. |
| 8 | **Lead routing**<br><img src="docs/screenshots/owner/08-owner-assignment.png" width="150"> | [`08-owner-assignment.png`](docs/screenshots/owner/08-owner-assignment.png) | Setup step 6: where a new lead goes when a customer messages. |
| 9 | **Account ready**<br><img src="docs/screenshots/owner/09-owner-ready.png" width="150"> | [`09-owner-ready.png`](docs/screenshots/owner/09-owner-ready.png) | Setup step 7: a summary of the company, stages, WhatsApp, team and routing. |
| 10 | **Dashboard**<br><img src="docs/screenshots/owner/10-owner-home.png" width="150"> | [`10-owner-home.png`](docs/screenshots/owner/10-owner-home.png) | The manager's one-screen view of the work. |
| 11 | **Notifications**<br><img src="docs/screenshots/owner/11-owner-notifications.png" width="150"> | [`11-owner-notifications.png`](docs/screenshots/owner/11-owner-notifications.png) | Every alert in one list: new leads, mentions, overdue follow-ups, system notices. |
| 12 | **Side menu**<br><img src="docs/screenshots/owner/12-owner-side-drawer.png" width="150"> | [`12-owner-side-drawer.png`](docs/screenshots/owner/12-owner-side-drawer.png) | The four link groups the guide lists, with search, language and the signed-in user. |
| 13 | **Today’s work**<br><img src="docs/screenshots/owner/13-owner-today-work.png" width="150"> | [`13-owner-today-work.png`](docs/screenshots/owner/13-owner-today-work.png) | The rep's day: the calls, follow-ups, viewings and messages due now. |
| 14 | **Employee profile**<br><img src="docs/screenshots/owner/14-owner-employee-profile.png" width="150"> | [`14-owner-employee-profile.png`](docs/screenshots/owner/14-owner-employee-profile.png) | Everything about one employee: workload, activity, attendance, targets. |
| 15 | **Conversations**<br><img src="docs/screenshots/owner/15-owner-conversations.png" width="150"> | [`15-owner-conversations.png`](docs/screenshots/owner/15-owner-conversations.png) | Three panes: the thread list, the conversation, and the customer on the side. |
| 16 | **Conversation**<br><img src="docs/screenshots/owner/16-owner-chat.png" width="150"> | [`16-owner-chat.png`](docs/screenshots/owner/16-owner-chat.png) | One WhatsApp, Facebook or Instagram thread, with the stage on top and the reply box below. |
| 17 | **Change stage**<br><img src="docs/screenshots/owner/17-owner-change-stage.png" width="150"> | [`17-owner-change-stage.png`](docs/screenshots/owner/17-owner-change-stage.png) | The stage menu that opens from the chip above the conversation. |
| 18 | **Assign and add assistant**<br><img src="docs/screenshots/owner/18-owner-assign.png" width="150"> | [`18-owner-assign.png`](docs/screenshots/owner/18-owner-assign.png) | Hand the conversation to an employee, with each one’s current load. |
| 19 | **Customer notes**<br><img src="docs/screenshots/owner/19-owner-customer-notes.png" width="150"> | [`19-owner-customer-notes.png`](docs/screenshots/owner/19-owner-customer-notes.png) | The notes tab beside the conversation; the team sees it, the customer does not. |
| 20 | **Customer history**<br><img src="docs/screenshots/owner/20-owner-customer-history.png" width="150"> | [`20-owner-customer-history.png`](docs/screenshots/owner/20-owner-customer-history.png) | Everything that happened with this customer since day one. |
| 21 | **Leads**<br><img src="docs/screenshots/owner/21-owner-leads.png" width="150"> | [`21-owner-leads.png`](docs/screenshots/owner/21-owner-leads.png) | Every lead in one table, with the bulk action bar when rows are selected. |
| 22 | **Lead profile**<br><img src="docs/screenshots/owner/22-owner-lead-profile.png" width="150"> | [`22-owner-lead-profile.png`](docs/screenshots/owner/22-owner-lead-profile.png) | Everything about one lead on a single page. |
| 23 | **Call result**<br><img src="docs/screenshots/owner/23-owner-call-result.png" width="150"> | [`23-owner-call-result.png`](docs/screenshots/owner/23-owner-call-result.png) | What the rep records after a call: the outcome and the next step. |
| 24 | **Lead card**<br><img src="docs/screenshots/owner/24-owner-lead-card.png" width="150"> | [`24-owner-lead-card.png`](docs/screenshots/owner/24-owner-lead-card.png) | The short card the rep shares with the customer. |
| 25 | **Loss reason**<br><img src="docs/screenshots/owner/25-owner-loss-reason.png" width="150"> | [`25-owner-loss-reason.png`](docs/screenshots/owner/25-owner-loss-reason.png) | A lead marked lost needs a reason: price, no answer, competitor, unqualified. |
| 26 | **Pipeline board**<br><img src="docs/screenshots/owner/26-owner-pipeline.png" width="150"> | [`26-owner-pipeline.png`](docs/screenshots/owner/26-owner-pipeline.png) | Leads as cards in stage columns, with each column’s count and value. |
| 27 | **Import leads from Excel**<br><img src="docs/screenshots/owner/27-owner-excel-import.png" width="150"> | [`27-owner-excel-import.png`](docs/screenshots/owner/27-owner-excel-import.png) | Load an existing customer file once instead of typing it in. |
| 28 | **Agenda**<br><img src="docs/screenshots/owner/28-owner-agenda.png" width="150"> | [`28-owner-agenda.png`](docs/screenshots/owner/28-owner-agenda.png) | The week’s viewings, meetings and calls, each type in its own colour. |
| 29 | **New appointment**<br><img src="docs/screenshots/owner/29-owner-add-appointment.png" width="150"> | [`29-owner-add-appointment.png`](docs/screenshots/owner/29-owner-add-appointment.png) | The form behind the + button: type, customer, time, place. |
| 30 | **Book a viewing**<br><img src="docs/screenshots/owner/30-owner-book-appointment.png" width="150"> | [`30-owner-book-appointment.png`](docs/screenshots/owner/30-owner-book-appointment.png) | Book a viewing or a meeting for the customer without leaving the conversation. |
| 31 | **Projects**<br><img src="docs/screenshots/owner/31-owner-projects.png" width="150"> | [`31-owner-projects.png`](docs/screenshots/owner/31-owner-projects.png) | Every project the company sells. |
| 32 | **Units**<br><img src="docs/screenshots/owner/32-owner-units.png" width="150"> | [`32-owner-units.png`](docs/screenshots/owner/32-owner-units.png) | One project’s units in a table, filtered by status. |
| 33 | **Unit match**<br><img src="docs/screenshots/owner/33-owner-unit-match.png" width="150"> | [`33-owner-unit-match.png`](docs/screenshots/owner/33-owner-unit-match.png) | Pick a customer and the system ranks the available units that fit. |
| 34 | **Campaigns**<br><img src="docs/screenshots/owner/34-owner-broadcast-list.png" width="150"> | [`34-owner-broadcast-list.png`](docs/screenshots/owner/34-owner-broadcast-list.png) | Bulk messages to a group of customers: a new offer, an invitation. |
| 35 | **New campaign**<br><img src="docs/screenshots/owner/35-owner-broadcast-composer.png" width="150"> | [`35-owner-broadcast-composer.png`](docs/screenshots/owner/35-owner-broadcast-composer.png) | The four-step composer: audience, message, timing and protection, review. |
| 36 | **Auto-reply agent**<br><img src="docs/screenshots/owner/36-owner-ai-agent.png" width="150"> | [`36-owner-ai-agent.png`](docs/screenshots/owner/36-owner-ai-agent.png) | Answers when no rep is free, asks the qualifying questions, then hands the lead to a rep with a summary. |
| 37 | **Knowledge base**<br><img src="docs/screenshots/owner/37-owner-ai-knowledge.png" width="150"> | [`37-owner-ai-knowledge.png`](docs/screenshots/owner/37-owner-ai-knowledge.png) | The files the agent answers from. |
| 38 | **Sales assistant**<br><img src="docs/screenshots/owner/38-owner-ai-assistant.png" width="150"> | [`38-owner-ai-assistant.png`](docs/screenshots/owner/38-owner-ai-assistant.png) | The AI helpers a rep can switch on and off. |
| 39 | **AI usage**<br><img src="docs/screenshots/owner/39-owner-ai-usage.png" width="150"> | [`39-owner-ai-usage.png`](docs/screenshots/owner/39-owner-ai-usage.png) | This month’s AI numbers. |
| 40 | **Automation**<br><img src="docs/screenshots/owner/40-owner-automation.png" width="150"> | [`40-owner-automation.png`](docs/screenshots/owner/40-owner-automation.png) | Rules the system runs on its own: when this happens, if this, do that. |
| 41 | **Stage funnel**<br><img src="docs/screenshots/owner/41-owner-report-funnel.png" width="150"> | [`41-owner-report-funnel.png`](docs/screenshots/owner/41-owner-report-funnel.png) | How many leads reached each stage, the pass rate between stages, and the days spent in each. |
| 42 | **Sources and ads**<br><img src="docs/screenshots/owner/42-owner-report-sources.png" width="150"> | [`42-owner-report-sources.png`](docs/screenshots/owner/42-owner-report-sources.png) | Leads per source and per ad campaign, and how many qualified, viewed and signed. |
| 43 | **Conversations report**<br><img src="docs/screenshots/owner/43-owner-report-conversations.png" width="150"> | [`43-owner-report-conversations.png`](docs/screenshots/owner/43-owner-report-conversations.png) | Opened and closed conversations, and the busiest days and hours. |
| 44 | **Response speed**<br><img src="docs/screenshots/owner/44-owner-report-response.png" width="150"> | [`44-owner-report-response.png`](docs/screenshots/owner/44-owner-report-response.png) | First reply and close time per employee, and who waited too long. |
| 45 | **Team report**<br><img src="docs/screenshots/owner/45-owner-report-team.png" width="150"> | [`45-owner-report-team.png`](docs/screenshots/owner/45-owner-report-team.png) | One row per employee: customers, conversations, reply speed, viewings, contracts. |
| 46 | **Leaderboard**<br><img src="docs/screenshots/owner/46-owner-report-leaderboard.png" width="150"> | [`46-owner-report-leaderboard.png`](docs/screenshots/owner/46-owner-report-leaderboard.png) | The month’s ranking, scored from contracts, viewings and reply speed. |
| 47 | **Distribution report**<br><img src="docs/screenshots/owner/47-owner-report-distribution.png" width="150"> | [`47-owner-report-distribution.png`](docs/screenshots/owner/47-owner-report-distribution.png) | Leads auto-assigned, pulled back or sent to the AI, per employee. |
| 48 | **Loss reasons**<br><img src="docs/screenshots/owner/48-owner-report-loss.png" width="150"> | [`48-owner-report-loss.png`](docs/screenshots/owner/48-owner-report-loss.png) | Why customers are lost: price, no answer, competitor, unqualified. |
| 49 | **Viewings report**<br><img src="docs/screenshots/owner/49-owner-report-viewings.png" width="150"> | [`49-owner-report-viewings.png`](docs/screenshots/owner/49-owner-report-viewings.png) | Booked, held and missed viewings, and how many went into negotiation, per project. |
| 50 | **Overdue follow-ups**<br><img src="docs/screenshots/owner/50-owner-report-followups.png" width="150"> | [`50-owner-report-followups.png`](docs/screenshots/owner/50-owner-report-followups.png) | Who is late on follow-ups, how many, and with which customers. |
| 51 | **Campaign report**<br><img src="docs/screenshots/owner/51-owner-report-broadcast.png" width="150"> | [`51-owner-report-broadcast.png`](docs/screenshots/owner/51-owner-report-broadcast.png) | Each campaign’s reach, read rate, reply rate and opt-outs. |
| 52 | **Customer rating (CSAT)**<br><img src="docs/screenshots/owner/52-owner-report-csat.png" width="150"> | [`52-owner-report-csat.png`](docs/screenshots/owner/52-owner-report-csat.png) | The average rating after signing, how many are below 3, split by employee. |
| 53 | **SLA report**<br><img src="docs/screenshots/owner/53-owner-report-sla.png" width="150"> | [`53-owner-report-sla.png`](docs/screenshots/owner/53-owner-report-sla.png) | The share of conversations answered within 10 minutes, per employee. |
| 54 | **Attendance report**<br><img src="docs/screenshots/owner/54-owner-report-attendance.png" width="150"> | [`54-owner-report-attendance.png`](docs/screenshots/owner/54-owner-report-attendance.png) | Check-in and check-out from the phone with location, late arrivals included. |
| 55 | **Company settings**<br><img src="docs/screenshots/owner/55-owner-settings-company.png" width="150"> | [`55-owner-settings-company.png`](docs/screenshots/owner/55-owner-settings-company.png) | The company basics and the eleven settings sections. |
| 56 | **Staff**<br><img src="docs/screenshots/owner/56-owner-settings-staff.png" width="150"> | [`56-owner-settings-staff.png`](docs/screenshots/owner/56-owner-settings-staff.png) | Every user with role, team, status and last seen; invite, teams, edit. |
| 57 | **Roles and permissions**<br><img src="docs/screenshots/owner/57-owner-settings-roles.png" width="150"> | [`57-owner-settings-roles.png`](docs/screenshots/owner/57-owner-settings-roles.png) | The grid that decides what each role may do. The owner’s column is fixed. |
| 58 | **Channels**<br><img src="docs/screenshots/owner/58-owner-settings-channels.png" width="150"> | [`58-owner-settings-channels.png`](docs/screenshots/owner/58-owner-settings-channels.png) | Every linked WhatsApp number and its state, plus the other channels. |
| 59 | **Lead routing**<br><img src="docs/screenshots/owner/59-owner-settings-routing.png" width="150"> | [`59-owner-settings-routing.png`](docs/screenshots/owner/59-owner-settings-routing.png) | Per source: the routing method, the owner, the pull-back rule and the fallback. |
| 60 | **Stages**<br><img src="docs/screenshots/owner/60-owner-settings-stages.png" width="150"> | [`60-owner-settings-stages.png`](docs/screenshots/owner/60-owner-settings-stages.png) | The sales stages in order with their colours, and the loss reasons. |
| 61 | **Custom fields**<br><img src="docs/screenshots/owner/61-owner-settings-fields.png" width="150"> | [`61-owner-settings-fields.png`](docs/screenshots/owner/61-owner-settings-fields.png) | The extra data recorded per customer: type, options, required. |
| 62 | **Ready replies and tags**<br><img src="docs/screenshots/owner/62-owner-settings-replies.png" width="150"> | [`62-owner-settings-replies.png`](docs/screenshots/owner/62-owner-settings-replies.png) | The replies a rep inserts with / in a conversation, with usage counts, and the tags. |
| 63 | **Notification preferences**<br><img src="docs/screenshots/owner/63-owner-settings-notifications.png" width="150"> | [`63-owner-settings-notifications.png`](docs/screenshots/owner/63-owner-settings-notifications.png) | Which alerts each employee gets, and where: in the system, on the phone, by email. |
| 64 | **Audit log**<br><img src="docs/screenshots/owner/64-owner-settings-audit.png" width="150"> | [`64-owner-settings-audit.png`](docs/screenshots/owner/64-owner-settings-audit.png) | Who changed what in the settings, and when. |
| 65 | **Subscription**<br><img src="docs/screenshots/owner/65-owner-settings-billing.png" width="150"> | [`65-owner-settings-billing.png`](docs/screenshots/owner/65-owner-settings-billing.png) | The current plan, its renewal date, and this month’s usage. The owner reads it; the platform owner changes it. |
| 66 | **Account**<br><img src="docs/screenshots/owner/66-owner-account.png" width="150"> | [`66-owner-account.png`](docs/screenshots/owner/66-owner-account.png) | Profile, role, company, phone, the four themes and the role switcher. |

### Team manager — 56 frames

The same workspace as the owner, minus the roles grid, the subscription and the setup flow.

| # | Screen | File | What it shows |
|---|---|---|---|
| 1 | **Sign in**<br><img src="docs/screenshots/manager/01-manager-login.png" width="150"> | [`01-manager-login.png`](docs/screenshots/manager/01-manager-login.png) | Email and password, or a demo role, on the way into the workspace. |
| 2 | **Dashboard**<br><img src="docs/screenshots/manager/02-manager-home.png" width="150"> | [`02-manager-home.png`](docs/screenshots/manager/02-manager-home.png) | The manager's one-screen view of the work. |
| 3 | **Notifications**<br><img src="docs/screenshots/manager/03-manager-notifications.png" width="150"> | [`03-manager-notifications.png`](docs/screenshots/manager/03-manager-notifications.png) | Every alert in one list: new leads, mentions, overdue follow-ups, system notices. |
| 4 | **Today’s work**<br><img src="docs/screenshots/manager/04-manager-today-work.png" width="150"> | [`04-manager-today-work.png`](docs/screenshots/manager/04-manager-today-work.png) | The rep's day: the calls, follow-ups, viewings and messages due now. |
| 5 | **Bottom tabs, manager**<br><img src="docs/screenshots/manager/05-manager-nav-manager.png" width="150"> | [`05-manager-nav-manager.png`](docs/screenshots/manager/05-manager-nav-manager.png) | Six tabs: dashboard, conversations, leads, agenda, reports, profile. |
| 6 | **Employee profile**<br><img src="docs/screenshots/manager/06-manager-employee-profile.png" width="150"> | [`06-manager-employee-profile.png`](docs/screenshots/manager/06-manager-employee-profile.png) | Everything about one employee: workload, activity, attendance, targets. |
| 7 | **Conversations**<br><img src="docs/screenshots/manager/07-manager-conversations.png" width="150"> | [`07-manager-conversations.png`](docs/screenshots/manager/07-manager-conversations.png) | Three panes: the thread list, the conversation, and the customer on the side. |
| 8 | **Conversation**<br><img src="docs/screenshots/manager/08-manager-chat.png" width="150"> | [`08-manager-chat.png`](docs/screenshots/manager/08-manager-chat.png) | One WhatsApp, Facebook or Instagram thread, with the stage on top and the reply box below. |
| 9 | **Change stage**<br><img src="docs/screenshots/manager/09-manager-change-stage.png" width="150"> | [`09-manager-change-stage.png`](docs/screenshots/manager/09-manager-change-stage.png) | The stage menu that opens from the chip above the conversation. |
| 10 | **Assign and add assistant**<br><img src="docs/screenshots/manager/10-manager-assign.png" width="150"> | [`10-manager-assign.png`](docs/screenshots/manager/10-manager-assign.png) | Hand the conversation to an employee, with each one’s current load. |
| 11 | **Customer notes**<br><img src="docs/screenshots/manager/11-manager-customer-notes.png" width="150"> | [`11-manager-customer-notes.png`](docs/screenshots/manager/11-manager-customer-notes.png) | The notes tab beside the conversation; the team sees it, the customer does not. |
| 12 | **Customer history**<br><img src="docs/screenshots/manager/12-manager-customer-history.png" width="150"> | [`12-manager-customer-history.png`](docs/screenshots/manager/12-manager-customer-history.png) | Everything that happened with this customer since day one. |
| 13 | **Leads**<br><img src="docs/screenshots/manager/13-manager-leads.png" width="150"> | [`13-manager-leads.png`](docs/screenshots/manager/13-manager-leads.png) | Every lead in one table, with the bulk action bar when rows are selected. |
| 14 | **Lead profile**<br><img src="docs/screenshots/manager/14-manager-lead-profile.png" width="150"> | [`14-manager-lead-profile.png`](docs/screenshots/manager/14-manager-lead-profile.png) | Everything about one lead on a single page. |
| 15 | **Call result**<br><img src="docs/screenshots/manager/15-manager-call-result.png" width="150"> | [`15-manager-call-result.png`](docs/screenshots/manager/15-manager-call-result.png) | What the rep records after a call: the outcome and the next step. |
| 16 | **Lead card**<br><img src="docs/screenshots/manager/16-manager-lead-card.png" width="150"> | [`16-manager-lead-card.png`](docs/screenshots/manager/16-manager-lead-card.png) | The short card the rep shares with the customer. |
| 17 | **Loss reason**<br><img src="docs/screenshots/manager/17-manager-loss-reason.png" width="150"> | [`17-manager-loss-reason.png`](docs/screenshots/manager/17-manager-loss-reason.png) | A lead marked lost needs a reason: price, no answer, competitor, unqualified. |
| 18 | **Pipeline board**<br><img src="docs/screenshots/manager/18-manager-pipeline.png" width="150"> | [`18-manager-pipeline.png`](docs/screenshots/manager/18-manager-pipeline.png) | Leads as cards in stage columns, with each column’s count and value. |
| 19 | **Import leads from Excel**<br><img src="docs/screenshots/manager/19-manager-excel-import.png" width="150"> | [`19-manager-excel-import.png`](docs/screenshots/manager/19-manager-excel-import.png) | Load an existing customer file once instead of typing it in. |
| 20 | **Agenda**<br><img src="docs/screenshots/manager/20-manager-agenda.png" width="150"> | [`20-manager-agenda.png`](docs/screenshots/manager/20-manager-agenda.png) | The week’s viewings, meetings and calls, each type in its own colour. |
| 21 | **New appointment**<br><img src="docs/screenshots/manager/21-manager-add-appointment.png" width="150"> | [`21-manager-add-appointment.png`](docs/screenshots/manager/21-manager-add-appointment.png) | The form behind the + button: type, customer, time, place. |
| 22 | **Book a viewing**<br><img src="docs/screenshots/manager/22-manager-book-appointment.png" width="150"> | [`22-manager-book-appointment.png`](docs/screenshots/manager/22-manager-book-appointment.png) | Book a viewing or a meeting for the customer without leaving the conversation. |
| 23 | **Projects**<br><img src="docs/screenshots/manager/23-manager-projects.png" width="150"> | [`23-manager-projects.png`](docs/screenshots/manager/23-manager-projects.png) | Every project the company sells. |
| 24 | **Units**<br><img src="docs/screenshots/manager/24-manager-units.png" width="150"> | [`24-manager-units.png`](docs/screenshots/manager/24-manager-units.png) | One project’s units in a table, filtered by status. |
| 25 | **Unit match**<br><img src="docs/screenshots/manager/25-manager-unit-match.png" width="150"> | [`25-manager-unit-match.png`](docs/screenshots/manager/25-manager-unit-match.png) | Pick a customer and the system ranks the available units that fit. |
| 26 | **Campaigns**<br><img src="docs/screenshots/manager/26-manager-broadcast-list.png" width="150"> | [`26-manager-broadcast-list.png`](docs/screenshots/manager/26-manager-broadcast-list.png) | Bulk messages to a group of customers: a new offer, an invitation. |
| 27 | **New campaign**<br><img src="docs/screenshots/manager/27-manager-broadcast-composer.png" width="150"> | [`27-manager-broadcast-composer.png`](docs/screenshots/manager/27-manager-broadcast-composer.png) | The four-step composer: audience, message, timing and protection, review. |
| 28 | **Auto-reply agent**<br><img src="docs/screenshots/manager/28-manager-ai-agent.png" width="150"> | [`28-manager-ai-agent.png`](docs/screenshots/manager/28-manager-ai-agent.png) | Answers when no rep is free, asks the qualifying questions, then hands the lead to a rep with a summary. |
| 29 | **Knowledge base**<br><img src="docs/screenshots/manager/29-manager-ai-knowledge.png" width="150"> | [`29-manager-ai-knowledge.png`](docs/screenshots/manager/29-manager-ai-knowledge.png) | The files the agent answers from. |
| 30 | **Sales assistant**<br><img src="docs/screenshots/manager/30-manager-ai-assistant.png" width="150"> | [`30-manager-ai-assistant.png`](docs/screenshots/manager/30-manager-ai-assistant.png) | The AI helpers a rep can switch on and off. |
| 31 | **AI usage**<br><img src="docs/screenshots/manager/31-manager-ai-usage.png" width="150"> | [`31-manager-ai-usage.png`](docs/screenshots/manager/31-manager-ai-usage.png) | This month’s AI numbers. |
| 32 | **Automation**<br><img src="docs/screenshots/manager/32-manager-automation.png" width="150"> | [`32-manager-automation.png`](docs/screenshots/manager/32-manager-automation.png) | Rules the system runs on its own: when this happens, if this, do that. |
| 33 | **Stage funnel**<br><img src="docs/screenshots/manager/33-manager-report-funnel.png" width="150"> | [`33-manager-report-funnel.png`](docs/screenshots/manager/33-manager-report-funnel.png) | How many leads reached each stage, the pass rate between stages, and the days spent in each. |
| 34 | **Sources and ads**<br><img src="docs/screenshots/manager/34-manager-report-sources.png" width="150"> | [`34-manager-report-sources.png`](docs/screenshots/manager/34-manager-report-sources.png) | Leads per source and per ad campaign, and how many qualified, viewed and signed. |
| 35 | **Conversations report**<br><img src="docs/screenshots/manager/35-manager-report-conversations.png" width="150"> | [`35-manager-report-conversations.png`](docs/screenshots/manager/35-manager-report-conversations.png) | Opened and closed conversations, and the busiest days and hours. |
| 36 | **Response speed**<br><img src="docs/screenshots/manager/36-manager-report-response.png" width="150"> | [`36-manager-report-response.png`](docs/screenshots/manager/36-manager-report-response.png) | First reply and close time per employee, and who waited too long. |
| 37 | **Team report**<br><img src="docs/screenshots/manager/37-manager-report-team.png" width="150"> | [`37-manager-report-team.png`](docs/screenshots/manager/37-manager-report-team.png) | One row per employee: customers, conversations, reply speed, viewings, contracts. |
| 38 | **Leaderboard**<br><img src="docs/screenshots/manager/38-manager-report-leaderboard.png" width="150"> | [`38-manager-report-leaderboard.png`](docs/screenshots/manager/38-manager-report-leaderboard.png) | The month’s ranking, scored from contracts, viewings and reply speed. |
| 39 | **Distribution report**<br><img src="docs/screenshots/manager/39-manager-report-distribution.png" width="150"> | [`39-manager-report-distribution.png`](docs/screenshots/manager/39-manager-report-distribution.png) | Leads auto-assigned, pulled back or sent to the AI, per employee. |
| 40 | **Loss reasons**<br><img src="docs/screenshots/manager/40-manager-report-loss.png" width="150"> | [`40-manager-report-loss.png`](docs/screenshots/manager/40-manager-report-loss.png) | Why customers are lost: price, no answer, competitor, unqualified. |
| 41 | **Viewings report**<br><img src="docs/screenshots/manager/41-manager-report-viewings.png" width="150"> | [`41-manager-report-viewings.png`](docs/screenshots/manager/41-manager-report-viewings.png) | Booked, held and missed viewings, and how many went into negotiation, per project. |
| 42 | **Overdue follow-ups**<br><img src="docs/screenshots/manager/42-manager-report-followups.png" width="150"> | [`42-manager-report-followups.png`](docs/screenshots/manager/42-manager-report-followups.png) | Who is late on follow-ups, how many, and with which customers. |
| 43 | **Campaign report**<br><img src="docs/screenshots/manager/43-manager-report-broadcast.png" width="150"> | [`43-manager-report-broadcast.png`](docs/screenshots/manager/43-manager-report-broadcast.png) | Each campaign’s reach, read rate, reply rate and opt-outs. |
| 44 | **Customer rating (CSAT)**<br><img src="docs/screenshots/manager/44-manager-report-csat.png" width="150"> | [`44-manager-report-csat.png`](docs/screenshots/manager/44-manager-report-csat.png) | The average rating after signing, how many are below 3, split by employee. |
| 45 | **SLA report**<br><img src="docs/screenshots/manager/45-manager-report-sla.png" width="150"> | [`45-manager-report-sla.png`](docs/screenshots/manager/45-manager-report-sla.png) | The share of conversations answered within 10 minutes, per employee. |
| 46 | **Attendance report**<br><img src="docs/screenshots/manager/46-manager-report-attendance.png" width="150"> | [`46-manager-report-attendance.png`](docs/screenshots/manager/46-manager-report-attendance.png) | Check-in and check-out from the phone with location, late arrivals included. |
| 47 | **Company settings**<br><img src="docs/screenshots/manager/47-manager-settings-company.png" width="150"> | [`47-manager-settings-company.png`](docs/screenshots/manager/47-manager-settings-company.png) | The company basics and the eleven settings sections. |
| 48 | **Staff**<br><img src="docs/screenshots/manager/48-manager-settings-staff.png" width="150"> | [`48-manager-settings-staff.png`](docs/screenshots/manager/48-manager-settings-staff.png) | Every user with role, team, status and last seen; invite, teams, edit. |
| 49 | **Channels**<br><img src="docs/screenshots/manager/49-manager-settings-channels.png" width="150"> | [`49-manager-settings-channels.png`](docs/screenshots/manager/49-manager-settings-channels.png) | Every linked WhatsApp number and its state, plus the other channels. |
| 50 | **Lead routing**<br><img src="docs/screenshots/manager/50-manager-settings-routing.png" width="150"> | [`50-manager-settings-routing.png`](docs/screenshots/manager/50-manager-settings-routing.png) | Per source: the routing method, the owner, the pull-back rule and the fallback. |
| 51 | **Stages**<br><img src="docs/screenshots/manager/51-manager-settings-stages.png" width="150"> | [`51-manager-settings-stages.png`](docs/screenshots/manager/51-manager-settings-stages.png) | The sales stages in order with their colours, and the loss reasons. |
| 52 | **Custom fields**<br><img src="docs/screenshots/manager/52-manager-settings-fields.png" width="150"> | [`52-manager-settings-fields.png`](docs/screenshots/manager/52-manager-settings-fields.png) | The extra data recorded per customer: type, options, required. |
| 53 | **Ready replies and tags**<br><img src="docs/screenshots/manager/53-manager-settings-replies.png" width="150"> | [`53-manager-settings-replies.png`](docs/screenshots/manager/53-manager-settings-replies.png) | The replies a rep inserts with / in a conversation, with usage counts, and the tags. |
| 54 | **Notification preferences**<br><img src="docs/screenshots/manager/54-manager-settings-notifications.png" width="150"> | [`54-manager-settings-notifications.png`](docs/screenshots/manager/54-manager-settings-notifications.png) | Which alerts each employee gets, and where: in the system, on the phone, by email. |
| 55 | **Audit log**<br><img src="docs/screenshots/manager/55-manager-settings-audit.png" width="150"> | [`55-manager-settings-audit.png`](docs/screenshots/manager/55-manager-settings-audit.png) | Who changed what in the settings, and when. |
| 56 | **Account**<br><img src="docs/screenshots/manager/56-manager-account.png" width="150"> | [`56-manager-account.png`](docs/screenshots/manager/56-manager-account.png) | Profile, role, company, phone, the four themes and the role switcher. |

### Sales rep — 24 frames

The working screens: today’s work, conversations, leads and units. The dashboard, the reports and the settings are closed to this role.

| # | Screen | File | What it shows |
|---|---|---|---|
| 1 | **Sign in**<br><img src="docs/screenshots/sales/01-sales-login.png" width="150"> | [`01-sales-login.png`](docs/screenshots/sales/01-sales-login.png) | Email and password, or a demo role, on the way into the workspace. |
| 2 | **Today’s work**<br><img src="docs/screenshots/sales/02-sales-today-work.png" width="150"> | [`02-sales-today-work.png`](docs/screenshots/sales/02-sales-today-work.png) | The rep's day: the calls, follow-ups, viewings and messages due now. |
| 3 | **Bottom tabs, sales**<br><img src="docs/screenshots/sales/03-sales-nav-sales.png" width="150"> | [`03-sales-nav-sales.png`](docs/screenshots/sales/03-sales-nav-sales.png) | Four tabs: conversations, leads, agenda, profile. |
| 4 | **Not allowed**<br><img src="docs/screenshots/sales/04-sales-not-allowed.png" width="150"> | [`04-sales-not-allowed.png`](docs/screenshots/sales/04-sales-not-allowed.png) | What a role sees when it opens a screen outside its permissions. |
| 5 | **Today’s work, burgundy theme**<br><img src="docs/screenshots/sales/05-sales-theme-burgundy.png" width="150"> | [`05-sales-theme-burgundy.png`](docs/screenshots/sales/05-sales-theme-burgundy.png) | The default theme. |
| 6 | **Today’s work, graphite theme**<br><img src="docs/screenshots/sales/06-sales-theme-graphite.png" width="150"> | [`06-sales-theme-graphite.png`](docs/screenshots/sales/06-sales-theme-graphite.png) | The dark theme. |
| 7 | **Today’s work, sky theme**<br><img src="docs/screenshots/sales/07-sales-theme-sky.png" width="150"> | [`07-sales-theme-sky.png`](docs/screenshots/sales/07-sales-theme-sky.png) | The blue theme. |
| 8 | **Today’s work, green theme**<br><img src="docs/screenshots/sales/08-sales-theme-green.png" width="150"> | [`08-sales-theme-green.png`](docs/screenshots/sales/08-sales-theme-green.png) | The green theme. |
| 9 | **Conversations**<br><img src="docs/screenshots/sales/09-sales-conversations.png" width="150"> | [`09-sales-conversations.png`](docs/screenshots/sales/09-sales-conversations.png) | Three panes: the thread list, the conversation, and the customer on the side. |
| 10 | **Conversation**<br><img src="docs/screenshots/sales/10-sales-chat.png" width="150"> | [`10-sales-chat.png`](docs/screenshots/sales/10-sales-chat.png) | One WhatsApp, Facebook or Instagram thread, with the stage on top and the reply box below. |
| 11 | **Change stage**<br><img src="docs/screenshots/sales/11-sales-change-stage.png" width="150"> | [`11-sales-change-stage.png`](docs/screenshots/sales/11-sales-change-stage.png) | The stage menu that opens from the chip above the conversation. |
| 12 | **Customer notes**<br><img src="docs/screenshots/sales/12-sales-customer-notes.png" width="150"> | [`12-sales-customer-notes.png`](docs/screenshots/sales/12-sales-customer-notes.png) | The notes tab beside the conversation; the team sees it, the customer does not. |
| 13 | **Customer history**<br><img src="docs/screenshots/sales/13-sales-customer-history.png" width="150"> | [`13-sales-customer-history.png`](docs/screenshots/sales/13-sales-customer-history.png) | Everything that happened with this customer since day one. |
| 14 | **Leads**<br><img src="docs/screenshots/sales/14-sales-leads.png" width="150"> | [`14-sales-leads.png`](docs/screenshots/sales/14-sales-leads.png) | Every lead in one table, with the bulk action bar when rows are selected. |
| 15 | **Lead profile**<br><img src="docs/screenshots/sales/15-sales-lead-profile.png" width="150"> | [`15-sales-lead-profile.png`](docs/screenshots/sales/15-sales-lead-profile.png) | Everything about one lead on a single page. |
| 16 | **Lead card**<br><img src="docs/screenshots/sales/16-sales-lead-card.png" width="150"> | [`16-sales-lead-card.png`](docs/screenshots/sales/16-sales-lead-card.png) | The short card the rep shares with the customer. |
| 17 | **Pipeline board**<br><img src="docs/screenshots/sales/17-sales-pipeline.png" width="150"> | [`17-sales-pipeline.png`](docs/screenshots/sales/17-sales-pipeline.png) | Leads as cards in stage columns, with each column’s count and value. |
| 18 | **Agenda**<br><img src="docs/screenshots/sales/18-sales-agenda.png" width="150"> | [`18-sales-agenda.png`](docs/screenshots/sales/18-sales-agenda.png) | The week’s viewings, meetings and calls, each type in its own colour. |
| 19 | **New appointment**<br><img src="docs/screenshots/sales/19-sales-add-appointment.png" width="150"> | [`19-sales-add-appointment.png`](docs/screenshots/sales/19-sales-add-appointment.png) | The form behind the + button: type, customer, time, place. |
| 20 | **Book a viewing**<br><img src="docs/screenshots/sales/20-sales-book-appointment.png" width="150"> | [`20-sales-book-appointment.png`](docs/screenshots/sales/20-sales-book-appointment.png) | Book a viewing or a meeting for the customer without leaving the conversation. |
| 21 | **Projects**<br><img src="docs/screenshots/sales/21-sales-projects.png" width="150"> | [`21-sales-projects.png`](docs/screenshots/sales/21-sales-projects.png) | Every project the company sells. |
| 22 | **Units**<br><img src="docs/screenshots/sales/22-sales-units.png" width="150"> | [`22-sales-units.png`](docs/screenshots/sales/22-sales-units.png) | One project’s units in a table, filtered by status. |
| 23 | **Unit match**<br><img src="docs/screenshots/sales/23-sales-unit-match.png" width="150"> | [`23-sales-unit-match.png`](docs/screenshots/sales/23-sales-unit-match.png) | Pick a customer and the system ranks the available units that fit. |
| 24 | **Account**<br><img src="docs/screenshots/sales/24-sales-account.png" width="150"> | [`24-sales-account.png`](docs/screenshots/sales/24-sales-account.png) | Profile, role, company, phone, the four themes and the role switcher. |

### Assistant — 16 frames

Reads and replies. No stage change, no appointment, no reports, no settings.

| # | Screen | File | What it shows |
|---|---|---|---|
| 1 | **Sign in**<br><img src="docs/screenshots/assistant/01-assistant-login.png" width="150"> | [`01-assistant-login.png`](docs/screenshots/assistant/01-assistant-login.png) | Email and password, or a demo role, on the way into the workspace. |
| 2 | **Today’s work**<br><img src="docs/screenshots/assistant/02-assistant-today-work.png" width="150"> | [`02-assistant-today-work.png`](docs/screenshots/assistant/02-assistant-today-work.png) | The rep's day: the calls, follow-ups, viewings and messages due now. |
| 3 | **Bottom tabs, assistant**<br><img src="docs/screenshots/assistant/03-assistant-nav-assistant.png" width="150"> | [`03-assistant-nav-assistant.png`](docs/screenshots/assistant/03-assistant-nav-assistant.png) | The same four tabs; the assistant reads and replies only. |
| 4 | **Conversations**<br><img src="docs/screenshots/assistant/04-assistant-conversations.png" width="150"> | [`04-assistant-conversations.png`](docs/screenshots/assistant/04-assistant-conversations.png) | Three panes: the thread list, the conversation, and the customer on the side. |
| 5 | **Conversation**<br><img src="docs/screenshots/assistant/05-assistant-chat.png" width="150"> | [`05-assistant-chat.png`](docs/screenshots/assistant/05-assistant-chat.png) | One WhatsApp, Facebook or Instagram thread, with the stage on top and the reply box below. |
| 6 | **Customer notes**<br><img src="docs/screenshots/assistant/06-assistant-customer-notes.png" width="150"> | [`06-assistant-customer-notes.png`](docs/screenshots/assistant/06-assistant-customer-notes.png) | The notes tab beside the conversation; the team sees it, the customer does not. |
| 7 | **Customer history**<br><img src="docs/screenshots/assistant/07-assistant-customer-history.png" width="150"> | [`07-assistant-customer-history.png`](docs/screenshots/assistant/07-assistant-customer-history.png) | Everything that happened with this customer since day one. |
| 8 | **Leads**<br><img src="docs/screenshots/assistant/08-assistant-leads.png" width="150"> | [`08-assistant-leads.png`](docs/screenshots/assistant/08-assistant-leads.png) | Every lead in one table, with the bulk action bar when rows are selected. |
| 9 | **Lead profile**<br><img src="docs/screenshots/assistant/09-assistant-lead-profile.png" width="150"> | [`09-assistant-lead-profile.png`](docs/screenshots/assistant/09-assistant-lead-profile.png) | Everything about one lead on a single page. |
| 10 | **Lead card**<br><img src="docs/screenshots/assistant/10-assistant-lead-card.png" width="150"> | [`10-assistant-lead-card.png`](docs/screenshots/assistant/10-assistant-lead-card.png) | The short card the rep shares with the customer. |
| 11 | **Pipeline board**<br><img src="docs/screenshots/assistant/11-assistant-pipeline.png" width="150"> | [`11-assistant-pipeline.png`](docs/screenshots/assistant/11-assistant-pipeline.png) | Leads as cards in stage columns, with each column’s count and value. |
| 12 | **Agenda**<br><img src="docs/screenshots/assistant/12-assistant-agenda.png" width="150"> | [`12-assistant-agenda.png`](docs/screenshots/assistant/12-assistant-agenda.png) | The week’s viewings, meetings and calls, each type in its own colour. |
| 13 | **Projects**<br><img src="docs/screenshots/assistant/13-assistant-projects.png" width="150"> | [`13-assistant-projects.png`](docs/screenshots/assistant/13-assistant-projects.png) | Every project the company sells. |
| 14 | **Units**<br><img src="docs/screenshots/assistant/14-assistant-units.png" width="150"> | [`14-assistant-units.png`](docs/screenshots/assistant/14-assistant-units.png) | One project’s units in a table, filtered by status. |
| 15 | **Unit match**<br><img src="docs/screenshots/assistant/15-assistant-unit-match.png" width="150"> | [`15-assistant-unit-match.png`](docs/screenshots/assistant/15-assistant-unit-match.png) | Pick a customer and the system ranks the available units that fit. |
| 16 | **Account**<br><img src="docs/screenshots/assistant/16-assistant-account.png" width="150"> | [`16-assistant-account.png`](docs/screenshots/assistant/16-assistant-account.png) | Profile, role, company, phone, the four themes and the role switcher. |

### Platform owner — 8 frames

The console the product owner uses to run the companies, the plans and the signups. Nothing inside a company.

| # | Screen | File | What it shows |
|---|---|---|---|
| 1 | **Sign in**<br><img src="docs/screenshots/system/01-system-login.png" width="150"> | [`01-system-login.png`](docs/screenshots/system/01-system-login.png) | Email and password, or a demo role, on the way into the workspace. |
| 2 | **Companies**<br><img src="docs/screenshots/system/02-system-console-companies.png" width="150"> | [`02-system-console-companies.png`](docs/screenshots/system/02-system-console-companies.png) | The platform owner’s list of subscribed companies with plan, users, numbers and state. |
| 3 | **Plans**<br><img src="docs/screenshots/system/03-system-console-plans.png" width="150"> | [`03-system-console-plans.png`](docs/screenshots/system/03-system-console-plans.png) | The plans the platform sells and what each one includes. |
| 4 | **Signups**<br><img src="docs/screenshots/system/04-system-console-signups.png" width="150"> | [`04-system-console-signups.png`](docs/screenshots/system/04-system-console-signups.png) | New companies from the signup page to payment, and the step where they stop. |
| 5 | **Web console: overview**<br><img src="docs/screenshots/system/05-system-web-console-overview.png" width="420"> | [`05-system-web-console-overview.png`](docs/screenshots/system/05-system-web-console-overview.png) | Mockup of the platform dashboard at 1440x900. Pending review. |
| 6 | **Web console: companies**<br><img src="docs/screenshots/system/06-system-web-console-companies.png" width="420"> | [`06-system-web-console-companies.png`](docs/screenshots/system/06-system-web-console-companies.png) | Mockup of the company table at 1440x900. Pending review. |
| 7 | **Web console: plans**<br><img src="docs/screenshots/system/07-system-web-console-plans.png" width="420"> | [`07-system-web-console-plans.png`](docs/screenshots/system/07-system-web-console-plans.png) | Mockup of the plan editor at 1440x900. Pending review. |
| 8 | **Account**<br><img src="docs/screenshots/system/08-system-account.png" width="150"> | [`08-system-account.png`](docs/screenshots/system/08-system-account.png) | Profile, role, company, phone, the four themes and the role switcher. |

## Demo accounts

Five accounts ship in the app. One password for all of them: `sakna123`.

| Email | Role | Company | Lands on |
|---|---|---|---|
| `owner@company.com` | Company owner | سكنا للتطوير العقاري | Dashboard |
| `manager@company.com` | Team manager | سكنا للتطوير العقاري | Dashboard |
| `sales@company.com` | Sales rep | سكنا للتطوير العقاري | Today’s work |
| `assistant@company.com` | Assistant | سكنا للتطوير العقاري | Today’s work |
| `system@instinct.com` | Platform owner | سكنا | Console: companies |

To move between accounts, open **حسابي** (account) and use the role switcher at the bottom, or restart the app: the session is held in memory, so the app opens on the sign-in screen again.

## Running it

```bash
flutter pub get          # dependencies
flutter run              # a device or an emulator, Android or iOS
flutter test             # 120 tests, including the golden suite
```

- `flutter test --update-goldens` re-renders `test/goldens/` after a UI change. The frames in `docs/screenshots/` are copies of those renders.
- `python3 tool/check_readme_screenshots.py` checks that every image path in this README exists, that every file under `docs/screenshots/` is listed here, and that the sizes are the expected ones.

## Project structure

```
lib/
  core/                 theme tokens, strings, navigation and the permission gate, shared widgets
  features/
    auth/               roles, permissions, session, sign-in, landing per role
    onboarding/         the setup steps
    home/ today/        dashboard and the rep’s day
    conversations/ leads/ pipeline/ agenda/ projects/ staff/
    broadcast/ ai/ automation/ reports/ settings/
    console/            the platform owner’s console
    console_web/        the web console mockups
    account/            profile, themes, role switcher
test/                   widget, geometry, permission and golden tests
  goldens/              one render per screen, the source of docs/screenshots
docs/
  screenshots/          the frames in this README, one folder per role
  PERMISSIONS_MATRIX.md the role and permission table, and what the server must enforce
  erd.md                the data model
design/mobile/          the approved design frames the build started from
tool/                   design-token export, the screenshot checker
web/design-tokens/      CSS variables and JSON for the web console
```

## Known gaps

- **No backend.** Every screen runs on in-memory demo data. The data model and the server rules are written down in `docs/erd.md` and `docs/PERMISSIONS_MATRIX.md`, not implemented.
- **Demo data is not filtered by role.** Permissions decide which screens open, not which rows a person sees: a rep opens the lead table and finds the whole company’s leads. Team and owner scoping is a recorded gap in the permission matrix.
- **No sign-out.** The session lives in memory, so restarting the app is the way back to the sign-in screen.
- **The console has no navigation between its three screens,** and the side menu is designed but not wired to a screen.
- **The web console is mockups only,** pending review; it is meant to become a Next.js app in this repository, on the shared tokens in `web/design-tokens/`.
- **Plan prices and limits are not set.** The plan cards carry sample limits only.
- **The `leadsImport` permission exists but no screen uses it:** the import screen is guarded by the lead-edit permission.

## Design reference

The frames the build started from, kept for comparison. The screens above are the built app.

<details>
<summary>22 approved design frames</summary>

| # | Frame | File |
|---|---|---|
| 1 | <img src="design/mobile/01-register.png" width="110"> | [`design/mobile/01-register.png`](design/mobile/01-register.png) |
| 2 | <img src="design/mobile/02-company.png" width="110"> | [`design/mobile/02-company.png`](design/mobile/02-company.png) |
| 3 | <img src="design/mobile/03-industry.png" width="110"> | [`design/mobile/03-industry.png`](design/mobile/03-industry.png) |
| 4 | <img src="design/mobile/04-whatsapp.png" width="110"> | [`design/mobile/04-whatsapp.png`](design/mobile/04-whatsapp.png) |
| 5 | <img src="design/mobile/05-team.png" width="110"> | [`design/mobile/05-team.png`](design/mobile/05-team.png) |
| 6 | <img src="design/mobile/06-goals.png" width="110"> | [`design/mobile/06-goals.png`](design/mobile/06-goals.png) |
| 7 | <img src="design/mobile/07-assignment.png" width="110"> | [`design/mobile/07-assignment.png`](design/mobile/07-assignment.png) |
| 8 | <img src="design/mobile/08-ready.png" width="110"> | [`design/mobile/08-ready.png`](design/mobile/08-ready.png) |
| 9 | <img src="design/mobile/09-login.png" width="110"> | [`design/mobile/09-login.png`](design/mobile/09-login.png) |
| 10 | <img src="design/mobile/10-home.png" width="110"> | [`design/mobile/10-home.png`](design/mobile/10-home.png) |
| 11 | <img src="design/mobile/11-leads.png" width="110"> | [`design/mobile/11-leads.png`](design/mobile/11-leads.png) |
| 12 | <img src="design/mobile/12-lead.png" width="110"> | [`design/mobile/12-lead.png`](design/mobile/12-lead.png) |
| 13 | <img src="design/mobile/13-call-result.png" width="110"> | [`design/mobile/13-call-result.png`](design/mobile/13-call-result.png) |
| 14 | <img src="design/mobile/14-matches.png" width="110"> | [`design/mobile/14-matches.png`](design/mobile/14-matches.png) |
| 15 | <img src="design/mobile/15-agenda.png" width="110"> | [`design/mobile/15-agenda.png`](design/mobile/15-agenda.png) |
| 16 | <img src="design/mobile/16-reports.png" width="110"> | [`design/mobile/16-reports.png`](design/mobile/16-reports.png) |
| 17 | <img src="design/mobile/17-notifications.png" width="110"> | [`design/mobile/17-notifications.png`](design/mobile/17-notifications.png) |
| 18 | <img src="design/mobile/18-account.png" width="110"> | [`design/mobile/18-account.png`](design/mobile/18-account.png) |
| 19 | <img src="design/mobile/conversations/01-conversations.png" width="110"> | [`design/mobile/conversations/01-conversations.png`](design/mobile/conversations/01-conversations.png) |
| 20 | <img src="design/mobile/conversations/02-chat.png" width="110"> | [`design/mobile/conversations/02-chat.png`](design/mobile/conversations/02-chat.png) |
| 21 | <img src="design/mobile/conversations/03-change-stage.png" width="110"> | [`design/mobile/conversations/03-change-stage.png`](design/mobile/conversations/03-change-stage.png) |
| 22 | <img src="design/mobile/conversations/04-assign.png" width="110"> | [`design/mobile/conversations/04-assign.png`](design/mobile/conversations/04-assign.png) |

</details>
