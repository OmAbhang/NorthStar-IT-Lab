# Priority matrix and SLA table

**Priority = impact x urgency.**

| Impact \ Urgency | High | Medium | Low |
|---|---|---|---|
| **High** (many users or key service) | P1 | P2 | P3 |
| **Medium** (a team or key person) | P2 | P3 | P4 |
| **Low** (one user, workaround exists) | P4 | P4 | P4 |

## Definitions
- Impact: how many people or how important a service is affected.
- Urgency: how quickly the business needs it fixed.

## SLA targets (example values; be ready to defend your own choices)
| Priority | Example | First response | Target resolution |
|---|---|---|---|
| P1 | Many users cannot work (for example login service down) | 15 min | 4 hrs |
| P2 | A department or key person is blocked | 30 min | 8 hrs |
| P3 | One user affected, workaround exists | 4 hrs | 3 days |
| P4 | Minor issue or service request | 1 day | 5 days |

Measured in business hours (Mon-Fri 08:00-17:00) in GLPI's calendar.

## Why these numbers?
[FILL: your reasoning. Interviewers ask this.]

## Rules of thumb
- A single user with a broken laptop is usually P3, even if they are very upset. If their work is blocked and it is month end, urgency can justify P2.
- Never lower priority only because the issue is hard to fix.
- When unsure, ask: "How many people are affected, and what can they not do?"
