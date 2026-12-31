CREATE TABLE grievances(
            id TEXT PRIMARY KEY, name TEXT, language TEXT, category_id TEXT, category TEXT,
            description TEXT, location TEXT, urgency TEXT, status TEXT, department TEXT,
            sensitive INTEGER, duplicate_group TEXT, created_at TEXT, due_at TEXT,
            confidence REAL, resolution TEXT, disputed INTEGER DEFAULT 0,
            assigned_to TEXT, latitude REAL, longitude REAL);
CREATE TABLE audit(
            id INTEGER PRIMARY KEY AUTOINCREMENT, grievance_id TEXT, actor TEXT, model TEXT,
            confidence REAL, timestamp TEXT, action TEXT, reasoning TEXT);
CREATE TABLE geocode_cache(
            cache_key TEXT PRIMARY KEY, response_json TEXT NOT NULL, cached_at TEXT NOT NULL);
CREATE TABLE managed_officers(
            officer_id TEXT PRIMARY KEY, department TEXT NOT NULL, display_name TEXT NOT NULL,
            availability TEXT NOT NULL DEFAULT 'AVAILABLE', max_open_cases INTEGER NOT NULL DEFAULT 20,
            is_demo INTEGER NOT NULL DEFAULT 1, verification_status TEXT NOT NULL DEFAULT 'DEMO', verification_reference TEXT DEFAULT '', created_at TEXT NOT NULL, updated_at TEXT NOT NULL, department_id TEXT DEFAULT '', taluka_id TEXT DEFAULT '', taluka_name TEXT DEFAULT '', password_hash TEXT DEFAULT '', must_change_password INTEGER NOT NULL DEFAULT 1);
CREATE TABLE auth_sessions(
            token_hash TEXT PRIMARY KEY, session_json TEXT NOT NULL,
            expires_at REAL NOT NULL, created_at REAL NOT NULL,
            last_seen_at REAL NOT NULL);
CREATE TABLE grievance_extra_requests(
            id TEXT PRIMARY KEY, grievance_id TEXT NOT NULL, question TEXT NOT NULL,
            status TEXT NOT NULL DEFAULT 'pending', answer TEXT DEFAULT '', token_hash TEXT NOT NULL UNIQUE,
            requested_by TEXT NOT NULL, created_at TEXT NOT NULL, answered_at TEXT DEFAULT '');
CREATE TABLE grievance_change_log(
            id INTEGER PRIMARY KEY AUTOINCREMENT, grievance_id TEXT NOT NULL, actor TEXT NOT NULL,
            change_type TEXT NOT NULL, old_value TEXT, new_value TEXT, created_at TEXT NOT NULL);
CREATE INDEX idx_extra_request_grievance ON grievance_extra_requests(grievance_id,created_at);
CREATE INDEX idx_auth_sessions_expiry ON auth_sessions(expires_at);
CREATE TABLE citizen_users(
            id INTEGER PRIMARY KEY AUTOINCREMENT, full_name TEXT NOT NULL, email TEXT NOT NULL UNIQUE,
            phone TEXT NOT NULL UNIQUE, email_verified INTEGER DEFAULT 1, phone_verified INTEGER DEFAULT 0,
            created_at TEXT NOT NULL);
CREATE TABLE citizen_pending_registration(
            email TEXT NOT NULL, phone TEXT NOT NULL, full_name TEXT NOT NULL, created_at TEXT NOT NULL,
            PRIMARY KEY(email,phone));
CREATE TABLE supervisor_users(
            id INTEGER PRIMARY KEY AUTOINCREMENT, full_name TEXT NOT NULL,
            email TEXT NOT NULL UNIQUE, email_verified INTEGER NOT NULL DEFAULT 1,
            created_at TEXT NOT NULL);
CREATE TABLE supervisor_pending_registration(
            email TEXT PRIMARY KEY, full_name TEXT NOT NULL, created_at TEXT NOT NULL);
CREATE TABLE citizen_otps(
            id INTEGER PRIMARY KEY AUTOINCREMENT, email TEXT NOT NULL, phone TEXT NOT NULL,
            otp_hash TEXT NOT NULL, purpose TEXT NOT NULL, expires_at REAL NOT NULL,
            attempts INTEGER DEFAULT 0, created_at REAL NOT NULL);
CREATE TABLE citizen_grievance_links(
            grievance_id TEXT PRIMARY KEY, citizen_id INTEGER NOT NULL);
CREATE TABLE grievance_idempotency(
            scope TEXT NOT NULL, idempotency_key TEXT NOT NULL, payload_hash TEXT NOT NULL,
            response_json TEXT, created_at TEXT NOT NULL, grievance_id TEXT,
            PRIMARY KEY(scope,idempotency_key));
CREATE TABLE citizen_status_seen(
            grievance_id TEXT PRIMARY KEY, last_status TEXT NOT NULL, updated_at TEXT NOT NULL);
CREATE TABLE citizen_notifications(
            id INTEGER PRIMARY KEY AUTOINCREMENT, citizen_id INTEGER NOT NULL, grievance_id TEXT NOT NULL,
            message TEXT NOT NULL, created_at TEXT NOT NULL, is_read INTEGER DEFAULT 0);
