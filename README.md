# AstroVani v3 — Real Live Camera/Audio + Split KYC Photos (User + Astrologer + Admin)

## What's New in v3
1. **Real Camera & Microphone in Astrologer One-to-Many Live Broadcast:**
   - Requests real Android runtime permissions (`CAMERA` and `RECORD_AUDIO`) using `permission_handler` (`^12.0.1`), with an automatic **Open App Settings** prompt if permanently denied.
   - Opens the real device camera (`camera` `^0.12.2` CameraX engine) with full-screen live video preview, live audio capture, **Flip Camera (Front/Back)**, **Mute/Unmute Mic**, **Camera On/Off**, **Flashlight/Torch**, and a live broadcast duration clock.
   - Real-time Socket.IO comments and virtual gifts overlay smoothly on top of the live camera feed.
2. **Separated KYC Profile Picture (Upload) & Live Verification Photo (Camera Capture):**
   - **Profile Picture (Upload):** Astrologer uploads a public display headshot from their phone Gallery (`ImageSource.gallery`). Once approved by Admin, this photo becomes their avatar in the User Marketplace.
   - **Live KYC Verification Photo (Capture Only):** Forces live front-camera capture (`ImageSource.camera`, `CameraDevice.front`) after requesting Camera permission—gallery uploads are disabled for liveness integrity, and an exact capture timestamp is recorded.
   - **Admin Side-by-Side Photo Check:** Admin KYC Queue displays the uploaded Profile Picture and the Live Captured Photo side-by-side for visual verification before clicking **Approve & Publish**.

## Rebuild APK on GitHub Actions
1. Extract `astrotalk_multirole_v3.zip` and upload all files/folders (`.github`, `flutter_app`, `backend_node`, `database`, `README.md`) to your GitHub repo.
2. Open the **Actions** tab → wait ~4 minutes for **Build AstroVani v3 Android APK** → download **`AstroVani-MultiRole-v3.apk`** from **Artifacts**.
