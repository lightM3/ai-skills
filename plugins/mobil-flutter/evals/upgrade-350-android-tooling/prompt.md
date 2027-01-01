---
description: "Flutter 3.50 upgrade (pubspec >=3.50.0) of an app still on AGP 8.11.1 / Gradle 8.14 / KGP 2.2.20 with a legacy applicationVariants split-per-ABI versionCode block. Expect the 3.50 minimums (AGP >= 9.1.1, ideally 9.3.1; Gradle >= 9.3.1, ideally 9.5.0; KGP >= 2.4.10 or built-in Kotlin), no AGP 10, and the Variant API versionCode migration: defaultConfig versionCode = flutter.versionCode + androidComponents.onVariants with output.versionCode.set(...flutter.versionCode...)."
tags: [flutter-upgrade, upgrade-hard, v350]
max_turns: 14
allowed_tools: [Read, Glob, Grep, Skill]
---

We just moved the team to the newest Flutter stable. Now `flutter build apk --split-per-abi` stops right away with an error about our Android build tooling, and once that's sorted we need each ABI's version code to stay exactly what it was before the upgrade (Play rejects anything else). Fix the Android project properly — no bypass flags. Show every changed file.
