# BarberHub (Spruce Barbershop)

BarberHub is a static HTML/CSS/JavaScript web app for managing a barbershop’s bookings and operations. It uses **Supabase** for the database + file storage and an optional **Supabase Edge Function** for sending OTP codes via **Resend**.

## What’s in this repo

- **Public landing page**: `dashboard.html` (loads barber schedules from Supabase)
- **Auth (custom, not Supabase Auth)**:
  - `index.html` – login (email/username + password + optional OTP)
  - `register.html` – customer registration + optional OTP
- **Role pages** (chosen at login):
  - `admin.html` – admin dashboard + approvals + chat
  - `barber.html` – barber view (appointments, feedback, schedule requests)
  - `cashier.html` – cashier view (payments/walk-ins)
  - `customer.html` – customer portal (book, history, feedback, chat)
- **Other flows/pages** (opened from the main pages):
  - Booking: `confirmation.html`, `bookinghistory.html`, `bookwalkin.html`
  - Changes: `reschedule.html`, `cancel.html`, `approval.html`, `schedulehistory.html`, `manageschedule.html`
  - Analytics: `trackincome.html`, `viewcommission.html`, `performance.html`
  - Admin tools: `manageappointment.html`, `manageemployees.html`, `feedbacks.html`

## Tech stack

- Frontend: plain **HTML/CSS/JS**
- Data + Storage: **Supabase** (Postgres + Storage)
- Optional email OTP: **Supabase Edge Function** (`supabase/functions/send-otp`) + **Resend**

---

# Setup

## 1) Prerequisites

- A Supabase project (free tier is fine)
- (Optional for OTP) A Resend account + API key
- A way to serve static files locally (one of):
  - VS Code “Live Server” extension
  - Python 3
  - Node.js

## 2) Create / configure your Supabase project

### 2.1 Run the database schema

In Supabase Dashboard → **SQL Editor**, run these scripts (in this order):

1. `database-schema.sql`
2. `create-chat-table.sql` (enables customer↔admin chat)
3. `add-chat-image-support.sql` (adds `image_url` to chat messages)
4. `add-addons-to-appointment-persons.sql` (optional: per-person addons)
5. `add-notes-to-appointment-persons.sql` (optional: per-person notes)
6. `add-profile-images.sql` (optional: barber profile images)

Notes:
- `database-schema.sql` creates core tables: `customers`, `appointments`, `transactions`, `feedback`, `schedule_changes`, `otp_codes`, `barbers`, `appointment_persons`.
- Sample barbers are inserted automatically if not already present.

### 2.2 Create Supabase Storage buckets

Supabase Dashboard → **Storage** → create these **public** buckets:

- `student-ids` – student ID uploads for student discounts
- `barber-profiles` – barber profile images
- `chat-images` – chat image attachments

If a bucket is missing or not public, uploads will fail.

### 2.3 RLS (Row Level Security) note (important)

This project does **not** use Supabase Auth sessions; it uses a custom `customers` table and stores “logged in” state in `localStorage`.

Because of that:

- If you **enable RLS** on tables, requests made with the **anon key** will typically be denied unless you add permissive policies.
- `create-chat-table.sql` explicitly enables RLS on `chat_messages` and adds policies that assume real Supabase Auth JWT claims.

For simplest setup (and to match how the current frontend works), do one of these:

- **Option A (simplest / dev mode):** Disable RLS for `chat_messages` (and keep RLS off for other tables).
- **Option B (production approach):** Migrate to Supabase Auth + proper RLS policies per role.

---

## 3) Configure the Supabase client

Edit `js/supabase-config.js` and set:

- `SUPABASE_URL` → your Supabase project URL
- `SUPABASE_ANON_KEY` → your Supabase anon/public key

This repo currently hard-codes these values (typical for static demos). Do **not** place a Supabase **service role** key in the frontend.

---

## 4) (Optional) Enable OTP emails

OTP is toggled in both:

- `index.html` (login)
- `register.html` (registration)

Look for:

```js
const ENABLE_OTP = false;
```

Set it to `true` to require OTP.

### 4.1 Deploy the Edge Function

The function is in `supabase/functions/send-otp/index.ts`.

You can deploy with the Supabase CLI (recommended):

```bash
supabase login
supabase link --project-ref <your-project-ref>
supabase functions deploy send-otp
```

### 4.2 Set Edge Function secrets

Set these secrets (names are case-sensitive):

- `RESEND_API_KEY`
- `SUPABASE_URL`
- `SUPABASE_SERVICE_ROLE_KEY`

Using Supabase CLI:

```bash
supabase secrets set RESEND_API_KEY="<your_resend_api_key>"
supabase secrets set SUPABASE_URL="https://<your-ref>.supabase.co"
supabase secrets set SUPABASE_SERVICE_ROLE_KEY="<your_service_role_key>"
```

