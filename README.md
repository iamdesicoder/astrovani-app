# Astro With You v8.1 — Gmail Sign-In, Hidden Admin Login & 1-Tap Demo Consultation Chat

## What's New in v8.1
1. **1-Tap Live Demo Consultation Chat & Test Controls:**
   - Added a **Live Consultation Desk (Demo Chat)** card right at the top of the Astrologer **Home** tab, plus live demo seekers in **Orders → Waitlist** and an **Open Live Demo Chat** banner in **Orders → Chat**.
   - Inside **ChatScreen**, added a dedicated Quick Action Strip featuring **`Suggest AstroMall Item`**, **`Simulate User Msg`**, and **`Test Anti-Bypass`** (with 1-tap tests for `99 → 55 → 66 → 44 → 22` split messages, vertical numbers, spelled-out words, and emails).
2. **Gmail / Google Sign-In (`google_sign_in: ^7.2.0` + Supabase OAuth Ready):**
   - **Users:** Supports **Continue with Gmail** for both already-registered and brand-new users seamlessly.
   - **Astrologers:**
     - **Already Registered Astrologer Gmail** -> signs in and opens the Astrologer Partner Portal directly.
     - **New Astrologer Gmail** -> authenticates Gmail first, locks the verified Gmail address (`Gmail Verified ✓`), and automatically launches the KYC + Automated Video KYC registration flow.
3. **Hidden Admin Login (Moved into Settings):**
   - Removed the **Admin** tab from the main login page so regular Users and Astrologers only see **User** and **Astrologer**.
   - Admin Login is tucked discreetly inside the top-right **Settings (`⚙️`) → Authorized Staff Portal** modal on the Login page.
