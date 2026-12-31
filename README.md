# KB Fitness World — Website + Automation Demo

Single-file static website (`index.html`) — developer sirf `index.html` host karega (Netlify, Vercel, GitHub Pages, etc.).

## Features Included
- Public gym website (Hero, Programs, Quick Connect, Footer)
- Interactive **Monthly / Quarterly / Yearly** Membership Plans switcher
- **Free-Trial & Goal Intake Form** (captures what the user wants: primary goal, programs, batch timing, preferred plan & billing cycle, notes)
- Form submit par lead save + **ready-to-send WhatsApp message**
- **Call, WhatsApp, Instagram & Google Maps** buttons
- **Owner Dashboard** (PIN protected — demo PIN: `1234`)
  - Member Add / Edit / Delete / One-Click Renew
  - Membership Expiry Tracking (`Active`, `Expiring ≤ 7d`, `Expired`, `Fees Due`)
  - One-click **WhatsApp Fee Due / Expiry Reminder**
  - **Trial Leads Dashboard** with status updates, WhatsApp follow-up & Convert to Member
  - **CSV Export** for Members & Trial Leads
- Optional **Supabase** Postgres upgrade (`supabase/schema.sql` + `CONFIG.SUPABASE_URL` / `CONFIG.SUPABASE_ANON_KEY`)

## Developer Configuration
Open `index.html` and edit the `CONFIG` block near the top of `<script>`:
- `GYM_NAME`, `ADDRESS`, `TIMINGS`
- `PHONE_DISPLAY`, `PHONE_TEL`, `WHATSAPP_NUMBER`
- `INSTAGRAM_URL`, `GOOGLE_MAPS_URL`
- `PLANS` (Monthly, Quarterly, Yearly prices)
- `OWNER_PIN` (default: `1234`)
- Optional: `SUPABASE_URL`, `SUPABASE_ANON_KEY`

## Owner Demo Walkthrough
1. Open `index.html` (or run `python3 -m http.server 8000`).
2. Fill the **Free Trial & Membership Form** and click **Submit & Generate WhatsApp Message**.
3. Scroll to the footer (or top nav) and click **Owner Dashboard Demo**.
4. Enter PIN **`1234`**.
5. Check **Trial Leads** to see the new submission, convert it to a member, and test one-click **WhatsApp Reminder**.
