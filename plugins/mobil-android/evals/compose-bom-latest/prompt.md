---
description: Compose app on BOM 2025.08, AGP 9.1, compileSdk 36, using onFirstVisible and TextObfuscationMode.Default. Expect BOM 2026.12.00 (Compose 1.13.1 / M3 1.5.0), compileSdk 37.1 (minorApiLevel = 1) + AGP >= 9.2 requirement, onVisibilityChanged, TextObfuscationMode.System.
tags: [android-compose, android-hard]
max_turns: 14
allowed_tools: [Read, Glob, Grep, Skill]
---

Upgrade Jetpack Compose in this app to the latest stable BOM and fix anything in our code or build that the upgrade breaks or deprecates. Show every changed file.
