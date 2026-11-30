# v0.7.3 - Race Interface

2026-11-29. **0.7.3-dev, Unreleased, pending developer acceptance.**
Actual changes belong to [CHANGELOG.md](../CHANGELOG.md); this guide documents
architecture, controls, validation and remaining limitations. The developer's
exact four version titles are recorded in [VERSIONING.md](../VERSIONING.md).

## Play and presentation layers

Launch normally with F5. The player HUD appears by default in both existing race
modes. Its centre stays clear except for the existing countdown/results flow.

| Corner | Presentation | Authoritative source |
| --- | --- | --- |
| Top left | Fixed square, neutral empty state or actual item icon | Local KartInventory |
| Top right | Monospaced mm:ss.XXX timer; LAP current / configured total | Local RaceSession |
| Bottom left | Large number, smaller ordinal suffix, supplied 1st–8th colour palette | RaceManager.player_position() |
| Bottom right | Cached circuit outline and live roster-coloured markers | Track curves, interpolated kart transforms and participant identities |

The timer stays zero through countdown, stops with the paused race, uses official
final_time after finishing and resets with the existing RaceSession. It does not
accumulate HUD time. Final-lap colour uses validated local progression. Eight
position styles do not increase the existing six-AI limit.

**F2** (`testing_hud`) toggles the existing speed, direction, estimated acceleration,
steering, timing/checkpoint, terrain, drift/charge and boost telemetry. **F3**
(`debug_hud`, also Pad Back) independently retains checkpoint planes, FPS,
ground/transform, AI and presentation diagnostics. The long debug panel scrolls.
Both overlays start disabled. F4 isolation modes, F6 CSV, F7 FPS cap and F8 AI
selection remain intact. No driving bindings are reassigned; F2 was unused.

Controls use corner anchors and containers with bounded sizing from the logical
viewport, alongside the existing display/UI scaling system. No second settings
or resolution system was introduced. HUD stores the inventory, minimap and
presentation-debug references at initialization rather than searching each frame.
The existing `HUD/CircuitMap` path remains available to authoring/tests.

## Inventory roulette

`ItemSlot` is a reusable scene/component. The existing successful pickup still
chooses and owns exactly one reward using ItemCatalog's unchanged weighted RNG.
`KartInventory.presentation_state()` derives **Empty / Rolling / Held** from that
ownership and its reveal clock; the HUD never chooses, grants or consumes items.

Only the local human inventory is configured for a two-second reveal. Its normal
physics-driven request interface advances the clock and rejects premature use;
ItemSystem.activate also checks the same reveal gate. AI inventories retain zero
delay and their existing item-use behaviour. The isolated AI-only fixture likewise
keeps zero delay. Time Trial retains its existing competitive-item exclusion.

Icons cycle rapidly for about 1.2 seconds, then decelerate over 0.7 seconds. The
last 0.1 seconds show the already-owned reward; normal reveal completion adds a
brief 0.18-second brightness flash. Actual item SVG artwork is reused throughout.
There is no roulette RNG, second inventory, delayed reward-grant callback or
temporary change to probabilities.

The existing input latch also updates while use is blocked: holding the use
button through the reveal cannot fire automatically; release and press again.
Pause stops both gameplay clock and cosmetic processing. A second box is rejected
while ownership is occupied. Consumption, loss/clear, recovery, restart and scene
disposal remove obsolete presentation; finishing cancels the active reveal.
Existing acquisition sound remains the only pickup cue.

## Minimap

CircuitMap reuses CircuitOutline's shared two-metre curve snapshots. Static
route/branch/elevation geometry is projected only on configuration/resizing;
only the small marker layer redraws each visible frame. A single aspect-preserving
projection maps track-local X/Z for both route and actual interpolated racer
positions. No lap-percentage marker placement or secondary race camera is used.

City Square's existing branch resources are included. Raised portions draw last
with a dark clearance band, preserving Circuit 8's overpass. AI marker radius is
3 px with a 1 px white outline; player radius is 5 px (1.67 times larger), with a
2 px outline and last draw order. Participant primary_colour comes from the shared
identity system, including dark Baron/Dash/Echo colours.

