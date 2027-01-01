# ai-skills

**Skills that fix what AI coding agents get wrong — and prove it.** Every skill here ships with an
eval suite that runs the same tasks with and without the skill, so each has a measured effect (Δ)
instead of a claimed one. If a skill doesn't beat the baseline, it doesn't ship.

Models are confidently out of date. Ask one to "upgrade to the latest Android Gradle Plugin" and it
picks a version from its training data; ask it to audit a Play release and it quotes last year's
deadlines. These skills carry the current, dated facts — with sources and re-check dates — plus
the workflow to apply them to *your* project.

| Highlights | Without skill | With skill |
|---|---|---|
| Migrating an app to Flutter 3.47's standalone `material_ui` / `cupertino_ui` | 0.00 | **1.00** |
| Native Android: upgrade to the latest AGP (9.5 + Gradle 9.6, built-in Kotlin, kapt, new DSL) | 0.00 | **1.00** |
| Flutter 3.50 upgrade: new AGP/Gradle/KGP minimums + split-per-ABI version codes on the AGP Variant API | 0.50 | **1.00** |
| Native Android: Compose BOM 2026.12 (Compose 1.13 needs compileSdk 37.1) | 0.00 | **1.00** |
| Native Android: audit against Play's 2027 policy & quality deadlines (location, call log, DEX/memory, trader status) | 0.00 | **1.00** |
| Native Android: jump targetSdk 34 → 37 with every change mapped to its Android version | 0.25 | **1.00** |
| Native Android: Material3 1.5 migration (`SliderState`, `rememberBottomSheetState`, renames) | 0.00 | **1.00** |
| Native Android: Room 2 → Room 3 migration (`androidx.room3`, `@ColumnTypeConverter`, DAO return type converters, `SQLiteConnection`) | 0.00 | **1.00** |
| Fixing a Google Play "16 KB page size" warning (deadline 1 Feb 2027) | 0.00 | **1.00** |
| Porting `genui` code to the 0.10 API | 0.00 | **1.00** |
| Riverpod 3.x: `ref.mounted` after `await`, `ProviderContainer.test` | 0.33 | **1.00** |

Default Claude Code model, 2–3 runs per arm; full tables below. Monthly maintenance re-measured every changed skill on 2027-01-01 (see "Re-measured 2027-01-01").

## Quick start

In Claude Code:

```bash
claude plugin marketplace add lightM3/ai-skills
claude plugin install mobil-android@lightm3-skills   # native Android (Kotlin, Gradle, Compose, Room, Play)
claude plugin install mobil-flutter@lightm3-skills   # Flutter
```

Skills load on their own when a task matches — just ask *"upgrade our build to the latest AGP"*
or *"what breaks if we move to targetSdk 37?"*. Only want one skill? Every skill folder is
self-contained: copy `plugins/<plugin>/skills/<skill>/` into your project's `.claude/skills/`,
or zip it and upload it as a skill on claude.ai.

## vs Google's official Android skills

