---
name: android-compose
description: Upgrading Jetpack Compose (the Compose BOM, compose-ui/foundation, material3) to a newer or the latest release, fixing compile errors or deprecations after a Compose bump, or asking which Compose/Material3 version is current or what changed in Compose 1.11–1.13 / Material3 1.4–1.5 (FlexBox, Grid, onFirstVisible, onFocusedBoundsChanged, TextObfuscationMode, meshGradient, compileSdk 37.1, Slider/BottomSheet state APIs). Holds the current version numbers and their build requirements. Not for writing ordinary Compose screens with stable APIs.
---

# Jetpack Compose upgrades

Current versions are newer than the model's training data. **Use these, not remembered ones**
(verified 2027-01-01 on developer.android.com/jetpack/androidx/releases/compose, the BOM mapping
page developer.android.com/develop/ui/compose/bom/bom-mapping and the Compose November '26 release blog;
re-check after 2027-02-28 — a new BOM ships roughly monthly):

| | Stable | Next |
|---|---|---|
| Compose BOM | **2026.12.00** → Compose 1.13.1 + material3 1.5.0 (previous: 2026.11.01 = 1.13.0, 2026.09.00 = 1.12.1). The per-row mapping of 2026.12.00 is *not verified* row by row — check the BOM mapping page if a specific artifact version matters | — |
| ui / foundation / runtime / animation | **1.13.1** (2 Dec 2026; 1.13.0: 18 Nov 2026) | 1.14.0-alpha03 (16 Dec 2026) |
| material3 | **1.5.0** (18 Nov 2026, stable) | 1.6.0-alpha03 (16 Dec 2026) |
| compose.compiler (old artifact) | unused — Kotlin 2.x uses the `org.jetbrains.kotlin.plugin.compose` Gradle plugin | |

## Build requirements

- **Compose 1.13 (BOM 2026.11.01 / 2026.12.00) compiles against API 37.1 and its libraries need Kotlin 2.2+.**
  So upgrading the BOM means compileSdk **37 with minor API level 1** (targetSdk may stay):

  ```kotlin
  android {
      compileSdk {
          version = release(37) { minorApiLevel = 1 }   // 37.1 (Android 17 QPR1); 37.2 = QPR2 also works
      }
      defaultConfig { targetSdk = 36 }                  // targetSdk is unaffected (stays a whole API level)
  }
  ```
  Plain `compileSdk = 37` is not enough for 1.13 (AAR metadata check fails).
- AGP: Compose 1.12 already needed **AGP ≥ 9.2.0**; keep at least that. The exact minimum AGP for
  compileSdk 37.1 is *not verified here* — use the latest stable (9.5.3 with Gradle 9.6.0, see the
  android-agp skill if present) and say so.
- Use the BOM, not per-artifact versions: `platform("androidx.compose:compose-bom:2026.12.00")`
  or catalog `composeBom = "2026.12.00"`.
- Staying on Compose 1.12 (BOM 2026.09.00) only needs compileSdk 37 + AGP ≥ 9.2.

## Breaking changes & deprecations to fix when upgrading

### Foundation 1.11 (22 Apr 2026)
- **`Modifier.onFirstVisible()` deprecated** (it can fire again each time the item re-enters the viewport).
  Replace with `Modifier.onVisibilityChanged { visible -> ... }` and track "already logged" yourself
  (e.g. `var logged by rememberSaveable { mutableStateOf(false) }`, or dedupe by id in the ViewModel /
  analytics layer — preferable inside lazy lists, where item state is disposed when scrolled away).
- Trackpad `PointerEventType.Pan`/`Scale` split into `PanStart/PanMove/PanEnd`, `ScaleStart/ScaleChange/ScaleEnd`.
- New: **FlexBox** (`FlexBox`, `FlexBoxConfig`, `Modifier.flex`) — superset of Row/Column/FlowRow with grow/shrink;
  items that can't shrink overflow (use `Modifier.clipToBounds()`). **Grid** (non-lazy 2D, `Modifier.gridItem()`,
  `GridTrackSize.Fixed/Percentage/Flex/MinMax`) is `@ExperimentalGridApi`. `Modifier.scrollIndicator`,
  `Modifier.visible`, experimental Style API.

