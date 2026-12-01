# Turbo Riot - v0.7.5-dev - Race Day

A Godot 4 Windows arcade kart racer. **Current development is v0.7.5 - Race Day (`0.7.5-dev`), Unreleased pending developer acceptance.** The latest developer-reported released baseline remains v0.3.2; implementation and automated tests do not establish release acceptance.

Quick Race supports one human and up to six AI; Time Trial uses one human without competitive items. Choose Racer saves one of **eight fixed identities**, each with its signature kart. All eight kart models exist; character artwork still reuses the Rivet prototype. The corner HUD, predetermined item roulette, independent F2/F3 telemetry and official-logo/six-kart home showcase are described in [Race Interface](docs/race-interface.md).

The initial [Race Day menu/credits slice](docs/race-day-menu.md) integrates the supplied home and credits artwork, with the complete existing Creation and Third-Party Software credits together on one page. The [startup cinematic](docs/startup-cinematic.md) now plays once at application launch, with the official logo and a short fade into the existing menu. Remaining v0.7.5 work and developer acceptance are pending.

The [race introduction and post-race flow](docs/race-day-sequence.md) adds a recorded launch confirmation, circuit-specific flyovers and a continuous recorded countdown. After finishing, the same kart continues under noncompetitive AI control behind live results while unfinished opponents complete their races.

The home menu keeps its button stack clear of decorative stripes and shows the version in the lower-left footer. Red shells retain their selected eligible racing target; no-target or lost-target shots use green-shell movement/bouncing without reacquiring. Player shell input is suppressed through spin/control recovery and must be released before retrying a blocked press.