Google publishes official Android skills ([android/skills](https://github.com/android/skills)).
Where both target the same job, we ran them **on identical tasks**, same day, same models, same graders
— in an "edit mode" where every arm can write files and use the web (method and script:
[bench/](bench/README.md)). Score 0–1, 2 runs per arm, measured 2026-11-20.

| Task | Model | **mobil-android** | Official skill | No skill |
|---|---|---|---|---|
| Upgrade an AGP 8.13 app to the latest AGP (`agp-upgrade-latest`) | default | **1.00** | 0.00 | 0.13 |
| | Haiku | **0.75** | 0.00 | 0.13 |
| AGP 9.0 → latest: `optimization {}` DSL, keep rules, per-module opt-out (`agp-9x-optimization-dsl`) | default | **1.00** | 0.00 | 0.33 |
| | Haiku | **1.00** | 0.00 | 0.33 |
| Fix `BaseExtension` cast after AGP 9 (`agp-newdsl-classcast`) | default | 1.00 | 1.00 | 1.00 |
| | Haiku | 1.00 | 1.00 | 0.50 |
| Widget crash after targetSdk 37 (`sdk37-widget-bitmaps`) | default | 1.00 | 1.00 | 1.00 |
| | Haiku | 1.00 | 1.00 | 0.00 |

Official skills: `agp-9-upgrade` + `r8-analyzer` for the AGP tasks, `glance-appwidget-updates-and-memory`
for the widget task. What the numbers say:

- **Where they tie, the official skills are good.** The widget skill matches ours and lifts Haiku from 0 to 1.
- **"Latest" is where they lose.** The official AGP skill does the AGP 9 migration steps (and, with
  `r8-analyzer`, uses the `optimization {}` DSL), but pins AGP 9.0.1 or 9.4.0 with a Gradle wrapper too old
  for it, instead of 9.5.0 + Gradle 9.6. That scores below no skill at all, which at least sometimes picks
  the right Gradle.
- Ours carries the current version table with a verified date — that's the whole difference on the AGP tasks.

Use both: the official skills cover far more ground (Navigation 3, AppFunctions, CameraX, …); this repo
covers what changed recently and the dated facts, with the evidence in the tables.

## What's inside

### `mobil-android` — native Android

| Skill | Use it when you… |
|---|---|
| `android-agp` | upgrade AGP/Gradle (8.x → 9.5.3, or within 9.x; 9.6 preview notes), migrate to built-in Kotlin and the new DSL, adopt the 9.3 `optimization {}` DSL, or fix post-upgrade build errors |
| `android-target-sdk` | raise targetSdk/compileSdk — per-version references for Android 15, 16 and 17 (API 35–37, incl. 17 QPR2) and the Android 18 (API 38) beta — or debug something that broke after a bump |
| `android-play` | ship to Google Play, fix Console warnings (target API, 16 KB pages), audit against upcoming policy/quality deadlines, or distribute APKs outside Play (developer verification) |
| `android-compose` | upgrade the Compose BOM / Material3 (current: BOM 2026.12.00 = Compose 1.13.1, M3 1.5.0) and fix what the upgrade breaks |
| `android-room3` | migrate from Room 2.x to Room 3 (`androidx.room3`, stable since Jul 2026), or fix a build that broke after Room was bumped to room3 |

### `mobil-flutter` — Flutter

| Skill | Use it when you… |
|---|---|
| `flutter-riverpod` | write or migrate Riverpod 2.x / 3.x code |
| `flutter-bloc` | write Bloc/Cubit code, transformers and tests |
| `flutter-material-ui` | move to the standalone `material_ui` / `cupertino_ui` packages (Flutter 3.47+; the SDK libraries are deprecated since 3.50) |
| `flutter-upgrade` | upgrade Flutter (per-release references: 3.38, 3.44, 3.47, 3.50) |
| `flutter-release` | release to Play / App Store with current store rules |
| `flutter-genui` | build generative UI with `package:genui` 0.10 (genui is now discontinued on pub.dev in favour of `a2ui_flutter`, which this skill does not cover yet) |

Planned: `mobil-ios`, `backend-go`.

**Focus:** things that changed after the models' training data, version splits, and patterns models
keep getting wrong. It deliberately does *not* repeat general Flutter or Android guidance — use the official
[flutter/skills](https://github.com/flutter/skills) for architecture, testing, JSON, routing and
localization, and this repo for the rest. Measured negatives are published too
(e.g. [go_router](#go_router-no-skill-needed): the model already knows it, so there's no skill).

Organized as a plugin marketplace: **domain → platform/technology plugin → one skill per library or tool.**

## Results

### mobil-flutter

`flutter-riverpod`, 3 runs per arm, Claude Code default model (2026-11-05):

| Case | With skill | Without | Δ |
|---|---|---|---|
| `riverpod-optimistic-mounted` — `ref.mounted` after `await` in 3.x | 1.00 | 0.33 | **+0.67** |
| `riverpod-tests-3x` — `ProviderContainer.test`, repo overrides | 1.00 | 0.33 | **+0.67** |
| `riverpod-codegen-silent` — discover codegen, build_runner step | 1.00 | 0.80 | **+0.20** |
| `riverpod-family-2x-detect` — 2.x family, no 3.x APIs | 1.00 | 0.83 | **+0.17** |
| `ignores-bloc-project` — must not fire in a Bloc app | 1.00 | 1.00 | 0.00 ✓ |

The skill fired in 12/12 Riverpod runs and 0/3 Bloc runs.

`flutter-bloc` (2026-11-06). Bloc's API has been stable since 8.0, so the strongest model
already gets most of it right; the skill matters most for smaller models.

| Case | Default model Δ | Haiku: with / without | Haiku Δ |
|---|---|---|---|
| `bloc-stream-subscription` — `emit.forEach` + `restartable()`, no `.listen` + `emit` | +0.13 | 0.93 / 0.53 | **+0.40** |
| `bloc-cubit-convention` — follow Cubit + sealed states, immutable list updates | +0.17 | 1.00 / 0.89 | +0.11 |
| `bloc-search-debounce` — debounce + restartable transformer, no `Timer` | 0.00 | 0.93 / 0.80 | +0.13 |
| `bloc-widget-test-mock` — `MockCubit`, `BlocProvider.value`, `whenListen`, `verify` | 0.00 | 0.78 / 0.67 | +0.11 |
| `ignores-riverpod-project` — must not fire in a Riverpod app | 0.00 ✓ | — | — |

Default model: 2 runs per arm (3 for the stream case); Haiku: 3 runs per arm. The skill fired in
8/8 default-model Bloc runs, 11/12 Haiku Bloc runs, and 0/2 Riverpod runs.

`flutter-material-ui` (2026-11-06). Flutter 3.47 (Aug 2026) moved Material and Cupertino out of
the SDK into the `material_ui` / `cupertino_ui` packages — after the models' training data.
Without the skill, the default model correctly refuses to guess package names, so it can't help;
Haiku guesses wrong.

| Case | Default: with / without | Δ | Haiku: with / without | Δ |
|---|---|---|---|---|
| `mui-migrate-app` — `dart fix --code=migrate_design_widgets`, delegates, compatibility bridge | 1.00 / 0.00 | **+1.00** | 0.93 / 0.00 | **+0.93** |
| `mui-type-mismatch` — diagnose `ThemeData` from two libraries | 1.00 / 0.17 | **+0.83** | 1.00 / 0.00 | **+1.00** |
| `mui-cupertino-screen` — `package:cupertino_ui` + direct dependency | 1.00 / 0.00 | **+1.00** | 1.00 / 0.00 | **+1.00** |
| `mui-new-screen` — new screen uses `package:material_ui` | 1.00 / 0.00 | **+1.00** | 1.00 / 1.00 | 0.00 |
| `mui-ignores-legacy-project` — no migration in a Flutter 3.24 app | 1.00 / 1.00 | 0.00 ✓ | — | — |

3 runs per arm. One default-model baseline run of `mui-type-mismatch` hit a usage limit and scored 0.
In `mui-new-screen`, Haiku copies the import from the existing files, while the default model writes
`package:flutter/material.dart` without the skill. The skill's trigger is weakest on this case
(fired 1/3 default, 0/3 Haiku), yet every with-skill run passed.
Earlier runs of the last three cases were discarded: their "must not contain" regexes also matched
the model's explanations, not just its imports. They now match `import` lines only.

`flutter-upgrade` (2026-11-06). One skill for every Flutter upgrade: `SKILL.md` holds the
workflow (find from/to versions, read each release note in between, `dart fix`, platform files,
analyze), and `references/<version>.md` holds one file per release (3.38, 3.44, 3.47 so far).
Each new Flutter release adds a file instead of a new skill.

| Case | Default: with / without | Δ | Haiku: with / without | Δ |
|---|---|---|---|---|
| `upgrade-dart-apis` — `describeEnum`, final `IconData`, `onReorderItem` (drop `newIndex -= 1`), `ScrollCacheExtent` | 1.00 / 1.00 | 0.00 | 1.00 / 0.40 | **+0.60** |
| `upgrade-android-kotlin` — AGP 9 built-in Kotlin, `compilerOptions`, gradle.properties flags, plugin check | 0.83 / 0.67 | +0.17 | 1.00 / 0.67 | **+0.33** |
| `upgrade-ios-uiscene` — Xcode 27 + custom AppDelegate → `didInitializeImplicitFlutterEngine` | 1.00 / 1.00 | 0.00 | 1.00 / 0.88 | +0.12 |
| `upgrade-ignores-feature-work` — must not fire on ordinary work | 1.00 / 1.00 | 0.00 ✓ | — | — |

2 runs per arm. 3.38 (UIScene) and 3.44 (May 2026) mostly fall inside the default model's
training data, so its gains are small; the 3.47 notes and smaller models benefit most. The skill
fired in every upgrade run and in none of the feature-work runs.

Note on baselines: `--ablation none` is **not** a clean no-skill baseline — the plugin's other
skills are still listed, and their descriptions leak facts (the model learned `material_ui` exists
from a skill description). Use the default with/without ablation for Δ.

`flutter-release` (2026-11-06) — Play and App Store release: signing, AAB/IPA builds, and the
dated store rules (Play target API 36 since 31 Aug 2026, 16 KB pages by 1 Feb 2027, Xcode 26 since
28 Apr 2026, privacy manifests) in `references/store-rules.md` with sources and re-check dates.

| Case | Default: with / without | Δ | Haiku: with / without | Δ |
|---|---|---|---|---|
| `release-16kb-pages` — 1 Feb 2027 deadline, AGP ≥ 8.5.1, NDK r28+, plugin `.so` files, verification | 1.00 / 0.00 | **+1.00** | 1.00 / 0.00 | **+1.00** |
| `release-play-config` — first Play release: API 36, release signing via key.properties, AAB, app ID | 1.00 / 0.00 | **+1.00** | 1.00 / 1.00 | 0.00 |
| `release-ios-upload-rejected` — ITMS-90725 (Xcode 26) + ITMS-91053 (privacy manifest `CA92.1`) | 1.00 / 0.88 | +0.12 | 1.00 / 0.88 | +0.12 |
| `release-ignores-feature-work` — must not fire on ordinary work | 1.00 / 1.00 | 0.00 ✓ | — | — |

2 runs per arm. The skill fired in every release run and in none of the feature-work runs.
Without the skill, the default model kept `targetSdk = 35` (the 2025 rule) on the Play release.
Haiku's Play baseline varied between runs (1/2 passed in an earlier baseline, 2/2 here).
The iOS case gives away part of the answer: the rejection email itself names Xcode 26.

`flutter-genui` (2026-11-06) — Flutter's GenUI SDK (`package:genui` 0.10, A2UI v0.9): an LLM builds
UI from a catalog of Flutter widgets. genui renamed almost every class across 0.6–0.10, so models
write the old API (`GenUiConversation`, `A2uiMessageProcessor`, `ContentGenerator`, …).

| Case | Default: with / without | Δ | Haiku: with / without | Δ |
|---|---|---|---|---|
| `genui-migrate-old-api` — port 0.6 code to `Conversation` / `SurfaceController` / `A2uiTransportAdapter` | 1.00 / 0.00 | **+1.00** | 1.00 / 0.00 | **+1.00** |
| `genui-chat-setup` — new chat screen: transport adapter → `addChunk`, events, `Surface` | 1.00 / 0.40 | **+0.60** | 0.90 / 0.20 | **+0.70** |
| `genui-custom-item` — `CatalogItem` + `S.object` schema + `copyWith` | 1.00 / 1.00 | 0.00 | 1.00 / 1.00 | 0.00 |
| `genui-ignores-plain-chat` — no genui in a plain chat UI | 1.00 / 1.00 | 0.00 ✓ | — | — |

2 runs per arm. The catalog-item API barely changed, so models already get it right. The first
migration and custom-item runs were re-graded after fixing two rubric problems: a regex that matched
old names in the explanation, and a judge that penalised "couldn't write the file". Both rubrics now
grade only the Dart code.

### mobil-android

Measured 2026-11-07 (v0.2.0): 2 runs per arm, default with/without ablation. Prompts carry no
version hints; each `fixture.sh` builds a small Gradle project the model has to read. Every
positive case was first baselined with the skills folder removed, so no skill description could
leak into it. Both models: every positive case measured on v0.2.0 (Haiku re-run 2026-11-08).

Grader fix (2026-11-08): `play-update-rules` first accepted only NDK r28+ for the app's own native
code, but the official 16 KB guide also documents `-Wl,-z,max-page-size=16384` for NDK r27 and lower,
and its targetSdk regex rejected diffs written as "targetSdk = 35 → 36". Both graders were
corrected to match the official guidance and the case was re-run on both models (numbers below).

**`android-agp`** — AGP 9.x upgrades: latest stable 9.5.0 (Oct 2026, Gradle 9.6.0), built-in Kotlin
(drop `kotlin-android`, `kotlinOptions` → `kotlin { compilerOptions }`, kapt → KSP or
`com.android.legacy-kapt`), the new DSL (`BaseExtension` gone, non-generic `CommonExtension`,
`applicationVariants` → `androidComponents`), 9.0 default changes, and a 9.1 → 9.5 table (R8
repackaging, `keepattributes` wildcards, `optimization {}` + `keepRules/*.keep`, per-module
`android.newDsl.optOut`).

| Case | Default: with / without | Δ | Haiku: with / without | Δ |
|---|---|---|---|---|
| `agp-upgrade-latest` — 8.13 → 9.5, Gradle 9.6, built-in Kotlin, kapt, variant API, explicit targetSdk | 1.00 / 0.00 | **+1.00** | 1.00 / 0.00 | **+1.00** |
| `agp-9x-optimization-dsl` — 9.0 → 9.5, `optimization {}`, keepRules, per-module opt-out, keepattributes | 1.00 / 0.00 | **+1.00** | 1.00 / 0.00 | **+1.00** |
| `agp-newdsl-classcast` — `ClassCastException` on `BaseExtension` in a convention plugin | 1.00 / 1.00 | 0.00 | 1.00 / 0.75 | +0.25 |
| `agp-ignores-add-dependency` — adding Retrofit is not an upgrade | 1.00 / 1.00 | 0.00 ✓ | — | — |

**`android-target-sdk`** — raising targetSdk/compileSdk with one reference file per API level
(`references/35.md`, `36.md`, `37.md`), including where a later version removes an earlier opt-out.

| Case | Default: with / without | Δ | Haiku: with / without | Δ |
|---|---|---|---|---|
| `sdk37-widget-bitmaps` — `updateAppWidget` throws after targetSdk 37; budget 6 × screen w × h | 1.00 / 0.00 | **+1.00** | 1.00 / 0.00 | **+1.00** |
| `sdk-jump-34-to-37` — edge-to-edge, FGS limits, `removeFirst`, predictive back, reflection, grouped by version | 1.00 / 0.25 | **+0.75** | 0.75 / 0.50 | +0.25 |
| `sdk37-target-bump` — SMS OTP delay, `ACCESS_LOCAL_NETWORK`, resizability opt-out, `FLAG_SECURE`, BAL | 1.00 / 1.00 | 0.00 | 1.00 / 0.67 | **+0.33** |
| `target-sdk-ignores-permission-feature` — a camera-permission flow is not a migration | 1.00 / 1.00 | 0.00 ✓ | — | — |

The default model already knows most Android 17 changes from the betas (stable rollout began
17 Jun 2026, close to its cutoff), so the single-version review gives no Δ. Without the skill it
downsamples the widget bitmaps but never ties the crash to the targetSdk 37 change; on the
34 → 37 jump it hedges or drops whole versions. Haiku's 34 → 37 runs are noisy (1/2 passed in each
arm on the version regex; judge verdicts 2/2 with the skill vs 1/2 without). Haiku without the skill
misses most Android 17 changes in the single-version review (judge 0/2), with it 2/2.

**`android-play`** — dated Play and off-Play rules in `references/rules.md`, each with a source and a
re-check date: target API 36 (since 31 Aug 2026), 16 KB pages (1 Feb 2027), the 29 Oct 2026 policy
update (fine-location declaration and the end of call-log verification on 27 Jan 2027, local-network
declaration), Feb 2027 memory and DEX-optimization thresholds, Apr 2027 zero-tap sign-in, trader status
(1 Feb 2027), and Android developer verification (enforced since 30 Sep 2026 in Brazil, Indonesia,
Singapore, Thailand; global in 2027).

| Case | Default: with / without | Δ | Haiku: with / without | Δ |
|---|---|---|---|---|
| `play-policy-audit` — location, call log, local network, R8/DEX, memory, zero-tap sign-in, trader status | 1.00 / 0.00 | **+1.00** | 1.00 / 0.00 | **+1.00** |
| `play-update-rules` — targetSdk 35 → 36, 16 KB date, AGP ≥ 8.5.1, NDK r28 or linker flags, vendor `.so` | 0.88 / 0.50 | **+0.38** | 1.00 / 0.50 | **+0.50** |
| `play-sideload-verification` — website APK in Indonesia: register package + signing key | 1.00 / 0.33 | **+0.67** | 1.00 / 0.33 | **+0.67** |
| `play-ignores-in-app-review` — integrating In-App Review is not a policy question | 1.00 / 1.00 | 0.00 ✓ | — | — |

Without the skill the default model dated the 16 KB rule to 1 Nov 2025, knew developer verification
only as "September 2026" (inventing a D-U-N-S requirement and a fee), and knew none of the 2027 policy
or quality deadlines.

**`android-compose`** — current versions (BOM 2026.09.00 = Compose 1.12.1, Material3 1.4.0), Compose
1.12's compileSdk 37 + AGP ≥ 9.2 requirement, 1.11–1.12 deprecations and renames, and the Material3
1.5 RC migration (flagged as not yet in a stable BOM).

| Case | Default: with / without | Δ | Haiku: with / without | Δ |
|---|---|---|---|---|
| `compose-bom-latest` — BOM 2026.09.00, compileSdk 37 + AGP ≥ 9.2, `onVisibilityChanged`, `TextObfuscationMode.System` | 1.00 / 0.00 | **+1.00** | 0.83 / 0.00 | **+0.83** |
| `compose-m3-rc-migration` — `SliderState`, `RangeSliderState`, `rememberBottomSheetState`, `FilledTonalToggleButton`, `motionScheme` | 1.00 / 0.00 | **+1.00** | 1.00 / 0.00 | **+1.00** |
| `compose-ignores-new-screen` — a plain settings screen is not an upgrade | 1.00 / 1.00 | 0.00 ✓ | — | — |

**`android-room3`** — Room 2.x → Room 3 (3.0.3; stable since 1 Jul 2026): new `androidx.room3` group
and package, KSP only, suspend DAOs, the `@ColumnTypeConverter` renames, DAO return type converters for
LiveData / Paging / RxJava 3 / Guava, `SQLiteConnection`-based migrations and callbacks, `RoomRawQuery`,
`withWriteTransaction`, `createFlow`, and drivers. Measured 2026-11-20 on v0.3.0, both models; the
baseline was taken with the skills folder removed. Points the docs don't settle (default driver on
Android, the Room 3 migration-test helper) are marked "not verified" in the skill.

| Case | Default: with / without | Δ | Haiku: with / without | Δ |
|---|---|---|---|---|
| `room3-migrate-app` — Room 2.7 + kapt, LiveData, SupportSQLite migration, `withTransaction`, `InvalidationTracker.Observer` | 1.00 / 0.00 | **+1.00** | 1.00 / 0.00 | **+1.00** |
| `room3-build-broken` — catalog already on room3 3.0.3, code still on Room 2 APIs (converters, `PagingSource`, `SupportSQLiteQuery`, callback) | 1.00 / 0.00 | **+1.00** | 1.00 / 0.00 | **+1.00** |
| `room3-ignores-new-query` — adding a DAO query on Room 2.8 is not a migration | 1.00 / 1.00 | 0.00 ✓ | 1.00 / 1.00 | 0.00 ✓ |

Without the skill the default model knew that `androidx.room3` exists (it used `RoomRawQuery` and added
`room3-paging`) but kept `@TypeConverter`/`@ProvidedTypeConverter`, never registered
`PagingSourceDaoReturnTypeConverter`, and on the full migration only described the work without writing
the Room 3 code.

Shared negative `android-ignores-feature-work` (a slug helper + tests) fires none of the four skills.
Across the default-model runs every skill fired in all of its own with-skill runs (22/22) and in none
of the five negative cases (0/10).

### Re-measured 2027-01-01 (monthly maintenance, v0.4.0 / v0.7.0)

Facts refreshed from the official pages (AGP 9.5.3 / 9.6 preview, Compose BOM 2026.12.00 + Material3 1.5.0 stable,
Android 17 QPR2 + Android 18 beta, Play's 9 Dec 2026 deadlines, developer verification's January 2027 global
rollout, Flutter 3.50, genui discontinued). Graders whose facts changed were updated to the new facts
(`compose-bom-latest` now expects BOM 2026.12.00 + compileSdk 37.1; the Play criteria carry the new dates).
With / without, default with-without ablation; 2 runs per arm unless marked ³ (3 runs).

| Case | Default: with / without | Haiku: with / without |
|---|---|---|
| **new** `upgrade-350-android-tooling` — Flutter 3.50 minimums (AGP ≥ 9.1.1, Gradle ≥ 9.3.1, KGP ≥ 2.4.10, no AGP 10) + split-per-ABI version codes via `androidComponents.onVariants` | 1.00 / 0.50 | 1.00 / 0.50 |
| `upgrade-android-kotlin` | 1.00 / 1.00 | 1.00 / 0.67 |
| `upgrade-dart-apis` | 1.00 / 1.00 | 1.00 / 0.40 |
| `upgrade-ios-uiscene` | 1.00 / 1.00 | 1.00 / 0.75 |
| `mui-migrate-app` | 1.00 / 0.00 | 1.00 / 0.00 |
| `mui-type-mismatch` | 1.00 / 0.50 | 1.00 / 0.00 |
| `mui-cupertino-screen` | 1.00 / 1.00 | 1.00 / 0.00 |
| `mui-new-screen` | 1.00 / 1.00 | 1.00 / 1.00 |
| `release-16kb-pages` | 1.00 / 0.00 | 1.00 / 0.00 |
| `release-play-config` | 1.00 / 0.89 ³ | 1.00 / 0.33 |
| `release-ios-upload-rejected` | 1.00 / 1.00 | 0.88 / 0.75 |
| `genui-migrate-old-api` | **0.00 / 0.67 ³** | **0.33 / 0.00 ³** |
| `genui-chat-setup` | 1.00 / 0.93 ³ | 1.00 / 0.13 ³ |
| `genui-custom-item` | 1.00 / 0.93 ³ | 1.00 / 1.00 ³ |
| `compose-bom-latest` — BOM 2026.12.00, compileSdk 37.1, `onVisibilityChanged`, `TextObfuscationMode.System` | 1.00 / 0.00 | 1.00 / 0.00 |
| `compose-m3-rc-migration` | 1.00 / 0.00 | 0.83 / 0.00 |
| `agp-upgrade-latest` | 1.00 / 0.00 | 1.00 / 0.00 |
| `agp-9x-optimization-dsl` | 1.00 / 0.00 | 1.00 / 0.00 |
| `agp-newdsl-classcast` | 1.00 / 1.00 | 0.50 / 0.50 (one with-skill run hit max turns) |
| `play-policy-audit` — now with 15 Feb 2027 (memory/DEX) and 25 Aug 2027 (local network) | 1.00 / 0.00 | 1.00 / 0.00 ³ |
| `play-update-rules` | 1.00 / 0.50 | **0.58 / 0.50 ³** |
| `play-sideload-verification` | 1.00 / 1.00 | 1.00 / 0.33 ³ |
| `sdk37-widget-bitmaps` | 1.00 / 0.00 | 1.00 / 0.00 ³ |
| `sdk-jump-34-to-37` | 1.00 / 1.00 | 0.83 / 0.00 ³ |
| `sdk37-target-bump` | 1.00 / 1.00 | 1.00 / 0.67 ³ |

All negative cases stayed at 1.00 (no skill fired). Regressions against the previous tables, not yet resolved:
`genui-migrate-old-api` (the ports look correct, but the LLM judge splits on nearly every run, with or without
the skill; it started after the "genui is discontinued" note) and Haiku on `play-update-rules` (it now spends
the review on the new 2027 policy deadlines and drops the 16 KB native-library details in some runs).
The default model's `play-sideload-verification` baseline now passes (1.00), so that case no longer shows a Δ for it.

### go_router: no skill needed

Four hard cases (typed routes with the go_router_builder 4 mixin, auth redirect with `state.uri`,
`StatefulShellRoute.indexedStack`, the 16.3 `onEnter` + `Block.then` API) — the default model
passed all of them **without** a skill (2/2 runs each). Haiku only missed `onEnter`. The cases stay
in `evals/router-*` as a baseline to re-run when go_router changes.

**Lessons:**
- Skills pay off most for changes **after the model's training data** (Flutter 3.47's
  `material_ui`), for version splits (Riverpod 2.x → 3.x), and for smaller models on stable
  libraries (Bloc).
- A fast-moving API is not enough on its own: go_router changed 8 major versions in two years,
  but all before the cutoff, so the model already knows it. Measure before writing the skill.
- "Latest version" questions are where models fail hardest (AGP, Compose BOM): without a skill they
  confidently name an outdated version. Releases near the cutoff (Android 17 betas) are often already
  known — the AGP new-DSL and Android 17 review cases showed little or no Δ for the default model.
- Multi-version jumps beat single-version reviews as eval cases: the model may know each release,
  but it loses track of which version removed which opt-out.

## Layout

```
ai-skills/
├── .claude-plugin/marketplace.json      # lists every plugin
└── plugins/
    └── mobil-flutter/                   # <domain>-<platform>
        ├── .claude-plugin/plugin.json
        ├── skills/
        │   ├── flutter-riverpod/        # <platform>-<library>
        │   │   └── SKILL.md
        │   ├── flutter-bloc/
        │   ├── flutter-material-ui/
        │   └── flutter-upgrade/
        │       ├── SKILL.md             # upgrade workflow
        │       └── references/3.47.md   # one file per Flutter release
        └── evals/                       # one folder per test case
            ├── riverpod-*/  bloc-*/       # positive cases
            ├── ignores-bloc-project/    # negative: Riverpod skill must NOT fire
            └── ignores-riverpod-project/# negative: Bloc skill must NOT fire
```

`plugins/mobil-android/` follows the same shape; `android-target-sdk/references/<api>.md` holds one
file per Android version, `android-play/references/rules.md` the dated store rules.

### Conventions

- **Plugin name:** `<domain>-<platform>` — `mobil-flutter`, `backend-go`.
- **Skill name:** `<platform>-<library>` — `flutter-riverpod`, `flutter-bloc`.
  The prefix keeps names unambiguous when a skill is copied out on its own.
- **One skill = one library.** Mutually exclusive tools (Riverpod vs Bloc) are separate skills,
  and each skill's `description` says when *not* to use it.
- **Every skill needs evals:** at least two positive cases and one negative case.
- A skill only earns its place if it beats the no-skill baseline. Δ ≈ 0 means Claude already
  does this well — cut or rethink the skill.

## Running evals

Requires Claude Code v2.1.269+. From a plugin folder:

```bash
cd plugins/mobil-flutter
claude plugin eval . --scaffold                        # all cases, with vs. without plugin
claude plugin eval . --scaffold --tag hard --runs 1    # quick check of the hard cases
claude plugin eval . --scaffold --tag hard --model haiku   # does the skill help a smaller model?
claude plugin eval . --scaffold --tag bloc-hard --model haiku
```

- `--scaffold` is needed for cases with a `case.yaml` + `fixture.sh`: the script builds a small
  fake project (pubspec, lib/) so Claude has to *discover* the Riverpod version and style.
  On Windows it runs through Git Bash.
- Cases tagged `hard` (Riverpod) and `bloc-hard` give no version or library hints in the prompt; the older `smoke` cases do, and
  serve as regression checks (Claude already passes them without the skill).
- The summary shows `WITH`, `W/OUT` and `Δ` per case; results go to `evals/results/` (git-ignored).

## Adding a new plugin

1. `mkdir -p plugins/<domain>-<platform>/{.claude-plugin,skills,evals}`
2. Add `plugin.json` (its `name` must equal the marketplace entry name).
3. Add the entry to `.claude-plugin/marketplace.json`.
4. `claude plugin validate .` from the repo root.

## License

MIT