### UI / Foundation 1.12 (12 Aug 2026)
- **`TextObfuscationMode.Default` renamed to `TextObfuscationMode.System`**; `BasicSecureTextField` defaults to
  `System` (the platform's default behavior — exact semantics not verified here; Android 17 itself hides password
  characters typed on physical keyboards).
  `RevealLastTyped` now always reveals the last typed character.
- `Modifier.meshGradient` removed → `Modifier.paint(MeshGradientPainter(...))`.
- Style API helpers in `StyleScope` became extension functions → `import androidx.compose.foundation.styles.*`.
- `getSpanStyles` / `getParagraphStyles` take a `TextRange`.
- Removed feature flags: `isNonSuspendingPointerInputInCombinedClickableEnabled` and other
  `ComposeFoundationFlags` fix flags from 1.11 — delete references.
- Interaction sounds (click/navigation) are on by default; opt a subtree out with
  `SoundEffectOnInteraction(enabled = false) { ... }`.
- New: Grid named areas, more `KeyboardType`s (date, time, datetime, signed decimal), downloadable variable
  Google Fonts, wide-color-gamut colors preserved on API 29+, `credentialRequest` semantics for Credential Manager
  autofill (API 34+), `onRootWithViewInteraction` for Espresso interop in tests.

### UI / Foundation 1.13 (18 Nov 2026; 1.13.1 bug fix 2 Dec 2026)
- **`Modifier.onFocusedBoundsChanged` removed in effect** (deprecated in 1.12, no-op in 1.13) → use
  `FocusTargetModifierNode.getFocusedRect()`, `Modifier.onFocusChanged` and `BringIntoViewRequester`.
- Deprecated: value-based `BasicTextField(value, onValueChange)` and Material 2 `TextField` → state-based
  `BasicTextField(state = TextFieldState(...))`; `VisualTransformation` → `OutputTransformation` /
  `InputTransformation`; `InputTransformation.maxLength` → `maxLengthTrim` / `maxLengthReject`;
  `LazyListPrefetchStrategy` / `LazyGridPrefetchStrategy` and cache windows passed via the list/grid state →
  `LazyLayoutCacheWindow` passed to the lazy layout composable.
- Deprecated: `androidx.constraintlayout:constraintlayout-compose` (ConstraintLayout / MotionLayout in Compose)
  and the whole Compose Material 2 library.
- `enableNonScrollCaching` renamed `isNonScrollCachingEnabled`; `FlexBox` (`ExperimentalFlexBoxApi` removed,
  `FlexConfigScope` pixel properties got a `Px` suffix), `Grid` and `LazyLayoutCacheWindow` are stable.
- `PolygonShape` / `MorphPolygonShape` in foundation (`CornerRounding` is top level; `transformed()` /
  `scaledToFit()` → `PolygonShape.transform(...)` / `copy()`).
- Behavior: `Modifier.border` uses a new implementation and the outline bounds; clickables play system
  interaction sounds; `BasicTextField` waits for window focus before starting input; `LinkAnnotation`
  minimum touch target is 0. Temporary `ComposeFoundationFlags` exist to revert some of these.
- New: progressive `Modifier.blur { }` / `BlurRadiusSpec`, `computedStateOf` (recommended over
  `derivedStateOf` in most cases), `CapturedAnimatedVisibility`, stable `DeferredTransition`,
  `TestFailurePolicy` in `ComposeUiTestConfig`. The Styles API is still experimental.

### Material3 1.4.0 — relevant if coming from 1.3
- No longer depends on `material-icons-core` → add it explicitly if you use `Icons.*`
  (`material-icons-extended` is no longer updated; Google recommends Material Symbols vector drawables).
