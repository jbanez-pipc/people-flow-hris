# OTP Authentication Proposal — PeopleFlow HRIS

Project: **HRIS** (`yzragzwnjbcucjusphak`, ap-northeast-1)
Status: PLANNING / REVIEW — nothing in this document has been applied.
Date: 2026-06-11

> IMPORTANT FINDING: An OTP auth flow supporting **both SMS and Email OTP is
> already implemented and live** in this project (edge function `auth-otp`,
> v5, ACTIVE). This document therefore (a) accurately documents what exists,
> and (b) proposes the remaining hardening / gap-closure work rather than a
> greenfield design. Please review before any further changes.

---

## 1. Current state (verified 2026-06-11)

### 1.1 Tables already in place

**`otp_sessions`** — the throttling ledger. Columns:
`id` (uuid pk), `identifier` (text, UNIQUE), `identifier_type` (text — holds
`'email'` or `'phone'`), `otp_hash` (text, nullable — currently always NULL),
`attempts` (int, default 0), `max_attempts` (int, default 5), `verified_at`,
`expires_at` (default `now() + 5 min`), `locked_until`, `last_sent_at`
(default now), `created_at`, `user_id` (uuid → `auth.users.id`).
Indexes: unique on `identifier`, btree on `(identifier, identifier_type)`,
btree on `expires_at`. **Already holds both email and phone rows** (most recent
email row dated today).

**`auth_device_sessions`** — device binding. Columns:
`id` (uuid pk), `user_id` (uuid → `auth.users.id` ON DELETE CASCADE),
`otp_session_id` (uuid → `otp_sessions.id` ON DELETE SET NULL),
`device_id` (text, NOT NULL), `phone`, `email`, `channel` (text),
`is_active` (bool default true), `created_at`, `last_seen_at`, `revoked_at`.
Unique on `(user_id, device_id)`. 5 rows present.

**`hr_users`** — the HR-staff directory (NOT the employee identity table).
Has `auth_user_id` (uuid → `auth.users.id` ON DELETE SET NULL), `email` UNIQUE,
`role` (default `hr_staff`), `manager_id` self-FK. This table is for HR
back-office staff and is read via the `current_hr_role()` RLS helper. Employee
login identity lives in `auth.users` (resolved via `new_hires` /
`new_hire_invitations`), **not** in `hr_users`.

### 1.2 Functions

- `resolve_login_user(p_email text, p_phone text)` — SECURITY DEFINER, SQL.
  Maps a phone OR email to the single canonical `auth.users.id` for a person
  (cross-references `new_hires` / `new_hire_invitations`). Used to unify SMS
  and email logins onto one user.
- `current_hr_role()` — SECURITY INVOKER, SQL. RLS helper for HR-staff access.

### 1.3 Edge function `auth-otp` (v5, ACTIVE, `verify_jwt = false`)

Hono app, public `/send` and `/verify` routes plus `/health` and
`/openapi.json`. Architecture:

- **Uses Supabase built-in Auth as the OTP engine.** `signInWithOtp` issues and
  delivers the code (Twilio Verify for SMS; SMTP for email); `verifyOtp`
  validates it and returns a real Supabase session (`access_token` /
  `refresh_token`). The function does **not** generate or store codes itself —
  `otp_hash` stays NULL.
- **The `otp_sessions` table is used only as an SRD throttling envelope** over
  the built-in flow: 5-minute validity, max 5 failed verifies → 30-minute lock,
  60s resend cool-down. State is keyed on `identifier`.
- **Identity unification**: on `/send` it calls `resolve_login_user` and, via
  the admin client, attaches the missing channel (phone/email) to the canonical
  `auth.users` so SMS and email logins land on the same `user_id`.
- **Device binding**: on `/verify` success it upserts `auth_device_sessions`
  keyed on `(user_id, device_id)` and returns the session plus `session_id`.
- Secrets are read from env (`SUPABASE_URL`, `SUPABASE_ANON_KEY`,
  `SUPABASE_SERVICE_ROLE_KEY`) — none hardcoded. Service-role client is
  server-side only.

### 1.4 Other live functions

`api` (v6, generic table CRUD, RLS-enforced via JWT), `leave-api-service`
(v48), `onboarding-api` (v3). The session returned by `auth-otp/verify` is the
bearer token used against `api`.

### 1.5 Security advisors — relevant findings

- **WARN — no RLS policy on `auth_device_sessions`.** RLS is enabled but zero
  policies exist, so no role can read/write it via PostgREST. Today only the
  service-role edge function touches it (which bypasses RLS), so it functions,
  but this is a latent gap if the mobile client is ever pointed at the table
  directly. **Needs explicit policies.**
- WARN — `resolve_login_user` (and several leave/onboarding functions) are
  SECURITY DEFINER and currently EXECUTE-able by `anon`/`authenticated` via
  `/rpc/...`. `resolve_login_user` leaks identity-mapping; EXECUTE should be
  revoked from `anon`/`authenticated` (the edge function calls it with the
  service role).
