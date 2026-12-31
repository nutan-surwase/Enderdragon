# CivicResolve: Intelligent Grievance Redressal

**Team Andaa | HackFusion 4.0**

CivicResolve is a web platform for filing, routing and tracking citizen grievances. It supports English, Hindi and Marathi, sends sensitive cases to human review, and keeps an audit trail of actions.

> **Note:** This is a hackathon prototype with demo authentication and synthetic data. It is not production ready.

## Features

### Citizen
- Registration and login with email OTP
- Complaint submission by text or voice, with confirmation before a ticket is created
- Optional device location and anonymous submission
- Tracking, resolution confirmation and dispute/reopen
- Offline drafts for poor connectivity
- Central AI workspace for guided intake

### Department Officer
- Dashboard limited to the officer's department (and taluka for managed accounts)
- Case review, status updates and before/after field evidence
- Linked tasks across departments

### Supervisor
- District-wide oversight and officer account creation
- CSV dataset uploads and live policy activation (V2 → V3 → V4)
- Escalations, SLA alerts, workload forecasts and recurrence hotspot map
- AI trace viewer

## How It Works

1. **Intake:** extracts category, location, urgency and missing details.
2. **Confirmation:** the citizen checks the details before submitting.
3. **Retrieval:** finds similar historical cases (RAG).
4. **Policy check:** applies the category master rules.
5. **Decision:** auto-resolve, route to a department, or send to human review.
6. **Follow-up:** duplicate grouping, officer assignment, SLA monitoring and notifications.
7. **Audit:** records actions and agent traces.

Escalation path: **Duty Officer → Supervisor → Human Intervention**

![Architecture Diagram](02_Documentation/Architecture_Diagram.png)

## Tech Stack

| Layer | Technology |
|---|---|
| Frontend | HTML, CSS, JavaScript |
| Backend | Python, FastAPI |
| Database | SQLite (PostgreSQL migration foundation with SQLAlchemy and Alembic) |
| AI (optional) | Google Gemini, with a local rule-based fallback |
| Notifications (optional) | Brevo email, Twilio WhatsApp, webhooks |
| Observability (optional) | Langfuse and local agent traces |

## Project Structure

```text
01_Source_Code/
├── Backend/          # FastAPI app, agent logic, data, tests, migrations
├── Frontend/         # Web interface
├── Database/         # Schema export
└── Other_Files/
02_Documentation/     # Docs, architecture diagram, patch history
05_Presentation/      # Project presentation
06_Setup_Instructions/
```

## Getting Started

**Requirements:** Python 3.10+ and a modern browser.

### 1. Backend

```bash
cd 01_Source_Code/Backend
python -m venv .venv

# Windows PowerShell
.venv\Scripts\Activate.ps1
# macOS / Linux
source .venv/bin/activate

pip install -r requirements.txt
cp .env.example .env
uvicorn main:app --reload
```

API docs: http://127.0.0.1:8000/docs

### 2. Frontend

Open a second terminal:

```bash
cd 01_Source_Code/Frontend
python -m http.server 5500
```

Open http://127.0.0.1:5500

> **Local AI intake:** `Frontend/agent.js` points to the deployed Render backend. To use your local backend, change `BASE` to `http://127.0.0.1:8000/api/agent`.

## Environment Variables

Set these in `01_Source_Code/Backend/.env`. Never commit real keys.

| Variable | Purpose |
|---|---|
| `CIVICRESOLVE_DEMO_LOGIN_ENABLED` | `1` enables Quick Demo Login (local demo only) |
| `GEMINI_API_KEY` | AI intake, transcription and embeddings |
| `BREVO_API_KEY`, `BREVO_SENDER_EMAIL` | Email OTP and status emails |
| `CIVICRESOLVE_OTP_PEPPER` | Long random secret for OTP hashing |
| `TWILIO_*` | WhatsApp notifications |
| `LANGFUSE_HOST`, `LANGFUSE_PUBLIC_KEY`, `LANGFUSE_SECRET_KEY` | Tracing |
| `WEBHOOK_URL` | Department webhook testing |
| `CIVICRESOLVE_CORS_ORIGINS` | Allowed frontend origins |
| `SESSION_REDIS_URL` | Shared session storage |

## Demo Login

For a local demo, set `CIVICRESOLVE_DEMO_LOGIN_ENABLED=1`, choose a role and click **Quick Demo Login**. Disable this in any public deployment.

## Demo Scenarios

1. **Routine:** "Water supply stopped in Ward 5 for three days, 40 families affected." Eligible cases are handled according to policy.
2. **Sensitive:** a harassment or threat complaint goes to human review and cannot be auto-closed.
3. **Duplicate:** submit a similar water complaint for the same location. It is grouped and keeps its own reference number.

## Main API Endpoints

| Method | Endpoint |
|---|---|
| POST | `/api/auth/login`, `/api/auth/logout` |
| GET | `/api/auth/me`, `/api/health`, `/api/dashboard`, `/api/categories` |
| POST | `/api/grievances` |
| GET | `/api/grievances/{id}`, `/api/grievances/{id}/trace` |
| POST | `/api/grievances/{id}/status`, `/api/grievances/{id}/dispute` |
| POST | `/api/agent/analyze`, `/api/agent/submit`, `/api/agent/transcribe` |
| GET | `/api/agent/observability/summary` |

## Testing

```bash
cd 01_Source_Code/Backend
pip install -r requirements-dev.txt
python -m pytest
```

## Data and Models

- Sample data includes 20 departments, 16 talukas and 800 synthetic historical cases.
- Policy versions V2 to V4 are synthetic datasets with 28 departments.
- SLA model on synthetic holdout data: accuracy 0.620, ROC-AUC 0.625, Brier score 0.225.

## Limitations

- Demo authentication, not production identity management
- Departments, contacts and SLA values are not official government data
- Without Gemini, the system uses rules and hashed n-gram vectors, which limits Marathi understanding
- Live email, WhatsApp, Langfuse and department webhook delivery are not fully verified
- The app runs on SQLite; PostgreSQL cutover is not done
- Full browser end-to-end testing is pending

## Documentation

- [AI Observability](02_Documentation/AI_OBSERVABILITY.md)
- [Twilio WhatsApp Integration](02_Documentation/TWILIO_WHATSAPP_INTEGRATION.md)
- [Patch History](02_Documentation/Patch_History/)
