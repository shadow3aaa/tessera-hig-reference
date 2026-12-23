# Tessera Apple HIG Reference (`iOS 27` · `iPadOS 27` · `macOS 27`)

Standalone native Apple Human Interface Guidelines showcase and automated visual/layout oracle for [`tessera-ui/tessera`](https://github.com/tessera-ui/tessera).

All reference captures run in an isolated repository on GitHub Actions `xcode-27` (Apple Silicon, macOS 27 + Xcode 27.2) so `tessera`'s Rust CI and repository history remain clean.

## Captured Outputs (`captures` branch)

Every push to `main` (or manual `workflow_dispatch`) renders all 7 showcase screens in **Light** and **Dark** appearance across three native form factors and publishes the results to the [`captures`](../../tree/captures) branch:

- **`macos-27/`** — Native macOS 27 window captures (`1120×760 pt` at `@2x` Retina = `2240×1520 px`) via `NSHostingView` + `cacheDisplay(in:to:)`.
- **`ios-27-iphone/`** — Native iOS 27 `iPhone 18 Pro` Simulator framebuffer captures (`@3x` Retina) composited by `backboardd`.
- **`ipados-27-ipad/`** — Native iPadOS 27 `iPad Pro 11-inch` Simulator split-view captures (`@2x` Retina).

Alongside each `<screen>_<appearance>.png`, the pipeline exports:

- `<screen>_<appearance>.json` — Viewport metrics, safe-area insets, scale factor, and root-coordinate bounding boxes (`x`, `y`, `width`, `height` in points) for every tagged HIG control.
- `design_tokens.json` — Live runtime sRGB color values (Light & Dark) and SF Pro Dynamic Type font metrics (`pointSize`, `lineHeight`, `ascender`, `descender`, `leading`, `capHeight`, `xHeight`) queried directly from `UIColor`/`UIFont` and `NSColor`/`NSFont`.

### Pulling Captures from a Cloud / Linux Agent

```bash
git clone --depth=1 --branch captures https://github.com/shadow3aaa/tessera-hig-reference.git hig-captures
```

## Showcase Screens

1. **`01_liquid_glass`** — `MeshGradient` stage, `GlassEffectContainer` (both fused and separate spacing thresholds), `.glassEffect(.regular / .clear / .tint / .interactive)`, and `.buttonStyle(.glass / .glassProminent)`.
2. **`02_system_settings`** — Authentic grouped `Form` (`Settings` / `System Settings`) with icon badges, switches, segmented pickers, continuous and stepped sliders, steppers, `DatePicker`, `ColorPicker`, and `DisclosureGroup`.
3. **`03_controls_and_menus`** — Button styles, destructive/disabled roles, `ControlSize` hierarchy (`.mini` to `.large`), `ControlGroup`, pull-down `Menu`, checkboxes/radio groups (macOS), and toggle buttons.
4. **`04_search_and_inputs`** — `.searchable` with `.searchScopes`, filter tokens, filled and placeholder `TextField`, `SecureField`, and multiline `TextEditor`.
5. **`05_collections`** — Multi-column sortable `Table`, hierarchical `OutlineGroup`, `DisclosureGroup`, and grouped `List`.
6. **`06_indicators_and_empty`** — Determinate `ProgressView`, `.linearCapacity` and accessory `Gauge` styles, `GroupBox`, and `ContentUnavailableView`.
7. **`07_presentations`** — Interactive modal `.sheet`, `.popover`, `.alert`, `.confirmationDialog`, `.inspector`, plus static sheet/alert anatomy specimens.

## Running Locally on a Mac

```bash
# Open interactive multiplatform app in Xcode 26/27:
brew install xcodegen
xcodegen generate
open TesseraHigReference.xcodeproj

# Or run the full headless macOS + iOS/iPadOS Simulator capture suite:
bash scripts/capture_all.sh captures_out
```
