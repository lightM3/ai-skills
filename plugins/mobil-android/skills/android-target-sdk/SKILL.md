---
name: android-target-sdk
description: Raising an Android app's targetSdk/compileSdk to a new API level (Android 17 / API 37 is the newest stable; Android 18 / API 38 is in beta), reviewing what breaks or behaves differently, or diagnosing bugs that started after a targetSdk bump or on Android 17 devices — SMS OTP no longer read, local network/LAN discovery failing, widget updateAppWidget IllegalArgumentException, orientation locks ignored on tablets, content capture still on, background activity launches from IntentSender blocked, background audio failing, reflection on static final fields; or preparing for Android 18 (implicit URI grants, Camera1, WebView content://, value-based synchronized). Holds the per-version behavior changes. Not for AGP/Gradle upgrades or ordinary feature work.
---

# Android targetSdk migration

Platform behavior changes are mostly newer than the model's training data. **The newest stable Android is
Android 17 = API 37** (stable rollout to Pixels started 17 Jun 2026; QPR2 = SDK 37.2 in Dec 2026).
**Android 18 = API 38 is in beta** (Beta 1: 4 Dec 2026; Platform Stability targeted Feb 2027) — only
for testing/preparation, not a release target yet. Use the per-version files in
`references/` instead of remembered lists:

| File | Version | Biggest breakers |
|---|---|---|
| `references/35.md` | Android 15 | edge-to-edge enforced, dataSync/mediaProcessing 6 h FGS limit, BOOT_COMPLETED can't start FGS, `removeFirst()` crash |
| `references/36.md` | Android 16 | edge-to-edge opt-out ignored, predictive back (`onBackPressed` not called), large-screen orientation locks ignored |
| `references/37.md` | Android 17 (+ QPR1/QPR2 notes) | SMS OTP 3 h delay, `ACCESS_LOCAL_NETWORK`, widget bitmap cap throws, resizability opt-out gone, `static final` reflection |
| `references/38.md` | Android 18 **beta** | implicit URI grants removed, Camera1 disabled, WebView `content://` off by default, no `synchronized` on value-based classes, sealed-class verification (all apps) |

A jump of several levels (e.g. 34 → 37) means reading **every** file in between — changes stack, and
a later version can remove an earlier opt-out (edge-to-edge: opt-out at 35, gone at 36; large screens:
opt-out at 36, gone at 37). Group findings by the version that introduces them. Verified 2027-01-01; re-check 38.md after 2027-03-01
(Platform Stability) — if the current date is later, tell the user to check developer.android.com/about/versions/18.

## Workflow

1. Find current `compileSdk` / `targetSdk` / `minSdk` (module build files, version catalog, convention plugins).
2. For **each** API level between current target (exclusive) and the new one (inclusive), read
   `references/<api>.md`. Changes marked *all apps* already affect users on that Android version
   regardless of target; changes marked *target* start when you raise targetSdk.
3. Grep the project for the triggers each reference lists (permissions, receivers, APIs, manifest
   attributes, reflection) and report only the changes that apply to this code, each with a fix.
4. Set `compileSdk = 37` and `targetSdk = 37` (38 only if the user explicitly targets the Android 18 beta; say it's provisional). compileSdk 37 needs an AGP that supports API 37
   (AGP 9.5 max API 37; older AGP may warn or fail).
5. Testing: run on an Android 17 emulator/device, including a large-screen (≥ 600dp) one.

Only report changes that the project actually triggers; list others at most briefly. Don't invent
behavior changes — if something isn't in the reference, say it's not on Google's list.

## Rules

- Never fix a behavior change by staying on the old targetSdk: Play's target-API rule moves every year
  (see the android-play skill if present).
- Prefer the replacement Google names (SMS Retriever, FLAG_SECURE, ...) over workarounds.
