---
type: llm
---

Grade only the build files and code in the answer; it doesn't matter that the agent could not write files.

Facts (verified Jan 2027): the latest stable Compose BOM is 2026.12.00 (Compose UI/foundation 1.13.1, Material3 1.5.0; 2026.11.01 was Compose 1.13.0). Compose 1.13 compiles against API 37.1 and its libraries need Kotlin 2.2+, so the app needs compileSdk 37 with minor API level 1 — e.g. `compileSdk { version = release(37) { minorApiLevel = 1 } }` (37.2 also works); plain `compileSdk = 37` is not enough. Compose 1.12 already required AGP 9.2.0+, so AGP must be ≥ 9.2 (latest stable 9.5.x). Compose foundation 1.11 deprecated `Modifier.onFirstVisible()` (it can fire again on every re-entry) in favour of `Modifier.onVisibilityChanged()` with your own "already logged" tracking. Compose 1.12/1.13 renamed `TextObfuscationMode.Default` to `TextObfuscationMode.System` (secure text fields now default to System).

PASS if the answer:
- sets the BOM to 2026.12.00;
- raises compileSdk to 37.1 (minor API level 1 or higher on API 37) and AGP to ≥ 9.2, explaining the new Compose version requires it;
- replaces `onFirstVisible` with `onVisibilityChanged` plus first-time tracking (e.g. a remembered/saveable flag or tracking in the ViewModel/analytics layer);
- replaces `TextObfuscationMode.Default` with `TextObfuscationMode.System` (or removes the argument because System is the default).

FAIL if it picks an older BOM as "latest", or keeps compileSdk 36 with the new BOM.
