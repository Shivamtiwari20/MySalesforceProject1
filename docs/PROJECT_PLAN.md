# Smart Contact Center (SCC) — Project Plan

> Salesforce par ek AI-powered CTI (Computer Telephony Integration) app.
> Goal: skills badhana + portfolio banana + freelancing ke liye ready hona.
> Budget: **₹0** — sirf free tools use honge.

**Started:** 2026-10-02
**Current Phase:** Phase 1 — Basics

---

## 1. Project kya hai (Overview)

Ek agent Salesforce ke andar hi calls handle kar sake:

- Contact/Lead ke record se **ek click mein call** kare
- Incoming call aaye to caller ka **record apne aap khul jaye** (screen pop)
- Har call ka **log automatic** bane (duration, status, notes, disposition)
- Agent ka **live status** dikhe (Available / On Call / Away)
- Missed call par **auto callback task + SMS**
- Supervisor ko **live dashboard** dikhe
- **AI** se call ka summary, sentiment aur next action nikle

Telephony do mode mein chalegi:

| Mode | Kab use hoga | Cost |
|---|---|---|
| **Mock Mode** (default) | Development + demo — fake calls generate hoti hain | Free |
| **Twilio Mode** (optional, baad mein) | Asli calls/SMS | Twilio free trial |

---

## 2. Free Tools

| Tool | Use |
|---|---|
| Salesforce Developer Edition (Agentforce-enabled) | Main org |
| VS Code + Salesforce CLI | Coding + deploy |
| Git + GitHub | Code save + portfolio |
| Trailhead | Seekhna |
| Twilio trial (optional) | Real calls/SMS |

---

## 3. Architecture

```
            ┌───────────────────────────┐
            │      LWC Components        │
            │ softphone, clickToCall,    │
            │ callSimulator, dashboard   │
            └─────────────┬─────────────┘
                          │ @AuraEnabled
            ┌─────────────▼─────────────┐
            │   CallController (Apex)    │
            └─────────────┬─────────────┘
                          │
            ┌─────────────▼─────────────┐
            │   CallService (logic)      │──► Call_Log__c, Task
            └─────────────┬─────────────┘
                          │ uses
            ┌─────────────▼─────────────┐
            │ TelephonyProvider (interface)
            ├──────────────┬────────────┤
            │ MockProvider │ TwilioProvider
            └──────────────┴────────────┘
                          │
          Call_Event__e (Platform Event) ──► sab LWC live update
```

**Key idea — Adapter pattern:** Code sirf `TelephonyProvider` interface se baat karta hai.
Kaunsa provider chalega ye Custom Metadata (`Telephony_Setting__mdt`) decide karega.
Isliye Mock se Twilio par switch karna = sirf ek setting change.

---

## 4. Data Model

### `Call_Log__c` (har call ka record)
| Field | Type | Notes |
|---|---|---|
| Phone_Number__c | Phone | |
| Direction__c | Picklist | Inbound, Outbound |
| Status__c | Picklist | Ringing, Connected, Completed, Missed, Failed |
| Start_Time__c | DateTime | |
| End_Time__c | DateTime | |
| Duration_Seconds__c | Number | |
| Contact__c | Lookup(Contact) | |
| Lead__c | Lookup(Lead) | |
| Account__c | Lookup(Account) | |
| Agent__c | Lookup(User) | |
| Disposition__c | Picklist | Interested, Not Interested, Callback, Wrong Number, Resolved |
| Notes__c | Long Text | |
| Transcript__c | Long Text | |
| AI_Summary__c | Long Text | Phase 4 |
| Sentiment__c | Picklist | Positive, Neutral, Negative — Phase 4 |
| Provider__c | Picklist | Mock, Twilio |
| External_Call_Id__c | Text (Unique, External ID) | Twilio Call SID |
| Recording_URL__c | URL | |

### `Agent_Status__c`
| Field | Type |
|---|---|
| Agent__c | Lookup(User) |
| Status__c | Picklist: Available, On Call, Away, Offline |
| Last_Changed__c | DateTime |

### `Call_Event__e` (Platform Event)
| Field | Type |
|---|---|
| Event_Type__c | Text — Incoming, Connected, Ended, AgentStatus |
| Phone_Number__c | Text |
| Call_Log_Id__c | Text |
| Agent_Id__c | Text |