CREATE TABLE notification_outbox(
            id INTEGER PRIMARY KEY AUTOINCREMENT, event_key TEXT NOT NULL UNIQUE, grievance_id TEXT NOT NULL,
            citizen_id INTEGER NOT NULL, channel TEXT NOT NULL, recipient TEXT NOT NULL, recipient_name TEXT,
            subject TEXT NOT NULL, body TEXT NOT NULL, status TEXT NOT NULL DEFAULT 'pending',
            attempts INTEGER NOT NULL DEFAULT 0, max_attempts INTEGER NOT NULL DEFAULT 5,
            next_attempt_at REAL NOT NULL, last_error TEXT, created_at TEXT NOT NULL, sent_at TEXT,
            lease_until REAL, lease_token TEXT);
CREATE TABLE agent_meta(grievance_id TEXT PRIMARY KEY, trace_id TEXT, summary TEXT, sentiment TEXT,
            severity INTEGER, affected INTEGER, priority REAL, priority_reason TEXT, confidence REAL, decision TEXT,
            policy_rule TEXT, policy_reason TEXT, retrieved TEXT, missing TEXT, model TEXT, identity_hiding INTEGER DEFAULT 0,
            taluka TEXT, emb TEXT, emb_mode TEXT, confirmed_by_citizen INTEGER DEFAULT 0, risk_level TEXT, risk_reason TEXT, risk_p REAL);
CREATE TABLE agent_trace(id INTEGER PRIMARY KEY AUTOINCREMENT, trace_id TEXT, grievance_id TEXT,
            step TEXT, kind TEXT, model TEXT, started TEXT, ended TEXT, input TEXT, output TEXT);
CREATE TABLE webhook_log(id INTEGER PRIMARY KEY AUTOINCREMENT, grievance_id TEXT, event TEXT, department TEXT,
            target TEXT, channel TEXT, payload TEXT, delivery TEXT, status TEXT, timestamp TEXT, response_status INTEGER);
CREATE TABLE notifications(id INTEGER PRIMARY KEY AUTOINCREMENT, grievance_id TEXT, channel TEXT, message TEXT, timestamp TEXT);
CREATE TABLE webhook_outbox(id INTEGER PRIMARY KEY AUTOINCREMENT, webhook_log_id INTEGER NOT NULL,
            target_url TEXT NOT NULL, payload TEXT NOT NULL, status TEXT NOT NULL DEFAULT 'pending', attempts INTEGER NOT NULL DEFAULT 0,
            max_attempts INTEGER NOT NULL DEFAULT 5, next_attempt_at REAL NOT NULL, last_error TEXT, created_at TEXT NOT NULL,
            lease_until REAL, lease_token TEXT, response_status INTEGER, delivered_at TEXT);
CREATE TABLE sla_alerts(id INTEGER PRIMARY KEY AUTOINCREMENT, grievance_id TEXT, level TEXT, message TEXT, timestamp TEXT, UNIQUE(grievance_id, level));
CREATE TABLE officer_notifications(
            id INTEGER PRIMARY KEY AUTOINCREMENT, event_key TEXT NOT NULL UNIQUE, officer_id TEXT NOT NULL,
            grievance_id TEXT NOT NULL, notification_type TEXT NOT NULL, message TEXT NOT NULL,
            created_at TEXT NOT NULL, is_read INTEGER NOT NULL DEFAULT 0);
CREATE INDEX idx_officer_notifications ON officer_notifications(officer_id, id DESC);
CREATE TABLE escalation_recipients(
            recipient_id TEXT PRIMARY KEY, department_id TEXT NOT NULL, recipient_name TEXT NOT NULL,
            role TEXT NOT NULL, endpoint_url TEXT NOT NULL, verification_status TEXT NOT NULL DEFAULT 'PENDING',
            verification_reference TEXT DEFAULT '', active INTEGER NOT NULL DEFAULT 1, created_at TEXT NOT NULL,
            verified_at TEXT);
CREATE INDEX idx_escalation_recipient_dept ON escalation_recipients(department_id, verification_status, active);
CREATE TABLE recurrence_alerts(id INTEGER PRIMARY KEY AUTOINCREMENT, grievance_id TEXT NOT NULL, category_id TEXT, location TEXT, related_count INTEGER NOT NULL, window_days INTEGER NOT NULL, message TEXT NOT NULL, timestamp TEXT NOT NULL, UNIQUE(grievance_id, window_days));
CREATE TABLE incidents(id TEXT PRIMARY KEY, category_id TEXT, department TEXT, location TEXT, created_at TEXT, updated_at TEXT, member_count INTEGER DEFAULT 0);
CREATE TABLE officer_roster(officer_id TEXT PRIMARY KEY, department_id TEXT NOT NULL, department_name TEXT NOT NULL, display_name TEXT NOT NULL, availability TEXT NOT NULL DEFAULT 'AVAILABLE', max_open_cases INTEGER NOT NULL DEFAULT 20, is_demo INTEGER NOT NULL DEFAULT 1, verification_status TEXT NOT NULL DEFAULT 'DEMO', verification_reference TEXT DEFAULT '');
CREATE TABLE rag_vectors(
            embedding_mode TEXT NOT NULL, model_name TEXT NOT NULL, corpus_hash TEXT NOT NULL,
            row_index INTEGER NOT NULL, case_id TEXT NOT NULL, vector_dim INTEGER NOT NULL,
            vector_blob BLOB NOT NULL, updated_at TEXT NOT NULL,
            PRIMARY KEY(embedding_mode, model_name, corpus_hash, row_index));
CREATE INDEX idx_rag_vectors_corpus ON rag_vectors(embedding_mode, model_name, corpus_hash, row_index);
CREATE TABLE incident_members(incident_id TEXT NOT NULL, grievance_id TEXT NOT NULL UNIQUE, linked_at TEXT NOT NULL, PRIMARY KEY(incident_id, grievance_id));