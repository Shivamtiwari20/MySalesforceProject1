# Smart Contact Center (SCC) for Salesforce

A CTI (Computer Telephony Integration) app built on the Salesforce Platform. Agents can place calls, log outcomes and see caller context without leaving Salesforce.

![Salesforce](https://img.shields.io/badge/Salesforce-00A1E0?logo=salesforce&logoColor=white)
![Apex](https://img.shields.io/badge/Apex-1798c1)
![LWC](https://img.shields.io/badge/Lightning%20Web%20Components-032D60)
![API](https://img.shields.io/badge/API-v67.0-blue)
![Status](https://img.shields.io/badge/status-in%20development-orange)

> **Status:** Phase 1 (core call logging) is complete. The telephony, real-time and AI layers are in progress. See the [Roadmap](#roadmap).

---

## Demo

**Call flow on a Contact record: Call → End Call → Disposition and notes**

| 1. Ready to call | 2. Call in progress | 3. Wrap-up |
|---|---|---|
| ![Click to Call ready](docs/images/click-to-call.png) | ![Call in progress](docs/images/in-call.png) | ![Wrap-up with disposition and notes](docs/images/wrap-up.png) |

**The resulting Call Log**: direction, status, duration, provider and the matched Contact are filled in automatically.

![Call Log record](docs/images/call-log.png)

---

## Features

### Available now
- **Click to Call**: a Lightning Web Component on Contact and Lead record pages that starts a call with one click.
- **Automatic call logging**: every call creates a `Call_Log__c` record with direction, status, start/end time and duration.
- **Caller matching**: the phone number is normalized (for example `+91 98765-43210` becomes `9876543210`) and matched to Contacts, Leads and Accounts with SOSL. The call log is then linked to those records.
- **Wrap-up flow**: after the call the agent picks a disposition (Interested, Callback, Resolved, ...) and adds notes.
- **Agent status object** for tracking Available / On Call / Away / Offline.
- **Security by default**: `with sharing` classes, `WITH USER_MODE` queries and `as user` DML.
- **Apex test classes** for every service and controller.

### Planned
- Pluggable telephony layer: a Mock provider for demos and an optional Twilio provider for real calls and SMS
- Utility-bar softphone and incoming-call simulator with screen pop
- Real-time updates with Platform Events (`Call_Event__e`)
- Missed-call automation: callback Task and SMS
- Supervisor dashboard
- AI call summary and sentiment with Agentforce

---

## Architecture

```
┌──────────────────────────────┐
│    Lightning Web Components   │
│  clickToCall (softphone,      │
│  callSimulator, dashboard...) │
└──────────────┬───────────────┘
               │ @AuraEnabled (JSON request)
┌──────────────▼───────────────┐
│     CallController (Apex)     │  parses JSON, builds a typed wrapper
└──────────────┬───────────────┘
               │ CallService.CallRequest
┌──────────────▼───────────────┐
│     CallService (Apex)        │──► Call_Log__c
└──────────────┬───────────────┘
               │
┌──────────────▼───────────────┐
│   CallerLookupService (SOSL)  │──► Contact / Lead / Account
└──────────────────────────────┘
```

**Design decisions**
- **Thin controller, service layer for logic.** `CallController` only translates the UI request and handles errors. All business rules live in `CallService`, so other Apex code (triggers, queueables, REST endpoints) can reuse them.
- **One JSON parameter from the UI, a typed wrapper between Apex classes.** Each LWC call sends a single JSON payload. Inside Apex, data moves as a `CallRequest` object. Method signatures stay stable as fields are added.
- **Adapter pattern for telephony (planned).** Code will talk to a `TelephonyProvider` interface, and a Custom Metadata setting will decide whether the Mock or Twilio implementation runs. Switching providers will need no code change.

---

## Data Model

| Object | Purpose | Key fields |
|---|---|---|
| `Call_Log__c` | One record per call | Phone Number, Direction, Status, Start/End Time, Duration, Contact/Lead/Account/Agent lookups, Disposition, Notes, Transcript, AI Summary, Sentiment, Provider, External Call Id |
| `Agent_Status__c` | Current status of each agent | Agent (User), Status, Last Changed |

The `SCC_User` permission set grants access to both objects.

---

## Project Structure

```
force-app/main/default/
├── classes/
│   ├── CallController.cls          # @AuraEnabled entry point for LWC
│   ├── CallService.cls             # Call lifecycle: start, end, disposition
│   ├── CallerLookupService.cls     # Phone number → Contact/Lead/Account
│   └── *Test.cls                   # Apex unit tests
├── lwc/clickToCall/                # Record-page call component + Jest test
├── objects/                        # Call_Log__c, Agent_Status__c
├── layouts/  tabs/  permissionsets/
docs/PROJECT_PLAN.md                # Detailed plan and progress log
```

---

## Getting Started

**Prerequisites:** [Salesforce CLI](https://developer.salesforce.com/tools/salesforcecli), a free [Developer Edition org](https://developer.salesforce.com/signup), and Node.js (for LWC tests).

```bash
# 1. Clone
git clone https://github.com/Shivamtiwari20/MySalesforceProject1.git
cd MySalesforceProject1

# 2. Authorize your org
sf org login web --alias scc-dev --set-default

# 3. Deploy the metadata
sf project deploy start --source-dir force-app

# 4. Assign the permission set
sf org assign permset --name SCC_User

# 5. Run Apex tests
sf apex run test --test-level RunLocalTests --code-coverage --result-format human --wait 10
```

Then open a Contact or Lead record in Lightning App Builder and drag the **Click to Call** component onto the page.

**LWC unit tests**

```bash
npm install
npm run test:unit
```

---

## Roadmap

- [x] **Phase 1 — Core:** data model, call service, caller lookup, Click to Call LWC, disposition, Apex tests
- [ ] **Phase 2 — Telephony layer:** provider interface, Mock provider, softphone, call simulator, optional Twilio
- [ ] **Phase 3 — Real-time:** Platform Events, agent status LWC, missed-call automation, supervisor dashboard
- [ ] **Phase 4 — AI:** call summaries, sentiment, Agentforce agent
- [ ] **Phase 5 — Polish:** unlocked package, demo video

---

## Tech Stack

Apex · Lightning Web Components · SOQL / SOSL · Custom Objects & Permission Sets · Jest · Salesforce CLI (SFDX)

## Author

**Shivam Tiwari**, Salesforce Developer (Apex, LWC, Flows). Open to freelance work.

- GitHub: [@Shivamtiwari20](https://github.com/Shivamtiwari20)
- Email: s10636790@gmail.com
<!-- - LinkedIn: add your profile link -->
<!-- - Trailhead: add your profile link -->