- `TabRow`/`ScrollableTabRow` deprecated → `PrimaryTabRow`/`SecondaryTabRow` (and scrollable variants).
- `NavigationBarItem`/`NavigationRailItem` selected label color changed to `secondary`.
- New: `SecureTextField`, `OutlinedSecureTextField`, `TimePickerDialog`, new `SearchBar` +
  `ExpandedFullScreenSearchBar`/`ExpandedDockedSearchBar` + `SearchBarState`, `Text(autoSize = ...)`.

### Material3 1.5.0 — **stable since 18 Nov 2026** (in BOM 2026.11.01 and later)
Source-breaking changes when coming from 1.4 (or from the 1.5 RCs):
`Slider`/`RangeSlider` stateless overloads deprecated → `Slider(state = SliderState(...))`; `onValueChange` is
now required and moved in the parameter list; `RangeSliderState.activeRangeStart/End` → `startValue/endValue`;
`ModalBottomSheet` / `BottomSheetScaffold` no longer auto-remove the `PartiallyExpanded` anchor — anchors are set
via `rememberBottomSheetState` (the RC notes deprecated `rememberModalBottomSheetState` /
`rememberStandardBottomSheetState` in its favour);
`TopAppBarDefaults` scroll behaviors take a `ScrollableState` and `isAtTop` → `isAtStart`;
`ExposedDropdownMenu` is an extension on `ExposedDropdownMenuBoxScope` (new import; from the RC notes);
`SplitButtonLayout` → `SplitButton`; `TonalToggleButton` → `FilledTonalToggleButton` (from the RC notes);
`LocalMotionScheme` **deprecated** → `MaterialTheme.motionScheme`; non-expressive list items deprecated;
Secure text fields default to `TextObfuscationMode.System`. New `material3-ripple` artifact (replaces
`material-ripple`, inset focus rings). Many Expressive APIs (SplitButton, ButtonGroup, FloatingToolbar,
flexible top app bars, slot SearchBar) lose `@ExperimentalMaterial3ExpressiveApi`; `BottomAppBar`, top app bars,
`SearchBar`, `Slider` and `BasicAlertDialog` are stable.
Material3 1.6.0 alphas (not stable): value-based `TextField` / `OutlinedTextField` overloads deprecated in favour
of `TextFieldState`; `Typography()` emphasized styles change — don't apply unless the user opts in.

#### Material3 1.5 migration snippets (from the release notes)

```kotlin
// Slider: before
var value by remember { mutableFloatStateOf(0.5f) }
Slider(value = value, onValueChange = { value = it })
// after
val state = remember { SliderState(value = 0.5f) }   // valueRange / steps are SliderState parameters
Slider(state = state, onValueChange = { /* optional side effects */ })  // read state.value when you need it

// RangeSlider: before
var range by remember { mutableStateOf(0.2f..0.8f) }
RangeSlider(value = range, onValueChange = { range = it })
// after
val rangeState = remember { RangeSliderState(startValue = 0.2f, endValue = 0.8f) }
RangeSlider(state = rangeState)                        // rangeState.startValue..rangeState.endValue

// Renames
TonalToggleButton(...)            // → FilledTonalToggleButton(...)
LocalMotionScheme.current         // → MaterialTheme.motionScheme  (deprecated in 1.5.0)
rememberModalBottomSheetState()   // → rememberBottomSheetState(...)  (deprecated, not removed)
```

Not verified here: the exact parameter list of `rememberBottomSheetState` (e.g. how
`skipPartiallyExpanded` maps) and of `SliderState`'s `onValueChangeFinished` — check the API reference
or the IDE's deprecation quick-fix ("Replace with") rather than guessing, and say so in the answer.

## Workflow

1. Read the catalog/build files: current BOM, AGP, compileSdk, Kotlin version / compose plugin.
2. Bump the BOM; raise compileSdk (37.1 for Compose 1.13), Kotlin (2.2+) and AGP if the target BOM needs it.
3. Grep the code for every API in the lists above and fix each hit; show changed files.
4. Say which items are not verified (anything not listed here) instead of guessing.