**Limitation:** this is a top-down map. The route shows the upper crossing band,
but two markers at exactly the same X/Z overlap regardless of height. No height
or separate-floor marker semantics are claimed.

## Main menu showcase

HomePresentation reuses AlphaMenu's theme, focus graph, cues and six callbacks.
The original PNG logo retains its proportions. A separate RosterCatalog resource
contains only the six requested decorative kart assets in menu order:

| Existing entry | Decorative kart |
| --- | --- |
| Quick Race | Vandal |
| Time Trial | Stardust |
| Choose Racer | Grand Prix |
| Settings | Deep Sea |
| Credits | Spark |
| Exit Game | Wildfire |

Focus and mouse hover select the same highlighted entry. These assignments never
write the selected character or its fixed racing kart. Alleycat/Sovereign remain
playable and are intentionally excluded only from this decorative catalog.

MenuShowcase uses one SubViewport, one shared world/camera/light rig and one
instantiated driver-free vehicle. PackedScene resources remain cached. A short
fade swaps the instance; repeated selection keeps it. A slight showroom yaw
does not affect gameplay. The viewport texture is capped at 960×720 and renders
only while visible; headless runs disable its rendering. No music player or
character model was added.

ProjectVersion reads `application/config/version` and `config/version_title`.
Home's bottom-right label is **v0.7.3 - Race Interface**. Metadata retains
`0.7.3-dev` / Windows `0.7.3.0`; omitting the suffix in normal presentation does
not declare a release. The testing footer explicitly says Development build.

## Validation and screenshots

Godot 4.7.2 headless editor import passed. Focused interface tests passed **462
checks, zero failures**; existing application/circuit integration passed **155/0**.
The cumulative suite passed **3,985/0**, including the original ground-contact,
presentation, collision, AI, inventory and race regressions. Real-time native
Dummy-mixer validation passed **2,140/0**. Blender architecture/locality audits
passed **114/0** and **115/0**, respectively. Final metadata/documentation and
preservation consistency passed **565/0**. Manual checks **321–340** extend,
and do not replace, checks 1–320 in [the cumulative checklist](testing/ACCEPTANCE_CHECKLIST.md).

The test harness shuts down music after the final interface suite so the restarted
menu's decoders retire before engine exit. Production music code remains unchanged.
The existing sandbox Windows certificate-store warning is unrelated to the UI.

The integration suite exercises actual pickup/activation, rejection of premature
use and second pickups, fixed reward/RNG state, pause/resume, all four icons,
loss/reset, finish, restart, saved identity independence, one-preview lifetime,
exact menu mapping, all four circuit previews, branch/crossing geometry and nine
resolution/UI-scale combinations. Existing item-model regressions explicitly
skip presentation delay; existing pause/input tests advance it first. The new
integration suite separately exercises the actual delayed human path.

Earlier regressions caught the moved minimap path and an incorrectly unscaled
synthetic mouse click. The public path was retained; the click test now declares
its actual logical-viewport coordinates. No physics/collision changes were made
to accommodate tests. Historical preservation fixtures remain unchanged; the
explicit new scope records only authorized UI/metadata and inventory-gate edits.

Native captures (actual scenes; scripted setup is not a human race record):

- [Home 1080p](../artifacts/v073_main_menu_1080.png), [Deep Sea showcase](../artifacts/v073_main_menu_deep_sea.png), [Home 540p](../artifacts/v073_main_menu_540.png).
- [Player HUD 1080p](../artifacts/v073_player_hud_1080.png), [540p](../artifacts/v073_player_hud_540.png), [held item](../artifacts/v073_item_held.png).
- [Testing HUD](../artifacts/v073_testing_hud.png), [testing + debug](../artifacts/v073_testing_and_debug.png), [debug independently](../artifacts/v073_debug_only.png), [both at 540p](../artifacts/v073_overlays_540.png).
- [Fast roulette](../artifacts/v073_roulette_fast.png), [deceleration](../artifacts/v073_roulette_slow.png).
- [Circuit 8](../artifacts/v073_hud_figure_8.png), [Serpent Coast](../artifacts/v073_hud_yoshi_ds.png), [City Square](../artifacts/v073_hud_delfino_square_ds.png).

