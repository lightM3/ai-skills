# Dated Android distribution rules

Verified 2027-01-01 (first written 2026-11-07). Re-check each rule after its date.

## Google Play target API level — re-check after 2027-04-01

Source: https://developer.android.com/google/play/requirements/target-sdk
(and Play Console Help "Target API level requirements for Google Play apps")

Since **31 Aug 2026**, new apps and app updates must target:

| Form factor | Minimum targetSdk |
|---|---|
| Phone / tablet | **36** (Android 16) |
| Wear OS | 35 |
| Android Automotive OS | 35 |
| Android TV | 34 |
| Android XR | 34 |

- Extension available until **1 Nov 2026** (requested in Play Console) — now expired.
- Existing apps must target ≥ 35 to stay visible to new users on newer Android versions; apps below are only
  available on devices at or below their target (phone: Android 14 or lower).
- Exception: permanently private apps for one organization's internal distribution.
- Pattern: each year around August the minimum rises by one API level (expect 37 in 2027 — **not announced
  as of 2027-01-01**; the page, updated 2026-12-24, still lists only the 31 Aug 2026 rule).

## 16 KB memory page size — re-check after 2027-02-15

Source: https://developer.android.com/guide/practices/page-sizes (page updated 2026-12-09, date unchanged)

- Apps targeting Android 15 (API 35)+ must support 16 KB pages on 64-bit devices.
- **From 1 Feb 2027**, updates that don't support 16 KB can't be released.
- AGP 8.5.1+ with uncompressed libs is recommended (AGP 8.3–8.5.0 align, but bundletool didn't zipalign
  APKs from bundles → may fail to install from Play). NDK r28+ aligns by default; ≤ r27 needs
  `-Wl,-z,max-page-size=16384` / `-Wl,-z,common-page-size=16384`.
- Backcompat: unaligned apps may run in 16 KB compatibility mode (`android:pageSizeCompat` manifest property);
  not a substitute for aligning.
- RELRO check: `llvm-readelf -Wl lib.so | grep 'LOAD\|RELRO\|Type'`.

## Android developer verification — re-check after 2027-03-01

Sources: https://developer.android.com/developer-verification/guides (updated 2026-11-30),
https://developer.android.com/blog/posts/android-developer-verification-2027 (19 Nov 2026)

- Verification opened to all developers 30 Mar 2026 (Play Console + Android Developer Console).
- Jun–Aug 2026: system service rollout, limited distribution, Console API, advanced flow launched globally.
- **30 Sep 2026**: enforcement in Brazil, Indonesia, Singapore, Thailand — apps there must be registered by
  verified developers to install/update on certified devices.
- **Global rollout begins January 2027** with seven distributors (Google Play, Galaxy Store, HONOR, OPPO,
  Xiaomi, Transsion, vivo), then expands gradually "over several months" to all countries and all install
  sources on certified devices. No per-country dates published — *not verified here* which countries come when.
  Initially verified stores: Google Play, HONOR App Market, OPPO App Market, Samsung Galaxy Store,
  Transsion Palm Store, vivo V-Appstore, Xiaomi GetApps.
- Full distribution: identity verification required. **Limited distribution: no ID, up to 50 devices**
  (raised from 20 in Nov 2026). Unregistered: ADB (unchanged) / advanced flow only.
- New for CI: Android Developer ID Status API and Android Developer Console API.
- Not verified here: fees, exact fingerprint format, API details — point to the Android Developer Console docs.

## Play policy deadlines (29 Oct 2026 + 9 Dec 2026 announcements) — re-check after 2027-02-15

Sources: https://support.google.com/googleplay/android-developer/answer/18100766 (29 Oct 2026),
https://support.google.com/googleplay/android-developer/answer/19029379 (9 Dec 2026),
https://support.google.com/googleplay/android-developer/table/12921780 (Developer Program deadlines)

