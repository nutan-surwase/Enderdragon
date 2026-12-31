# Environment Configuration

Copy `01_Source_Code/Backend/.env.example` to `.env` in the same folder, then start with `uvicorn main:app --env-file .env` (the code does not load `.env` by itself).

| Variable | Purpose |
|---|---|
| CIVICRESOLVE_DEMO_LOGIN_ENABLED | 1 for Quick Demo Login (local demo only) |
| GEMINI_API_KEY | Optional AI features |
| BREVO_API_KEY, BREVO_SENDER_EMAIL | Email OTP and notifications |
| TWILIO_* | Optional WhatsApp |
| LANGFUSE_* | Optional tracing |
| CIVICRESOLVE_CORS_ORIGINS | Allowed browser origins |

Never submit a `.env` file containing real keys.

## Where to add keys

Type real values in `01_Source_Code/Backend/.env`, not in this file. Settings used:

```
CIVICRESOLVE_DEMO_LOGIN_ENABLED=1
GEMINI_API_KEY=
BREVO_API_KEY=
BREVO_SENDER_EMAIL=
LANGFUSE_PUBLIC_KEY=
LANGFUSE_SECRET_KEY=
TWILIO_ACCOUNT_SID=
TWILIO_API_KEY_SID=
TWILIO_API_KEY_SECRET=
TWILIO_WHATSAPP_ENABLED=false
```

Fill only the features you use, then restart the backend.