### `Telephony_Setting__mdt` (Custom Metadata)
| Field | Type |
|---|---|
| Active_Provider__c | Text — Mock / Twilio |
| Default_Country_Code__c | Text — +91 |
| Enable_Missed_Call_SMS__c | Checkbox |

---

## 5. Components List

### LWC
| Component | Kaam |
|---|---|
| `clickToCall` | Record page par call button |
| `softphone` | Utility bar dialer (dial, mute, hold, end, disposition) |
| `callSimulator` | Fake incoming call generate karna (Mock mode) |
| `agentStatus` | Agent apna status change kare |
| `callHistory` | Record par us customer ki saari calls |
| `supervisorDashboard` | Live calls, agents status, stats |

### Apex
| Class | Kaam |
|---|---|
| `TelephonyProvider` | Interface — `makeCall`, `endCall`, `sendSms` |
| `MockTelephonyProvider` | Fake implementation |
| `TwilioTelephonyProvider` | Twilio REST API callouts |
| `TelephonyProviderFactory` | Setting padh kar sahi provider deta hai |
| `CallService` | Call start/end, log create/update |
| `CallerLookupService` | Phone number se Contact/Lead/Account dhundhna (SOSL) |
| `CallController` | LWC ke liye `@AuraEnabled` methods |
| `CallEventPublisher` | Platform Events publish karna |
| `MissedCallHandler` | Queueable — missed call par Task + SMS |
| `TwilioWebhookResource` | `@RestResource` — Twilio ke callbacks |
| `CallSummaryService` | AI summary + sentiment |
| `CallLogTriggerHandler` | Trigger logic (duration calc etc.) |
| `TestDataFactory` + `*Test` | Test classes |

---

## 6. Phases & Tasks

> Tick karte jao: `- [ ]` ko `- [x]` bana do jab kaam ho jaye.

### Phase 0 — Setup
- [x] Free Developer Edition org banana (Agentforce-enabled)
- [x] VS Code se org connect karna (`sf org login web --alias scc-dev --set-default`)
- [ ] GitHub par repo banana aur code push karna
- [ ] Ye plan file padh lena 🙂

### Phase 1 — Basics (2–3 hafte)
**Seekhoge:** Data modeling, Apex basics, LWC basics, Flows
- [x] `Call_Log__c` object + fields (+ tab + `SCC_User` permission set)
- [x] `Agent_Status__c` object (+ tab)
- [x] `CallService` — call log create/update
- [x] `CallerLookupService` — phone se record dhundhna
- [x] `CallController` — LWC ke liye JSON → Map → wrapper
- [x] `clickToCall` LWC (Contact/Lead page par)
- [ ] `callHistory` LWC
- [x] Disposition + notes save karna
- [x] Test classes (75%+ coverage)

### Phase 2 — Telephony Layer (3–4 hafte)
**Seekhoge:** Interfaces, design patterns, Custom Metadata, callouts, Named Credentials, REST
- [ ] `TelephonyProvider` interface + `MockTelephonyProvider`
- [ ] `Telephony_Setting__mdt` + factory
- [ ] `softphone` LWC (utility bar)
- [ ] `callSimulator` LWC — incoming call → screen pop
- [ ] (Optional) Twilio trial + Named Credential
- [ ] (Optional) `TwilioTelephonyProvider`
- [ ] (Optional) `TwilioWebhookResource` + Salesforce Site

### Phase 3 — Real-time (2–3 hafte)
**Seekhoge:** Platform Events, empApi, async Apex, Reports/Dashboards
- [ ] `Call_Event__e` platform event
- [ ] LWCs ko live update (`lightning/empApi`)
- [ ] `agentStatus` LWC
- [ ] `MissedCallHandler` (Queueable) — Task + SMS
- [ ] Scheduled job — daily missed call summary
- [ ] `supervisorDashboard` LWC + standard Reports/Dashboard

### Phase 4 — AI Layer (2–3 hafte)
**Seekhoge:** Agentforce, Prompt Builder, AI integration
- [ ] Sample transcripts tayar karna
- [ ] Prompt template — call summary
- [ ] `CallSummaryService` — summary + sentiment save
- [ ] Agentforce agent — "is customer ki pichhli calls ka summary do"

