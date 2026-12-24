# AstroVani v2 — Multi-Role Platform (User + Astrologer + Admin + KYC)

Complete Android & Web starter codebase built on a **₹0/month launch stack**, now featuring **3 dedicated role portals** and a full **Astrologer First-Time Registration, Document Upload & KYC Verification workflow**.

## Roles Included
1. **User (Customer) App**
   - Browse verified astrologers (filter by specialty, language, live status)
   - 1-on-1 Metered Chat with auto-shared Kundli, 3-minute free trial & per-minute countdown timer
   - One-to-Many Live Sessions with real-time Socket.IO chat & Virtual Gifting
   - Free North Indian Lagna Kundli, 36-Guna Ashta Kuta Matching, Daily Horoscope & Panchang
   - Prepaid Wallet with Razorpay integration & ledger history
2. **Astrologer Partner Portal**
   - **First-Time Registration & KYC Onboarding (3-Step Wizard):**
     - Step 1: Professional Bio, Experience, Languages, Specialties & Proposed ₹/min Rate
     - Step 2: Aadhaar Number, PAN Card, Bank Account, IFSC & UPI ID
     - Step 3: Real Android/Web File Picker (`file_picker` v13) for Government ID, PAN Card, Astrology Certificate & Profile Photo (PDF/JPG/PNG)
   - **Pending Verification Screen:** Shows live KYC review status (`Pending Review`, `Approved`, or `Rejected` with admin feedback & re-submission)
   - **Verified Astrologer Dashboard:** Online/Busy/Offline toggle, Incoming Chat Queue with client Kundli details, Go Live broadcast console, and Earnings/Payout tracker
3. **Admin Control Panel**
   - **Platform Overview:** Total Users, Verified Astrologers, Pending KYC queue, GMV & Commission KPIs
   - **KYC & Document Verification Queue:** Inspect uploaded document filenames/sizes, Aadhaar/PAN/Bank details, set approved ₹/min Rate & Commission %, and **Approve** (instantly publishes the astrologer to the User Marketplace) or **Reject** with remarks
   - **Astrologer & Commission Manager:** Adjust rates/commissions or suspend/reactivate astrologers
   - **Wallet & Payout Ledger:** Issue manual user refunds/bonuses and mark astrologer payouts as settled

## End-to-End Demo Test Flow (All Inside One APK)
1. Open the app → switch to the **Astrologer** tab on the Login screen → tap **Register as New Astrologer (KYC)**.
2. Fill the 3-step form and attach real PDF/JPG documents from your phone (or tap **Attach Demo Doc** for quick testing) → Submit.
3. You will see the **Verification Pending** screen. Tap **Switch Account / Logout**.
4. Switch to the **Admin** tab → tap **Instant Demo Admin Login**.
5. Open the **KYC Queue** tab → review the newly submitted astrologer's KYC & documents → set rate/commission → tap **Approve & Publish**.
6. Logout and sign in as a **User** (or back as that **Astrologer**) — the newly approved astrologer is immediately live in the Marketplace and unlocked into the Astrologer Dashboard!

## Cloud APK Build (GitHub Actions — No Local Install Needed)
1. Upload all files inside this ZIP (including `.github/workflows/build_apk.yml`) to a GitHub repository.
2. Open the **Actions** tab → wait ~4 minutes for **Build AstroVani Multi-Role Android APK** to turn green.
3. Download **`AstroVani-MultiRole-v2.apk`** directly from the **Artifacts** section and install on your Android phone.
