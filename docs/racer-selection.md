# v0.7.2 - Character selection and AI identity implementation

**Asset update, 2026-11-29:** [Alleycat and Sovereign are now produced](additional-karts.md) and referenced by the existing Kat/Baron data entries. The temporary kart remains only a safety fallback. The initial v0.7.2 results/Grand Prix limitations below retain their historical context; selection/AI code was not changed for this asset update.

Implementation date: 2026-11-28; development classification corrected on 2026-11-29. **0.7.2-dev, Unreleased, pending developer acceptance.** At that delivery Windows numeric resource version was 0.7.2.0; current runtime/UI metadata is maintained in [VERSIONING.md](../VERSIONING.md). Earlier milestone/acceptance history is preserved; this does not declare v0.6.x/v0.7.0 released. No staging, commits, pushes, tags, branches, releases or GitHub actions.

The initial selection measurements and captures were recorded under the earlier `0.7.1-dev` label. Their artifacts and counts are preserved; the developer has classified that work as v0.7.2. Current metadata is corrected without claiming a release.

## Player flow

Home now has one additional entry, **Choose Racer**. The subtitle identifies the saved racer. Choose Racer presents eight cards on one page in four columns/two rows, each showing the exact character/kart name, primary-colour strip and available kart rendering. Mouse selects a card; arrows/D-pad/left stick navigate focus and Enter/A activates it. The gold border is the selected choice; keyboard/controller focus uses the existing theme. **Confirm** saves and returns Home; **Back/Escape/B** cancels the draft. Neither action launches a race. Quick Race and Time Trial keep their existing configuration/start flow.

Cached PNGs are rendered from the actual kart scenes, not invented character portraits. All eight signatures now have actual-model previews after the additional-kart delivery. The neutral template remains available for future unavailable assets. Missing optional images become a readable placeholder, never a disabled character. No live multi-viewport rendering is used in the selection menu.

[1920x1080 selection](../artifacts/v071_racer_selection_1080.png), [960x540 selection](../artifacts/v071_racer_selection_540.png), [ordinary gameplay](../artifacts/v071_gameplay.png), [seven unique identities](../artifacts/v071_seven_racers.png). The seven-racer overview uses a validation-only camera/list overlay and hides the normal HUD to avoid overlapping text; it is not a new gameplay panel.

## Authoritative roster

`resources/racers/roster.tres` contains eight `RacerDefinition` resources and common fallback references. It is loaded through `RacerRegistry`; there is no independent name/colour/kart lookup table in AI or HUD code.

| Character ID | Display name | Signature kart ID | Kart name | Primary | Actual kart |
| --- | --- | --- | --- | --- | --- |
| rivet | Rivet | vandal | Vandal | #7836B7 | Existing Vandal |
| comet | Comet | stardust | Stardust | #6ADCF2 | Existing Stardust |
| dash | Dash | grand_prix | Grand Prix | #193D85 | Existing Grand Prix |
| echo | Echo | deep_sea | Deep Sea | #174C35 | Existing Deep Sea |
| volt | Volt | spark | Spark | #FFCF00 | Existing Spark |
| blaze | Blaze | wildfire | Wildfire | #D91F32 | Existing Wildfire |
| kat | Kat | alleycat | Alleycat | #F28ACB | Actual signature asset |
| baron | The Baron | sovereign | Sovereign | #25252A | Actual signature asset |

**Alleycat and Sovereign now have actual kart assets**, registered by the later [additional-kart update](additional-karts.md). Their intended IDs remain alleycat/sovereign; Kat/Baron references now resolve the real wrapper scenes instead of null. The common temporary kart is retained only as a safety fallback for unavailable assets. All eight characters still use the accepted Rivet prototype, independently animated/tinted; no new character artwork was produced. Initial v0.7.2 fallback reports remain historical evidence.

Each RacerDefinition has stable `id`, `display_name`, `kart_id`, `kart_name`, `primary_colour`, optional character/kart RosterAsset references, optional portrait and description. Scene references come through RosterAsset wrappers. Missing character scenes use the configured prototype; missing kart scenes use the configured temporary visual. Production character/kart combinations are fixed by these resources, with no independent kart selector or per-character gameplay stats.

## Participants, colours and displays