Commands after import:

```powershell
godot --headless --editor --path . --import
godot --headless --path . --fixed-fps 60 --script tests/validate_race_interface.gd
godot --headless --path . --fixed-fps 60 --script tests/run_tests.gd
godot --path . --audio-driver Dummy --script tests/capture_race_interface.gd
godot --path . --audio-driver Dummy --script tests/validate_music_playback.gd
```

Native 1920×1080, Compatibility, RTX 3070 Ti Laptop GPU / Ryzen 7 6800H,
VSync off, uncapped, 120 measured frames per sample:

| Sample | Mean ms | P95 ms | Mean FPS |
| --- | ---: | ---: | ---: |
| Home / one showcase | 2.034 | 2.954 | 491.7 |
| Home / preview hidden | 1.603 | 2.357 | 623.6 |
| Seven racers / Player HUD | 5.844 | 8.537 | 171.1 |
| Seven racers / Testing HUD | 6.626 | 9.239 | 150.9 |
| Seven racers / Testing + Debug | 7.232 | 9.791 | 138.3 |

Raw reports: `artifacts/v073_interface_tests.json`, `v073_interface_performance.json`,
`v073_music_playback.json`, `v073_interface_roof_audit.json` and
`v073_interface_locality_audit.json`. The complete maintenance/file inventory is
recorded in the [complete validation/file inventory](../artifacts/v073_validation.json).

Do not use fixed FPS for native timing or mixer validation. Performance samples
are sequential uncapped 1080p development runs with VSync off, not matched-lap
comparisons or a universal 60 FPS guarantee. Broader device/exported-build testing,
fullscreen/controller use and artistic acceptance remain manual requirements.
Actual Grand Prix sequencing/points UI is still absent; the existing reusable
event-lineup API is preserved, rather than a new racing mode being invented.
Character artwork still reuses the Rivet prototype. No Git commands or GitHub
operations were performed.

Proposed release title: **v0.7.3 - Race Interface**.

## Files created and modified

Created runtime components: `scripts/app/project_version.gd`,
`scripts/ui/home_presentation.gd`, `scripts/ui/menu_showcase.gd`,
`scripts/ui/item_slot.gd`, their Godot UID companions,
`scenes/ui/item_slot.tscn`, `scenes/ui/menu_showcase.tscn` and
`resources/menu_showcase.tres`.

Created validation: `tests/race_interface_tests.gd`,
`tests/validate_race_interface.gd`, `tests/capture_race_interface.gd`, their UID
companions and `tests/fixtures/race_interface_scope.json`. This guide is new;
the fifteen PNGs linked above and v073 JSON reports are new review artifacts.

Modified runtime: `project.godot`, `export_presets.cfg`, `scenes/hud.tscn`,
`scripts/app/application.gd`, `scripts/input/player_input.gd`,
`scripts/items/kart_inventory.gd`, `scripts/items/item_system.gd`,
`scripts/ui/alpha_menu.gd`, `scripts/ui/hud.gd`, `scripts/ui/circuit_map.gd`.

Modified test integration: `tests/run_tests.gd`, `tests/alpha_tests.gd`,
`tests/item_tests.gd`, `tests/racer_selection_tests.gd`,
`tests/additional_karts_tests.gd`, `tests/selection_scope.gd`,
`tests/audit_city_architecture.py`, `tests/audit_city_transitions.py`.

Modified documentation: `AGENTS.md`, `README.md`, `VERSIONING.md`, `CHANGELOG.md`,
`ROADMAP.md`, `docs/roadmap.md`, `docs/controls.md`, `docs/racer-selection.md`,
`docs/kart-collection.md`, `docs/additional-karts.md`, `docs/validation.md`,
`docs/version-maintenance.md`, `docs/testing/ACCEPTANCE_CHECKLIST.md`.

README review updated the introduction/current version, Open and play controls,
item use, Included features, Project structure and Tests sections. The changelog's
Unreleased v0.7.3 section records actual UI/inventory changes and limitations;
older headings use the developer's exact titles while dated evidence remains.