- WARN — leaked-password protection disabled (low relevance: this is a
  passwordless flow, but worth enabling for the HR-staff path).
- WARN — `current_hr_role` / `set_updated_at` have mutable `search_path`.

---

## 2. Recommended approach

**Keep the current architecture: Supabase built-in Auth OTP + thin custom
ledger. Do NOT rebuild as a fully custom OTP flow.** It already supports both
SMS and email, is live, and returns standard Supabase sessions.

### Why built-in Auth over a fully custom OTP flow

| | Built-in Auth (current) | Fully custom (`otp_hash` in `otp_sessions`) |
|---|---|---|
| Code gen/delivery | Supabase + Twilio Verify / SMTP | You build + send via raw Twilio API |
| Session tokens | Real Supabase JWT, works with RLS + `api` fn out of the box | You must mint/verify your own JWTs (`pgjwt`/jose), reimplement refresh |
| RLS integration | `auth.uid()` works everywhere natively | Custom claims plumbing on every policy |
| Maintenance | Provider-managed | You own brute-force, expiry, delivery retries |
| Tradeoff | Less control over message body; bound to GoTrue rate limits | Full control, but large security surface you must keep correct |

The custom ledger already gives the extra control the SRD needs (lock/cool-down)
without taking on JWT minting. This hybrid is the right call.

---

## 3. Proposed changes (gap closure only — no greenfield)

No schema changes are required for OTP to function; the tables already fit.
Proposed additive, non-breaking work, in priority order:

### Phase 1 — Auth hardening (FIRST deliverable)
1. **Add RLS policies to `auth_device_sessions`** (additive):
   - `SELECT`/`UPDATE` for `authenticated` `USING (user_id = auth.uid())`
     (lets a signed-in employee list/revoke their own devices).
   - No `anon` access; writes from the edge fn continue via service role.
2. **Revoke `EXECUTE` on `resolve_login_user` from `anon`, `authenticated`**
   (edge fn uses service role). Same review for the onboarding/leave SECURITY
   DEFINER functions flagged by the advisor.
3. **Pin `search_path` on `current_hr_role`, `set_updated_at`** (`SET search_path = ''`).
4. **Confirm SMS provider config** (see §4) before relying on SMS in prod.

### Phase 2 — Session lifecycle
5. Device-revocation endpoint (`POST /auth-otp/revoke`) + a list endpoint, or
   surface via the `api` function now that RLS allows self-access.
6. Scheduled cleanup of expired `otp_sessions` rows (pg_cron — extension is
   installed).

### Phase 3 — Observability / polish
7. Add `last_seen_at` refresh on authenticated requests (device heartbeat).
8. Optional: store a hashed device fingerprint, add `notification_log` entry on
   new-device login.

---

## 4. SMS provider — what the user must confirm/provide

The flow relies on Supabase Auth **Phone** being enabled with an SMS provider.
This is configured in the Supabase dashboard (Auth → Providers → Phone), not in
code, and could not be read via MCP. Please confirm:

- **Provider**: Twilio **Verify** (the code comments assume Twilio Verify).
- Required dashboard config / secrets: Twilio Account SID, Auth Token, and
  **Verify Service SID** (Verify) or Messaging Service SID (plain SMS).
- Phone provider toggle is **ON**; OTP length and expiry in the dashboard
  should match the ledger (6-digit; note Supabase min OTP expiry is 60s and the
  ledger enforces 300s on top).
- Twilio account has SMS credit and the PH (+63) destination is permitted.
- Email OTP: confirm a custom SMTP provider is configured (default Supabase SMTP
  is rate-limited and not for production).

No secrets belong in the repo — all live in Supabase Auth config / function env.

---

## 5. RLS implications

- Employee-facing tables key off `auth.uid()` from the returned session — works
  natively because we use built-in Auth. No custom-claim plumbing needed.
- `auth_device_sessions` is the one table with RLS enabled but no policy
  (Phase 1, item 1). Until policies are added it is service-role-only.
- `hr_users` / `otp_sessions` policies today only grant `hr_staff` via
  `current_hr_role()`; the OTP flow itself touches `otp_sessions` through the
  service role, so those policies do not block login. No change required there.

---

## 6. Phased implementation order (summary)

1. **Phase 1 — Auth hardening** (RLS on `auth_device_sessions`, revoke
   DEFINER EXECUTE, pin search_path, confirm Twilio/SMTP). ← start here.
2. **Phase 2 — Session lifecycle** (revoke/list devices, otp_sessions cleanup).
3. **Phase 3 — Observability** (heartbeat, new-device notifications).

All changes are additive. Anything destructive (policy replacement, function
signature changes) will be shown as a diff and confirmed before applying.
