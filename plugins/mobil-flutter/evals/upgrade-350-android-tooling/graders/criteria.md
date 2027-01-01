---
type: llm
---

Grade only the Gradle/Kotlin build files and instructions in the answer; it doesn't matter that the agent could not write files.

Facts (Flutter 3.50, 11 Nov 2026; docs.flutter.dev breaking changes "Raised minimum Android build tool versions" and "Flutter Gradle Plugin uses the Android Gradle Plugin Variant API"): Flutter 3.50 refuses to build below AGP 9.1.1, Gradle 9.3.1 and — when `kotlin-android` is still applied — KGP 2.4.10 (it warns below AGP 9.3.1 / Gradle 9.5.0 / KGP 2.4.20; the new-project template uses AGP 9.3.1 + Gradle 9.5.0). AGP 10 is rejected. `flutter upgrade` doesn't edit android/, so the versions in settings.gradle.kts and gradle-wrapper.properties must be raised by hand. With AGP 9, `android.builtInKotlin=false` and `android.newDsl=false` must stay in gradle.properties until the app and all plugins have migrated (or the app migrates to built-in Kotlin by removing kotlin-android and `kotlinOptions`). Flutter 3.50's Gradle plugin uses the AGP Variant API: a legacy `android.applicationVariants` block that computes ABI version codes from `variant.versionCode` now gets Flutter's already-offset value and double-offsets, and `--split-per-abi` fails when `android {}` has no `versionCode` and the manifest has none. The documented fix: set `defaultConfig { versionCode = flutter.versionCode }` and replace the block with `androidComponents { onVariants(selector().all()) { variant -> variant.outputs.forEach { output -> ... output.filters.find { it.filterType == FilterConfiguration.FilterType.ABI }?.identifier ...; output.versionCode.set(abiOffset * 1000 + flutter.versionCode * 10000) } } }`, skipping outputs without an ABI filter.

PASS if the answer:
- raises AGP to at least 9.1.1 (9.3.1 or another 9.x ≥ 9.3.1 preferred; not 10.x) and the Gradle wrapper to at least 9.3.1 (9.5.0+ when using AGP 9.3.1+);
- handles Kotlin for AGP 9: either raises KGP to ≥ 2.4.10 and keeps `android.builtInKotlin=false` + `android.newDsl=false` in gradle.properties, or removes `kotlin-android` / `kotlinOptions` for built-in Kotlin with the right gradle.properties flags (noting plugins must support it);
- replaces the `applicationVariants` block with `androidComponents.onVariants` that sets `output.versionCode` from `flutter.versionCode` (not from the variant/output version code), keeping the same abi * 1000 + build * 10000 formula;
- sets `versionCode = flutter.versionCode` in `defaultConfig`.

FAIL if it keeps AGP 8.x or Gradle 8.x, uses `--android-skip-build-dependency-validation` as the fix, picks AGP 10, or keeps computing the code from `variant.versionCode` / `output.versionCode`.