| Deadline | Policy |
|---|---|
| **27 Jan 2027** | **Location**: minimum scope; API 37+ use the location button for one-time/infrequent needs; `ACCESS_FINE_LOCATION` needs a Play Console declaration |
| **27 Jan 2027** | **SMS / Call Log**: phone-call account verification via `READ_CALL_LOG` no longer permitted (announced 15 Jul 2026) → SMS User Consent / SMS Retriever |
| **27 Jan 2027** | **Contacts**: apps without a broad-contacts need use the Android Contact Picker |
| **27 Jan 2027** | **Foreground services**: geofencing removed as an approved FGS use case |
| **27 Jan 2027** | **Subscriptions** with ongoing eligibility-based discounts (student plans): disclose criteria and pricing changes |
| **15 Feb 2027** | **Product requirements**: memory usage (P90 anon RSS + swap, bitmap memory) and DEX optimization (details below) |
| **14 Apr 2027** | **AppFunctions API**: existing policies apply; don't deceive AI agents or bypass security |
| **25 Aug 2027** | **Local Network Permission**: core functionality only when device pickers are insufficient; apps targeting API 37+ submit a Play Console declaration |
| **25 Aug 2027** | **Manage Contacts Permission**: restricted; declaration required |

- 9 Dec 2026 also: Deceptive Behavior policy now explicitly lists government seals.
- Other reminders from the 29 Oct notice: Play Age Signals API launching globally; Japan authorization by
  1 Dec 2026 (passed); trader status declaration (below).
- Earlier 2026: Contacts permissions policy + Android Contact Picker (15 Apr 2026); anonymous/random chat
  restrictions (15 Jul 2026).

## Trader status — re-check after 2027-02-01

Source: https://support.google.com/googleplay/android-developer/answer/17594752 (dates unchanged as of 2027-01-01)

- All active developer accounts declare trader / non-trader (EEA & UK law, regardless of where apps ship).
  New accounts at creation; **existing accounts by 1 Feb 2027**. Missing it → update blocks, global removal.
- Console: Manage account → Account details → About you; per app: Policy and programs → App content.
- Traders self-certify compliance, add a terms-of-service link; personal accounts publish phone + address.
- **1 Mar 2027**: contact details, D-U-N-S and ToS shown to all users; in EEA/UK the developer replaces
  Google in "Offered by" (marketplace model).

## Technical quality requirements — re-check after 2027-04-30 (memory/DEX after 2027-02-15)

Sources: https://support.google.com/googleplay/android-developer/answer/17492799 ,
https://developer.android.com/blog/posts/elevating-app-quality-reducing-memory-usage-and-improving-device-migration

From **15 Feb 2027** (mobile/tablet; last 28 days, 90th percentile; date set by the 9 Dec 2026 announcement —
enforcement may mean reduced visibility, update limits or paused new installs, with email notice).
Thresholds below are from the Aug 2026 announcement; the Help page now points to the Product Requirements page
(answer/18852573) for the current table — *re-verify the numbers there before quoting them as final*:

Memory (anon RSS + swap), apps — foreground / user-perceived services / background:

| RAM tier | Foreground | UPS | Background |
|---|---|---|---|
| < 4 GB | – | – | – |
| 4 GB | 2 GB | 1 GB | 1 GB |
| 6 GB | 2.25 GB | 1.25 GB | 1.25 GB |
| 8 GB | 2.25 GB | 1.5 GB | 1.5 GB |
| 12 GB | 3.25 GB | 1.75 GB | 1.75 GB |
| 16 GB | 4.25 GB | 2 GB | 2 GB |

Games: 4 GB 2.25/2.0/2.0, 6 GB 2.75/2.5/2.5, 8 GB 3.5/2.75/2.75, 12 GB 4/3.2/3.2, 16 GB 5/3.5/3.5 GB.
Bitmap memory: > 200 MB in user-perceived services or background, > 400 MB cached.

DEX optimization (all form factors): ≥ **25% each** of obfuscation, optimization and shrinking when DEX
is above **10 MB (apps) / 50 MB (games)**; any shrinker (R8). Play Console release overview shows DEX insights.

From **April 2027** (Play Help gives no day; the Android 18 behavior-changes page says Play enforcement
starts 1 Apr 2027): **Zero-tap sign-in restoration** for apps with sign-in (Restore Credentials API, Android 9+)
after device-to-device transfer or cloud restore. Exempt: Block Store integrations live by 30 Sep 2026,
enterprise/private apps, games (for now); regulated apps can request an exemption.

Consequence: reduced visibility and publishing capabilities; required for Apps Experience Program / Level Up.
Related platform changes: Android 17 memory limiter (`MemoryLimiter:AnonSwap` exit description;
`ApplicationExitInfo.REASON_MEMORY_LIMITER` from 37.2), Android 17 QPR2 `<memory-budget>` manifest element +
`MemoryBudgetManager`, and Android 18 role-based memory limits (android-target-sdk references/38.md).