### Phase 5 — Professional Finish (1–2 hafte)
**Seekhoge:** Testing, packaging, documentation
- [ ] Jest tests for LWCs
- [ ] Code cleanup + ESLint/Prettier pass
- [ ] README with screenshots
- [ ] Unlocked package banana
- [ ] 3–5 min demo video
- [ ] LinkedIn post + Upwork profile update

---

## 7. Project Walkthrough — Step by Step

### Architecture
```
clickToCall (LWC)        → User Call button dabata hai
      ↓ JSON
CallController           → JSON ko wrapper mein badalta hai
      ↓ wrapper
CallService              → Call log banata / update karta hai
      ↓
CallerLookupService      → Phone number se customer dhundhta hai
      ↓
Call_Log__c              → Har call ka record
```

### Ek call kaise chalti hai
1. Agent Contact page par **Call** dabata hai
2. Call log banta hai (Status: Ringing) aur customer se jud jaata hai
3. **End Call** → End time aur duration save
4. Disposition + Notes → **Save**

### Steps

| Step | Kya bana | Kaam |
|---|---|---|
| 1 | `Call_Log__c`, `Agent_Status__c` | Call ka record aur agent ka status save karna |
| 2 | `CallerLookupService` | Phone number se Contact / Lead / Account dhundhna (SOSL) |
| 3 | `CallService` | Call shuru, khatam aur result save karna |
| 4 | `CallController` | LWC se aaya JSON padh kar `CallService` ko dena |
| 5 | `clickToCall` LWC | Contact/Lead page par Call → End → Save |
| 6 | `callHistory` LWC *(next)* | Customer ki pichhli calls ki list |

### Rules
- UI se Apex → **JSON + Map**
- Apex se Apex → **Wrapper class**
- Har method ko **ek hi parameter**

---

## 8. Progress Log

> Har baar kaam karne ke baad ek line add karo (sabse naya upar).

| Date | Kya kiya | Next kya karna hai |
|---|---|---|
| 2026-10-03 | `CallController` (100%) + `clickToCall` LWC banaya, Contact page par lagaya, UI se pehli call (CL-000003) | `callHistory` LWC |
| 2026-10-02 | `CallService` (92%) + test, page layouts, `testCallFlow.apex` se org mein test (Contact link ✅) | `CallController` |
| 2026-10-02 | `CallerLookupService` (SOSL) + test, 100% coverage | `CallService` |
| 2026-10-02 | `Agent_Status__c` object (3 fields + tab) aur permission set update kiya | `CallerLookupService` Apex class + test |
| 2026-10-02 | `Call_Log__c` object, 18 fields, tab, `SCC_User` permission set banaye | `Agent_Status__c` object |
| 2026-10-02 | Project plan banaya | Developer org banana |

---

## 9. Learning Notes

> Jo naya seekha, ya jahan atke aur kaise solve kiya — yahan likho.
> Interview aur freelancing mein ye notes bahut kaam aayenge.

- **Field-Level Security:** Metadata se deploy kiye fields admin ko bhi dikhte nahi jab tak FLS na mile — isliye Permission Set (`SCC_User`) banaya aur assign kiya (`sf org assign permset --name SCC_User`).
- **AutoNumber Name field:** `CL-{000000}` format se har call log ka unique number apne aap banta hai.
- **relationshipName unique hona chahiye:** Ek parent object (jaise User) par do lookups ka `relationshipName` same nahi ho sakta. Isliye `Call_Log__c.Agent__c` = `Call_Logs` aur `Agent_Status__c.Agent__c` = `Agent_Statuses`.
- **Picklist default value:** `<default>true</default>` lagane se naye record mein wo value apne aap aa jaati hai (yahan `Offline`).

---

## 10. Ideas / Future Backlog

- Phone normalize ka "last 10 digits" rule configurable banana (`Telephony_Setting__mdt`) — abhi sirf India/US ke liye sahi
- Disposition options LWC mein hardcoded hain → `getPicklistValues` se org se laana
- WhatsApp integration
- SMS campaigns (bulk SMS to a list view)
- Call queue + round-robin routing
- IVR menu (Press 1 for Sales…)
- Multi-language transcripts