Each CompetitorState stores `identity`, snapshot `character_id`, `display_name`, intended `kart_id`, `primary_colour`, `is_player`, and the actual assigned `visual_profile`, alongside the unchanged controller/session/recovery data. RaceManager fills these from one RacerDefinition. AI input/profile/traffic code is unchanged; only roster creation, visual configuration and name/colour assignment changed. The supported maximum is six opponents, clamped consistently in UI/setup, inspector and developer CLI. One player plus six AI uses seven unique identities, leaving one unused.

KartVisuals accepts a generic visual profile before an AI enters the tree, or replaces the already-ready local presentation. It does not branch on character IDs or write body physics transforms. The common adapter preserves wheel/steering animation, seated pose, visual lean, drift/dust, exhaust and item reactions. Neutral materials are shared/read-only; only configured purple/BodyPaint slots receive per-instance overrides. No kart geometry, Blender source, input, handling, AI difficulty, item mechanics or circuits were changed.

World name labels, local HUD name/kart, results, standings and minimap colours derive from participant identity. Player/AI status is a separate designation, not a replacement name. A white minimap outline keeps dark primary colours visible. The earlier fixed NAMES/COLOURS tables and provisional AI names are removed from runtime code. Low-level `is_player` continues to identify the local timing slot in AI-only developer simulations; normal application play has one human slot and six AI slots.

## Persistence and event lifetime

Selected ID is stored as a string in **the existing settings.cfg**, `[racer] selected_character`. AppSettings copy/load/save retain it through display/audio drafts and application reloads. First use defaults to Rivet. Missing, malformed or unknown saved IDs fall back to Rivet. Confirm checks the save result; on failure it retains the previous saved choice and shows a retry message. No second save file/system is introduced.

`RacerEvent` is a copied identity snapshot, with slot zero as the event's selected player. It Fisher-Yates shuffles the other seven IDs with a dedicated RandomNumberGenerator and takes the requested 0-6 without replacement. Supplied RNGs support deterministic validation; normal events randomize their own RNG without consuming AI/item RNG state. Fresh draws can legitimately coincide by chance; a new event does not artificially force different opponents.

`TurboApplication.start_session(request, countdown=false, event=null)` starts a fresh event from saved selection when event is omitted. Restart passes `setup.event_roster`, preserving the exact player/AI order instead of redrawing. Each setup, manager and external caller has its own copied ID array, so external mutations cannot rewrite an active race. New selection changes only subsequent new events. Low-level RaceManager.restart_race also keeps existing participants.

### Grand Prix boundary

**There is no existing playable Grand Prix mode, sequence controller, points table or championship standings screen in this repository.** Current RaceSetup modes remain Quick Race/Time Trial. This patch does not invent that broader feature or claim an actual Grand Prix completion.

The required lineup lifetime is available and exercised through the integrated event API: a future championship controller creates one RacerEvent when a new cup starts, then passes that same event snapshot to `start_session` for each circuit. It must create another event for a new cup. All circuits and restart then retain the same identities. An explicitly supplied invalid snapshot is rejected rather than silently changing a championship field. Names for future points/standings must resolve stable IDs through RacerRegistry. Points, cup persistence/save, sequence UI and end-to-end Grand Prix validation remain future integration work.

Example for an event/Grand Prix caller:

```gdscript
var event := RacerEvent.create(app.settings.selected_character, 6)
var request := RaceSetup.new()
request.circuit_id = &"reference"
await app.start_session(request, true, event)
# After this race, reuse the same event; do not call create between circuits.
request.circuit_id = &"figure_8"
await app.start_session(request, true, event)
```

## Validation

- Full existing-plus-new suite: **3,165 checks, zero failures**, including **592 selection/identity assertions**. Focused delivery run also passes 592/0. It covers every player with 0-6 opponents, valid/invalid snapshots, new random draws, copy isolation, settings reload/corrupt IDs, actual mouse/keyboard/controller events, one selected card, Confirm/Back, all-card bounds at 960x540 / 1024x768 / 1920x1080, fresh application reload, every character's mixed race assignment, restart, subsets, pause/resume and one event across all four circuits.
- Existing expected assertions were updated only for authorized changes: six main-menu entries, roster-driven colours and current metadata. Historical freeze JSONs are retained; `tests/fixtures/v071_scope.json` explicitly authorizes twelve changed integration/metadata files and protects 103 other runtime/asset files. Previous assertions that every historical file remained byte-identical now account for this later scope; geometry, physics, AI, item/audio code and source assets remain protected.
- Seven real physics/checkpoint racers complete three item-enabled laps on each circuit with **no DNF**. The sampled Desert Run race records one recovery; Circuit 8, Serpent Coast and City Square record none. Existing all-AI harness drives the local timing slot for these regressions; these are not manual hardware results. IDs/names now use the roster; the existing report lists participant display names.
- Native real-time Dummy-mixer test passes **2,060 checks**, including nonzero PCM, menu/general/final looping, same paused decoder/position and no audible overlap. Music implementation/assets are unchanged. City locality/roof audits pass **115/114 checks**, zero failures. Godot headless import and native captures pass; Windows sandbox certificate-store warnings remain unrelated.