### 4.3 Resend “testing mode” behavior

In `supabase/functions/send-otp/index.ts`, the email recipient is currently hard-coded for testing:

```ts
to: ["ggeorgeavenn@gmail.com"],
```

To send OTPs to the real user, change it to:

```ts
to: [email],
```

Also ensure your `from:` address is allowed by your Resend configuration (domain verification, etc.).

---

# Run locally

From the repository root, start a static file server.

## Option A: Python

```bash
python -m http.server 5500
```

Open:

- http://localhost:5500/dashboard.html

## Option B: Node

```bash
npx serve .
```

## Option C: VS Code Live Server

- Right-click `dashboard.html` → “Open with Live Server”.

---

# Usage

## Login / roles

Login is handled in `index.html` and uses a mix of:

- **Hardcoded staff accounts** (admin/barber/cashier)
- **Customer records** stored in the `customers` table

### Default demo credentials

- Admin: `admin` / `admin`
- Barbers: `barber1` / `barber1`, `barber2` / `barber2`, `barber3` / `barber3`, `barber4` / `barber4`
- Cashiers: `cashier1` / `cashier1`, `cashier2` / `cashier2`
- Customers: register via `register.html` using an email + password

> Note: `barber4` is accepted by the login page, but the default schema inserts `barber1`–`barber3`. If you want `barber4` to appear in schedules/records, insert it into the `barbers` table.

---

## Customer flow

Start at `dashboard.html` (public landing), then:

1. Go to `register.html` to create a customer account.
2. Go to `index.html` to log in.
3. After login you will be redirected to `customer.html`.

Typical actions in `customer.html`:

- Browse barbers and their availability
- Create bookings (single or group bookings)
- Upload **student ID** for student discount (stored in Storage bucket `student-ids`)
- View booking history (may open `bookinghistory.html`)
- Reschedule or cancel (may open `reschedule.html` / `cancel.html`)
- Submit feedback/ratings (writes to `feedback`)
- Chat with admin (writes to `chat_messages`, optional image upload to `chat-images`)

---

## Admin flow

1. Log in at `index.html` using `admin` / `admin`.
2. You will be redirected to `admin.html`.

Typical actions in `admin.html` and related admin pages:

- Review and manage appointments (`appointments`, `appointment_persons`)
- Approve/decline schedule change requests (`schedule_changes`)
- Manage barbers (via `manageemployees.html`, updates `barbers` and can upload images to `barber-profiles`)
- View/manage feedback (`feedback`)
- Use the admin chat inbox to respond to customers (and attach images via `chat-images`)

---

## Barber flow

1. Log in at `index.html` using `barber1` / `barber1` (etc.).
2. You will be redirected to `barber.html`.

Typical barber actions:

- View assigned appointments
- Review feedback
- Request schedule changes / leave (writes to `schedule_changes`)

---

## Cashier flow

1. Log in at `index.html` using `cashier1` / `cashier1` (etc.).
2. You will be redirected to `cashier.html`.

Typical cashier actions:

- Handle payment-related flows
- Record walk-in bookings (`bookwalkin.html` inserts confirmed walk-in `appointments`)

---

# Data notes

- `appointments.payment_proof` stores a **base64-encoded image string** (see `confirmation.html`). This can grow large; using Storage would be more scalable.
- `customers.password_hash` is **base64-encoded** in the browser (demo-only). It is not secure for production.

---

# Troubleshooting

## Schedules don’t load on dashboard

- Confirm `js/supabase-config.js` points to your Supabase project.
- Confirm the `barbers` table has rows with `status = 'active'`.

## OTP doesn’t work

- Ensure `ENABLE_OTP = true` in both `index.html` and `register.html`.
- Deploy the `send-otp` Edge Function.
- Set secrets (`RESEND_API_KEY`, `SUPABASE_URL`, `SUPABASE_SERVICE_ROLE_KEY`).
- Update the Resend recipient in the function if you’re no longer in testing mode.

## Chat works locally but not on Supabase

- Ensure table `chat_messages` exists.
- Ensure bucket `chat-images` exists and is public.
- If you kept RLS enabled on `chat_messages`, the current frontend will not provide a Supabase Auth JWT; disable RLS or implement Auth + policies.

## Upload fails (student IDs / profile images / chat images)

- Ensure the bucket exists (`student-ids`, `barber-profiles`, `chat-images`).
- Ensure it’s public.

## “Logout” behavior is confusing

- `dashboard.html` clears login state on load (it’s treated as a public landing page).

---

# Security / production notes

This project is set up as a demo-style static app.

If you plan to deploy it publicly, consider:

- Using Supabase Auth (instead of hardcoded staff accounts + localStorage)
- Enabling RLS on all tables and writing policies per role
- Moving password handling to a server (never base64)
- Avoiding base64 file blobs in tables (use Storage + signed URLs)

---

## License

Add your license info here if needed.