The playable gallery currently contains **Desert Run, Circuit 8, Serpent Coast and City Square**. City Square remains beta; its garden-to-avenue collision uses a local regular contact patch to prevent false ceiling contacts and speed collapses while preserving the visible road. environmental and device acceptance are recorded separately from playability. Legend Park and the Anemone Rift working-title underwater prototype remain authoring/integration work, not additional selectable races. See [circuit readiness and authoring evidence](docs/README.md#circuits-and-authoring).

**Grand Prix is the next priority; it is not yet a playable mode.** Existing event-lineup snapshots are groundwork, not a championship sequence or points/standings system. Validate Classic before the deferred Deluxe expansion; multiplayer now follows Grand Prix. See [the roadmap](ROADMAP.md#grand-prix-first).

Start with the [documentation index](docs/README.md), [first-person development history](VERSIONING.md), [technical changelog](CHANGELOG.md), [version conventions](docs/versioning-policy.md) and [controls](docs/controls.md). The documentation distinguishes verified implementation, developer-reported authoring/testing, pending acceptance and future scope.

## Open and play

For future Blender-authored circuits, see the [proposed import workflow and architecture](docs/blender-circuit-workflow.md). It records the required whole-scene loading refactor, reusable circuit package and validation tools; imported-track runtime support is not implemented yet.

1. In Godot's Project Manager choose **Import** and select `project.godot` in this folder.
2. Run **F5** to launch `scenes/ui/startup_cinematic.tscn`: the unskippable 7.93-second cinematic leads into the existing main menu. Returning to the menu does not replay it. F6 on `scenes/app.tscn` still opens the menu directly for UI work.
3. Use **Choose Racer** to select an identity and **Confirm** to save it; then choose **Quick Race** (0-6 AI, difficulty, laps, controls) or **Time Trial** (one human, no competitive items).
4. Select Choose Circuit, select a card and Start Race, then watch the automatic five-second flyover, two-second grid settling and 3, 2, 1, START sequence. Control and official timing begin at START.
5. Use **Esc / Pad Start** for Pause, Settings, Restart or Main Menu. Results provide a fresh Restart and Main Menu.

The fixed, two-column [Settings page](docs/settings-page.md) shows video and all three audio channels without scrolling. Audio previews immediately; Apply saves without leaving. Back asks before discarding unsaved edits. Display mode/resolution changes require Keep within ten seconds or revert. Settings persist through the existing save system, including independent volume/mutes, VSync, UI scale, window size/fullscreen. Focus loss pauses rather than continuing the race. See [full procedures and limits](docs/playable-alpha.md).

The current project configuration and validation use Godot **4.7.2 stable**, Windows and the Compatibility renderer. Other Godot 4.x versions have not been validated. No .NET build is needed.

W/Up accelerates; S/Down brakes then reverses; A/D or Left/Right steers. **R / Pad Y recovers** at the latest validated checkpoint without stopping the clock. **F5 / Pad X restarts the entire race**, clearing timing/progress and starting a fresh introduction and countdown. **F2** toggles driving telemetry; **F3** independently toggles debug information and checkpoint planes; Esc / Pad Start pauses. Gamepads use the left stick and triggers. See [controls](docs/controls.md).

**Left Shift / Pad LB:** hold while steering above 8.5 m/s on the ground to drift. Countersteer freely. Valid steering plus lateral slip charges tiers at 1.0 / 2.0 / 3.5 seconds of activity. Release while still valid to get a mini-turbo. Air, low speed, recovery and severe impacts cancel charge without a reward. The charge gauge and coloured tyre smoke show progress; exhaust and HUD show an active boost.

Sand and grass reduce acceleration, sustainable speed and grip smoothly; asphalt restores normal handling. Cyan arrow pads provide temporary boosts on the long left straight and upper diagonal (55% / 81% of the lap). The amber ramp is optional in the **outside sand of the long left straight**, around 56% of the lap; align with it and approach at speed. It does not replace a required route section. Air yaw has reduced authority, throttle does not add mid-air momentum, and gravity returns the kart to the terrain.

Use the Quick Race screen to configure opponents, difficulty, lap count and controls. Defaults retain 6 opponents / Challenging / 3 laps. The standalone authoring fixture `scenes/main.tscn` still exposes RaceManager properties and supports legacy CLI/testing; F6 on that raw scene retains its earlier direct-race shortcuts. **F3** shows AI telemetry and **F8** changes the selected AI. F5 in the focused running game restarts; editor F5 launches the application.

Overlap a floating question-mark box with an empty inventory, including while stationary, then press **Space / Pad B** to use the held item. The local inventory reveals its predetermined reward through a two-second icon roulette; item use becomes available after the reveal. Holding the button cannot consume subsequent pickups. Pause freezes the roulette; recovery, restart and race cleanup cancel it. Three rows of four boxes follow the blue-marked map; boxes respawn after five seconds. See [manual item tests](docs/power-up-mayhem.md).

The inherited [balancing correction](docs/power-up-balancing.md) adds mushroom-only off-road immunity, physical 360° shell and banana spin-outs with smooth control recovery, and radial screen-edge feedback for mushrooms/pads. Its original development history is preserved; the current runtime identity is shown above. New acceptance checks 91–104 extend the retained 1–90; no release is claimed.

## Included

- Native once-per-session startup cinematic, responsive centered official logo, black letterboxing, settings-controlled audio and safe menu fallback.
- Main menu, Quick Race/Time Trial configuration, pause/settings/results and fresh-scene restart, with keyboard/mouse/controller navigation and safe focus-loss pausing. Supplied aspect-covered menu/credits backgrounds and two unscrolled credits columns preserve branding and source attribution wording.
- Eight data-driven racer identities and signature karts, persistent player selection, unique AI fields, roster-aware names/colours/results and reusable event-lineup snapshots.
- Shared CharacterBody3D handling: brake/reverse, speed-sensitive steering, terrain response, drifting/mini-turbos, boosts/pads, ramp/airborne behaviour and checkpoint-safe recovery.
- Six configurable AI opponents using the same kart physics, cached navigation/braking/passing, ordered checkpoints, live positions, finish order and DNF handling.
- Four existing competitive items: Mushroom, Red Shell, Green Shell and Banana; one-slot inventories, loot boxes, physical hit reactions, boost feedback and local icon roulette. Item 5E remains reserved.
- Player HUD with item slot, ordinal position, official millisecond timing/laps and a cached live minimap; F2 enables testing telemetry and F3 independently retains debug tools.
- Recorded [Sound of Speed audio](docs/consolidated-audio.md): continuous speed-responsive engine, drifting/charge/release, local item-box/roulette/reveal, adaptive kart/wall collisions, human spin/recovery, spatial shell launch/flight/hits, banana deployment/hits and mushroom consumption. Wall contacts have an independent voice with playback starting directly at the stronger impact attack; incoming red shells targeting the player get prominent, prioritized spatial flight audio. Fixed voice limits prioritize local feedback over nearby AI. Current implementation uses 19 SFX and the existing three music tracks; reserved recordings remain unused. Listening/exported-device acceptance is pending.
- Persistent display/UI/audio settings and [centralized music](docs/music.md) with continuous menus, race/final-lap themes and decoder-preserving pause/resume. Human listening/exported-device acceptance remains separate.
- Four selectable circuits, editable environments and Blender driving sandboxes. The initial v0.6.1 delivery added two beta layouts without environments; subsequent environment/performance/crossing corrections are preserved in the [history](CHANGELOG.md#development-history).
- Reusable Blender/GLB character/kart [asset contracts](docs/asset-contract.md), the original [six-kart production record](docs/kart-collection.md) and later [Alleycat/Sovereign assets](docs/additional-karts.md). These do not imply final character-art approval.

Open `scenes/roster/kart_collection.tscn` with F6 for the eight-kart seated/empty development comparison. This workshop is separate from the production Choose Racer screen. Its original source/reference evidence and limitations remain documented in the linked guides.

## Project structure

```text
project.godot                 Engine configuration and main scene
scenes/                      Main, kart, camera, HUD and editable track
resources/                   KartConfig, surface resources and boundary data
scripts/app/                 Application flow, session setup and settings
scripts/audio/               Music, kart/combat/projectile audio and existing UI cues
scripts/input/               Device input and normalized driving commands
scripts/kart/                Dynamics, controller, surfaces, drift/boost and visuals
scripts/race/                Per-competitor state, field manager and directed gates
scripts/roster/              Shared asset contract, identity registry and event lineups
resources/px/                Supplied home and credits background artwork
resources/credit.txt         Authoritative credits; explicitly included in export
resources/audio/             Reusable kart and race-effects recording/tuning profiles
resources/sfx/               Existing driving, item, collision/recovery WAVs and reserve
resources/racers/            Eight fixed identity resources and central catalog
scripts/ai/                  Cached racing line and AI DrivingInput provider
scripts/items/               Inventory, catalog, models, actors, rows and feedback
scripts/camera/              Chase camera
scripts/track/               Track builder, BoostPad, Ramp and feature placement
scripts/world/               Primitive helpers and seeded environment
scripts/ui/                  Player/testing/debug HUD, menus/credits/artwork and kart showcase
scripts/main.gd              Managed race wrapper / standalone legacy actions
tests/                       Headless tests and optional screenshot helper
docs/README.md               Documentation index and readiness/evidence boundaries
docs/                        Architecture, controls, validation and archived evidence
ROADMAP.md                   Preserved milestones and current scope
CHANGELOG.md                 Detailed technical change ledger and Unreleased changes
VERSIONING.md                Full chronological development/release history
docs/versioning-policy.md    Version metadata, naming and maintenance rules
references/                  Supplied reference, excluded by .gdignore
artifacts/                   Rendered review images, excluded by .gdignore
```

## Change handling or circuit

Open `resources/default_kart.tres` in the Inspector to tune handling. Defaults are 22 m/s forward, 7 m/s reverse, 16 m/s² acceleration, 28 m/s² braking, 6 m/s² coast, 110°/s steering and 9 s⁻¹ lateral grip. Duplicate this resource and assign it on a kart for independent tuning.

The same resource exposes drift activation/grip/steering, ordered positive charge thresholds, mini-turbo strengths/durations, boost policy/acceleration, air steering, gravity/landing, surface smoothing/debounce and probe/snap distance. Terrain multipliers live in `resources/surfaces/`. Defaults: grass acceleration/speed/grip = 0.75/0.75/0.70; sand = 0.60/0.60/0.55. Generic mini-turbo policy defaults to **strongest wins**: weaker requests are ignored; equal/stronger requests retain the longer remaining duration. The alternative **replace** policy overwrites strength and duration. Pad entries apply one arrow-aligned impulse, preserving stronger caps/longer timers. Steering, braking and drift remain available immediately. Mushroom boosts use the same non-additive cap policy. Nothing permanently changes the base config.

Open `scenes/track.tscn`, select the Path3D and use the path editing tools to move points and handles. The last point duplicates the first to close the circuit; keep their positions and handles identical. Edit road width and sampling in the Inspector. Details and constraints are in [architecture](docs/architecture.md).

The Track's **Checkpoint Count** includes finish gate zero (default 12), placed at authored arc fractions after corners; clearing Checkpoint Fractions restores uniform spacing. **Show Checkpoints** previews them in the editor; F3 shows them in play. The main scene's RaceManager exposes **Lap Count**. Recovery/fall/cooldown/stuck settings are on `Kart/Recovery`. The Environment's **Infield Outline** is a separate editable footprint; adjust it when replacing the reference circuit.

Road edges/kerbs are independent from physical barriers. Track's **Barrier Runs** references `resources/circuit_01_outer_fence.tres` and `circuit_01_infield_fence.tres`. Edit their local-space points and normalized fence-arc gaps; colour group size defaults to five. The circuit disables the optional generic rectangular perimeter because the stepped reference fence already contains it. Clearance Curve/BarrierSection authoring remains available as a fallback when no authored runs are assigned.

The early right straight and long left straight connect to grass through intentional infield fence openings. Cross both kerbs, traverse sand/grass, and rejoin using the shoulders. Gates cover the bounded corridor owned by their route sector, including legal runoff. They retain order, crossing direction, adjacent-route exclusion and minimum interval travel checks. Recovery stays at the latest validated road checkpoint. See [reference geometry and corridor authoring](docs/track-reference.md).

TrackFeatures places pads at 55%/81% and the ramp at 56% of source-curve length. Pads give one forward impulse even on reverse entry; they never take over yaw or continuously redirect movement. Strength/duration/cooldown/initial impulse are editable. Ramp geometry rebuilds from width/length/height; its center sits 10.5 m outside the long left straight.

The inherited v0.3.2 baseline retains the [vertical-contact correction](docs/vertical-stability.md): ordinary road/shoulder movement keeps automatic floor snapping available, while marked launch ramps retain genuine takeoff momentum.

The inherited [presentation correction and investigation](docs/presentation-investigation.md) retains **F4 modes, F6 CSV and F7 render cap**, shown with F3. Rerun **A Normal** at about 80 km/h as a v0.5.0 regression; stable body Y alone is insufficient.

## Tests

The [startup guide](docs/startup-cinematic.md) documents native playback, failure guards, export validation and the build-time conversion command. The source MP4 stays in `resources/px/`; Windows exports include only its OGV runtime copy and duration metadata. FFmpeg is an asset-preparation tool, not a game dependency. Use `tests/validate_startup_playback.gd` natively without `--fixed-fps` to validate actual decoder timing.

The [v0.7.5 menu/credits guide](docs/race-day-menu.md) documents artwork, complete credits, layouts and captures. Run `godot --headless --path . --script tests/validate_menu_artwork.gd` for focused checks; run it natively to validate fullscreen and refresh the requested screenshots.

The [wall timing/red-shell correction](docs/wall-threat-audio.md) documents first-contact timing and incoming-threat audibility measurements, tuning and pending hardware listening checks.

For collision/recovery/item/projectile coverage, run `godot --headless --path . --fixed-fps 60 --script tests/validate_race_effects_audio.gd` and `godot --path . --audio-driver Dummy --script tests/validate_consolidated_playback.gd`. The full runner includes these gameplay/scope checks. Use normal speakers/headphones for listening; Dummy probes validate decoding and lifecycle.

The [consolidated v0.7.4 audio guide](docs/consolidated-audio.md) documents the existing WAV dependencies, loop points, pitch/gain tuning and native mixer checks. Effects volume controls all kart recordings; Music volume remains independent. Run `godot --headless --path . --fixed-fps 60 --script tests/validate_kart_audio.gd` for the focused suite and `godot --path . --audio-driver Dummy --script tests/validate_kart_audio_playback.gd` for real-time playback validation. Do not use fixed FPS for the native mixer probe. Pickup-break and drift-entry cues use a modest +3 dB adjustment and a short playback lead-in skip; details are in the audio guides. Final listening balance and loop quality require developer acceptance. The [item-box audio guide](docs/item-box-audio.md) covers collection identity, visual synchronization, assets and native captures; run `tests/validate_item_box_audio.gd` headlessly or `tests/validate_item_box_playback.gd` natively for focused checks.

The [v0.7.3 interface suite](docs/race-interface.md) covers inventory roulette/use gating, independent overlays, official timing, minimap projections, menu showcases and responsive layouts. Run `godot --headless --path . --fixed-fps 60 --script tests/validate_race_interface.gd` for the focused checks; native captures and performance/mixer procedures are documented in the guide.

From this directory, substituting your Godot executable:

```powershell
godot --headless --path . --editor --import --quit
godot --headless --path . --script tests/run_tests.gd
godot --headless --path . --quit-after 120
```

Import first on a fresh checkout so Godot registers global script classes. The test runner runs all existing physics/race/runoff/handling/presentation suites plus `tests/competitor_tests.gd` and exits nonzero if a check fails. It tests real GDScript functions and running physics scenes. For optional rendered screenshots, run `godot --path . --script tests/capture_race_preview.gd`. This requires an actual display/graphics driver and saves `artifacts/race_*.png`. The results screenshot uses synthetic checkpoint crossings, not a manually driven record. The v0.1 preview helper remains available for baseline review.

The runner also includes `tests/runoff_tests.gd`, with real kart exits/rejoins on both sides, barrier geometry and legal runoff checkpoint registration. To capture separate correction previews use `godot --path . --script tests/capture_race_preview.gd -- --runoff`; output is `artifacts/runoff_*.png`.

`tests/handling_tests.gd` covers surface/drift/boost models plus real pad entry, airborne restrictions, ramp contact/launch/landing, cleanup and opening/perimeter collision. `godot --path . --script tests/capture_handling_preview.gd` drives scripted rendering scenarios and saves `artifacts/handling_*.png`. These are automated scene inspections, not a human playtest or accepted race record.

`tests/vertical_stability_tests.gd` measures body-height variance, contact flicker, cosmetic separation and camera stability on triangulated asphalt, plus actual source-track shoulder crossings.

`tests/corrective_tests.gd` adds reference landmarks, grouped colour continuity, bounded gate coverage, continuous off-road laps, reverse/wrong-heading pad entries and real trunk/foliage collision checks. `godot --path . --script tests/capture_corrective_preview.gd` saves the overhead review to `artifacts/corrective_layout.png`.

See [validation](docs/validation.md) for actual results and limits, the [cumulative manual checklist](docs/testing/ACCEPTANCE_CHECKLIST.md) for checks 1-465, and the [handling audit](docs/v0.3.0-audit.md) for baseline/reference inspection. The [earlier runoff procedures](docs/acceptance.md) are retained. See [ROADMAP.md](ROADMAP.md), [CHANGELOG.md](CHANGELOG.md) and [VERSIONING.md](VERSIONING.md) for scope, actual changes and historical development; [version policy](docs/versioning-policy.md) records current metadata and maintenance conventions. Each behavioural patch must rerun the accepted baseline and append its own manual criteria; v0.7.5 remains Unreleased, and earlier acceptance history is retained without inference. Documentation-only audits validate links, metadata and preservation instead of claiming old gameplay runs as new tests.

For real physical AI-only validation, run `godot --headless --fixed-fps 60 --path . --script tests/run_ai_race.gd`. Append `-- --difficulty=casual`, `-- --difficulty=challenging` or `-- --idle-human`; reports go to `artifacts/ai_race_*.json`. For an interactive AI-only game use `godot --path . -- --ai-only --auto-start`. The renderer preview is `tests/capture_competitor_preview.gd`; benchmark one/seven karts with `tests/benchmark_competitors.gd` **without** `--fixed-fps`. See [full instructions and limits](docs/racing-competitors.md).

Maintenance follows [the version policy](docs/versioning-policy.md) and [AGENTS.md](AGENTS.md): update the README and current Unreleased changelog after each task, preserve historical records, and leave all version-control operations to the developer.

## Reference and distribution

Project documents and proposed commit titles use plain ASCII hyphens. The punctuation convention is recorded in [AGENTS.md](AGENTS.md) and [the version policy](docs/versioning-policy.md).

The three supplied images are in `references/` for private educational review only. The brief's suggested `docs/references/circuit_01/` path is absent in this checkout; references were inspected at their actual location. `references/` is ignored by Git and Godot; no game resource loads its images. All game geometry/materials are original. The Windows export preset excludes documentation, tests, references and review artifacts. Install matching export templates before exporting; no exported executable is included or validated. All Git commands and GitHub operations remain under the developer's manual control.

Run an item-enabled race with `godot --headless --fixed-fps 60 --path . --script tests/run_ai_race.gd -- --items --laps=3`. Native model/row/HUD captures: `godot --path . --fixed-fps 60 --script tests/capture_items_preview.gd`. Performance: `godot --path . --script tests/benchmark_items.gd` (no fixed FPS). See [validation](docs/validation.md).