Reports: [selection/identity](../artifacts/v071_selection_tests.json), [capture lineup](../artifacts/v071_capture_lineup.json), [music](../artifacts/v071_music_playback.json), [locality](../artifacts/v071_locality_audit.json), [roof audit](../artifacts/v071_roof_audit.json). Complete race reports are `artifacts/v071_{reference,figure8,yoshi,city}_ai_race_2_7_3_all_ai_items.json`. Earlier reports are preserved separately.

Manual criteria 300-312 remain pending, particularly real controller hardware, exported build, UI scale extremes, full-grid device performance and prototype clipping/hand separation during steering. Cached thumbnail replacement requires regenerating/reimporting previews when models change. Temporary fallback geometry and common prototype faces are deliberately not final art. No complete Grand Prix UI/points implementation or no-performance-regression claim is made.

## Adding/replacing finished assets

Replace the character/kart RosterAsset in the corresponding RacerDefinition resource. Keep identity IDs, display names and intended kart IDs stable. For Kat/The Baron, populate the null `kart` reference only after the actual Alleycat/Sovereign model satisfies the shared skeleton/pivot/attachment contract. Do not change the fallback model's name to impersonate a final signature. Optional portraits override cached previews; absent portraits/images do not block selection. Regenerate actual-model thumbnails using `tools/render_racer_thumbnails.gd`, then reimport. No selection, AI, physics, item, camera, circuit or menu mapping code changes are needed for a compatible replacement.

## Created and modified files

New runtime scripts: `scripts/roster/racer_definition.gd`, `racer_catalog.gd`, `racer_registry.gd`, `racer_event.gd`, `scripts/ui/racer_selection.gd`. New data: `resources/racers/roster.tres` and eight entries (`rivet`, `comet`, `dash`, `echo`, `volt`, `blaze`, `kat`, `baron`); `resources/roster/temporary_kart.tres`; `scenes/roster/TemporaryKart.tscn`. New thumbnails: `assets/ui/racers/{rivet,comet,dash,echo,volt,blaze,temporary}.png` with Godot import metadata.

Modified product files: `scripts/app/application.gd`, `app_settings.gd`, `race_setup.gd`; `scripts/race/competitor_state.gd`, `race_manager.gd`; `scripts/kart/kart_visuals.gd`; `scripts/ui/alpha_menu.gd`, `hud.gd`, `circuit_map.gd`; `scenes/hud.tscn`, `project.godot`, `export_presets.cfg`.

New validation/tools: `tools/render_racer_thumbnails.gd`, `tests/racer_selection_tests.gd`, `validate_racer_selection.gd`, `capture_racer_selection.gd`, `selection_scope.gd`, `tests/fixtures/v071_scope.json`, v071-prefixed reports/captures. Modified tests: `tests/run_tests.gd`, `tests/alpha_tests.gd`, `tests/music_tests.gd`, `tests/roster_integration_tests.gd`, `tests/kart_collection_tests.gd`, `tests/roster_scope.gd`, `tests/benchmark_roster_integration.gd`, `tests/audit_city_architecture.py`, `tests/audit_city_transitions.py`. These update menu/palette expectations and apply the explicit later hash scope without rewriting old fixture JSONs. New scripts have generated UIDs. Documentation updates: README, CHANGELOG, ROADMAP, VERSIONING, validation index, cumulative checklist and this guide. Existing historical text remains history, not retroactively released.

```powershell
Godot --headless --editor --path . --import
Godot --headless --path . --script tests/validate_racer_selection.gd
Godot --headless --path . --fixed-fps 60 --script tests/run_tests.gd
Godot --path . --script tests/capture_racer_selection.gd
Godot --path . --audio-driver Dummy --script tests/validate_music_playback.gd
```

For manual play, start the normal project (F5), select Choose Racer, confirm, then configure Quick Race/Time Trial as before. Do not use the development kart collection as the production selection screen.
