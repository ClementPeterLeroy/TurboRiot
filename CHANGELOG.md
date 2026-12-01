# Changelog

<a id="development-history"></a>
## Development history and technical records

The complete chronological account is in [VERSIONING.md](VERSIONING.md): every phase from v0.1 through v0.7.5, including circuit development, corrective investigations, asset production and the historical version-label distinctions. This changelog retains the detailed technical entries and dated validation evidence behind that account. Version-format/maintenance policy is separate in [docs/versioning-policy.md](docs/versioning-policy.md).

Current development is **v0.7.5-dev - Race Day**, Unreleased pending developer acceptance. Original delivery-time wording, runtime labels and test counts below are retained.

## Unreleased - v0.7.5-dev - Race Day

Menu/credits and startup cinematic implementations added; remaining Race Day work and developer acceptance are pending. Runtime **0.7.5-dev**, Windows **0.7.5.0**, player-facing **v0.7.5 - Race Day**. No earlier development patch is marked released by this version advance.

### Red-shell fallback, spin input and home safe areas - 2026-12-02

- Red shells lock the selected eligible RACING opponent. Missing, finished, removed or out-of-range targets enter permanent green-style movement/speed/lifetime/ricochet behaviour through the existing ItemActor, with no arbitrary reacquisition. Target-finish cleanup falls back rather than expiring; owner-finish cleanup is preserved.
- Human PlayerInput suppresses red/green shell use through the existing spin/control-recovery state and latches rejected presses until release. Held inventory/cooldowns and AI activation are unchanged; normal drift/boost shell use remains available.
- Home button minimum heights change 48 to 43 / compact 34 to 31, gaps 10 to 8 / compact 5 to 4, preserving font sizes, widths, styling and logo dimensions. A responsive local spacer keeps the six actions above lower decoration without changing the kart showcase. Version moves to the lower-left footer. Background artwork and all other screen implementations are unchanged.
- Native shell/menu validation and before/after captures are recorded in [shell/menu polish](docs/shell-menu-polish.md). Manual criteria 455-465 append to unchanged 1-454. Version remains 0.7.5-dev / Windows 0.7.5.0 / Race Day, Unreleased.

### City Square and item contact corrections - 2026-12-01

- Reproduced City garden/avenue speed collapses to zero during asphalt travel with no brake input, with erroneous downward contact normals from the old native road trimesh. A local regular contact patch replaces the problematic collision tessellation; exact rectangle clipping preserves original collision outside accepted cells. Center-height agreement is checked within 5 mm; discontinuous/border cells keep their original collision. Visible road/source meshes, route, scenery, physics constants and AI difficulty are unchanged.
- Loot boxes already poll existing overlaps without a speed condition. Moved the contact latch after successful inventory pickup, allowing stationary retry after a full-inventory rejection while retaining one successful award per contact, respawn, feedback/audio routing and selection rules.
- Added 22 targeted checks: three human-command speeds, nine fixed-lane AI cases, stationary human/AI pickups, full-slot rejection/retry, simultaneous contact, respawn and duplicate prevention. Full verification and caveats are recorded in [contact corrections](docs/contact-corrections.md). Manual checks 446-454 extend unchanged 1-445. Runtime remains 0.7.5-dev / Windows 0.7.5.0 / Race Day, Unreleased.

### Fixed Settings page - 2026-12-01

- Replaced the scrolling form with a reusable single-page navy VIDEO/AUDIO component, equal panels, visible BACK/APPLY, electric-blue sliders, percentages and independent volume/muted icons. Removed the Controls paragraph; retained five resolutions, continuous 0.85-1.25 UI scale and VSync.
- Reused AppSettings/ConfigFile and existing Master/Music/Effects buses. Audio previews immediately; mute preserves volume and other channels. Apply stays on the page and reports save success/failure. Dirty Back asks before discard and restores saved audio only on confirmation.
- Added the requested ten-second mode/resolution preview, Keep/Revert and automatic rollback. This safeguard was not present in the inspected application. Saving follows confirmation; failed saves retain the prior saved object and restore the working display.
- Layout/transaction validation and limitations: [Settings guide](docs/settings-page.md). Manual checks 434-445 append to unchanged 1-433. Runtime/version metadata remains 0.7.5-dev / Windows 0.7.5.0 / Race Day, Unreleased. No sound assets, racing mechanics or circuit geometry changes.

### Race introductions, countdown and post-race driving - 2026-12-01

- I added a dedicated recorded race-launch confirmation that survives loading and rejects duplicate launches. Its source remains untouched; a standard PCM16 runtime copy preserves the original stereo/96 kHz recording. The unsupported authoring original is excluded from Windows export.
- I added a reusable editable cinematic camera with independent position/look-at paths for all four playable circuits and a safe grid fallback. Central configuration defaults to five-second flyover and two-second chase settling. Normal launches/restarts remove READY interaction and begin automatically after loaded grid support initializes.
- I integrated the actual fanfare (4.8305 seconds) and unchanged countdown (3.8026 seconds). Horn onsets measure about 0.012, 1.008, 2.004 and 3.000 seconds. RaceSession releases human/AI controls and timing at three seconds; START clears one second later. Existing music starts through its original architecture; pause holds presentation decoders and clock.
- I reused AI pursuit for conservative post-race driving on the same physical kart, preserving pose/velocity/model/camera. Finished ghosts cannot interfere through collisions, traffic, loot or owned/targeting projectiles. Results and remaining competitors continue without pausing or changing official finished records. Reset restores input ownership and cleanup removes obsolete controllers.
- Full/native results and remaining diagnostics are recorded in [race sequence validation](docs/race-day-sequence.md). Manual criteria 414-433 extend unchanged 1-413. Version remains 0.7.5-dev / Windows 0.7.5.0 / Race Day, Unreleased; no Grand Prix scoring/progression, handling rebalance or circuit geometry change is claimed.

### Startup cinematic - 2026-12-01

- Added independent native VideoStreamPlayer launch scene, played once per application session without skip controls or underlying menu/HUD. The actual `finished` signal begins a 0.3-second fade to black and 0.3-second existing-menu reveal; cinematic audio/resources stop before menu music starts.
- Converted the supplied MP4 to Theora/Vorbis OGV: **1280x720, 24 FPS, all 190 decoded frames, 48 kHz stereo, measured 7.930 seconds**. Preserved source bytes. Windows export explicitly includes OGV/metadata and excludes MP4; no external runtime player/codec dependency. Build-time converter validates frame counts, dimensions, rate, audio channels/rate, duration and hashes before replacing the runtime asset.
- Existing official transparent logo is a separate centered responsive TextureRect, initially invisible; actual playback position starts its smooth 0.5-second reveal two seconds before the measured end. Video uses aspect fitting/black letterboxing and supports window resizing/fullscreen.
- Reused AppSettings and existing Music bus/manager, passing prepared settings into the original application rather than reloading them. All startup input is consumed; a held-input release gate prevents accidental menu actions. Missing/incompatible streams, stopped/stalled playback and overlong playback safely fall back to the existing menu with a warning.
- Native playback **3,434/0**, actual finished signal and decoded cinematic PCM verified, transition **601 ms**; native menu **943/0**, native music **1,944/0**, circuit source audits **114/0 and 115/0**. Full suite **7,072/0**, including **297** startup/scope checks; isolated native exported-pack playback **9/0**. Details are recorded in [startup validation](docs/startup-cinematic.md). Cumulative criteria **402-413** append to unchanged 1-401. Version remains **0.7.5-dev / 0.7.5.0 / Race Day**, Unreleased.
- Preserved existing menu/credits, controllers, circuits and source media. `race_countdown.wav` changed externally during this work and was left untouched/excluded from preservation claims. An existing unsupported `Race_Selection_Validation.wav` import remains unrelated to startup. Target-device smoothness, physical input and full Windows executable acceptance remain pending.

### Collision attack follow-up - 2026-12-01

- Following continued manual reports of late collision sound, moved the project audio profile's collision playback start from 35.3 ms to **105 ms**, directly into the stronger impact body. This skips another **69.7 ms** of recording; actual contact triggers, the independent voice, intensity/cooldown and source WAV are unchanged. No pre-contact prediction or new asset.
- Full regression suite **6,775/0** and reused native wall/threat validation **12/0**. Its wall request-to-decoded-PCM sample was **70 ms** under this run's scheduling; this does not prove a physical-device latency improvement. The recording content is advanced; subjective confirmation of the original symptom remains pending. Version remains **0.7.5-dev / 0.7.5.0 / Race Day**.
- Updated README/current audio note, first-person history, validation and manual check 401. One resource-property override is recorded in a later scope fixture, preserving previous fixtures/history. No Git/GitHub operations.

### Supplied menu artwork and complete credits - 2026-12-01

- Integrated resources/px/main_UI_Background.png on the home menu and credit_UI_background.png on credits. Original 1672x941 image bytes/appearance are preserved; reusable MenuArtwork covers the viewport with centered aspect-preserving crop, without stretching, tint or an additional background overlay.
- Connected existing resources/credit.txt instead of the old embedded placeholder. Creation and Third-Party Software appear together in top-aligned 43/57 columns; every original word/entry and complete software disclaimer remain intact. Controlled paragraph spacing and responsive wrapping fit the full text without scrolling, pagination or wholesale font shrinking.
- Preserved six home destinations, logo/showcase, focus/Back/Escape/controller routes and other menus. Added the dedicated credits view to the existing AlphaMenu lifecycle; no race/HUD presentation, music, SFX, gameplay, selection or environment changes. Home safe-area spacing and version-label contrast adapt to the supplied frame.
- Updated authorized version/footer/export metadata and explicitly included the plain-text credits in Windows resource export. Data-pack and packed-application/content/layout smoke checks pass; no executable/device release is implied.
- Full headless suite **6,775/0**, native menu/layout **943/0** across five resolutions/three UI scales plus fullscreen, unchanged native music **1,603/0**, headless import passes. Native screenshots include home at 1080p and complete credits at 1080p/720p. **451** existing runtime/resource paths are preserved, with six reviewed UI/application/metadata overrides and historical fixtures retained.
- README/current guides/index, first-person history, roadmap/policy and validation updated. Checks **393-400** append to unchanged 1-392. Remaining patch work, artistic/readability/device/controller/executable acceptance remain pending. No source artwork/credit-text edits or Git/GitHub operations.

## Unreleased - v0.7.4-dev - Sound of Speed

Pending developer acceptance. Runtime **0.7.4-dev**, Windows numeric metadata **0.7.4.0**, player-facing label **v0.7.4 - Sound of Speed**. Earlier headings, developer-reported releases and exact v0.7.0-v0.7.3 titles are preserved.

### Wall timing and incoming red-shell correction - 2026-12-01

- Reproduced the shared local item-impact priority gate suppressing wall audio during a 0.73-1.02 s tail. Added a protected collision voice so actual contacts start in their notifying physics frame without waiting for or cutting off item hits; collision gain is reduced 4 dB while an item hit is active. Existing cooldown/intensity remains. A configurable 35.3 ms playback offset brings the original collision attack forward without editing WAV data or predicting contact.
- General flight rises from -18 to -10 dB with unit distance 14 m. A real red shell targeting the player wins the three-loop pool before non-threatening shells, using +1 dB, unit distance 40 m, 70 m range and 1.08 pitch. Retargeted/owned/green shells stay ordinary; retained transports do not restart. No gameplay/homing/target changes or new recordings.
- Full suite **5,835/0**, including **459 correction/scope checks**; native wall/threat **12/0** and consolidated native **42/0**. Actual first wall contact and request have identical physics frames. Native request-to-PCM **54.8 ms**; controlled 30 m incoming-red RMS approximately **29x** ordinary flight. Hardware latency/listening remain unaccepted; no universal gain or latency guarantee is inferred.
- Updated current documentation/history/README and checks **387-392**, preserving prior records and **439** existing runtime/resource paths. Only three audio implementation files change; version metadata remains **0.7.4-dev / 0.7.4.0 / Sound of Speed**. No Git/GitHub operations or release declaration.

### Consolidated audio integration - 2026-12-01

- Audited all 27 recordings and mapped actual filenames, formats, durations, hashes, events and status. Integrated nine additional existing SFX: kart_collision, spinout_grunt, kart_respawn, shell_launch/flying/hit, banana_drop/hit and mushroom_boost. The developer supplied banana_drop during implementation. All WAV data is preserved; super_mushroom_boost remains reserved by instruction, alternate music/reserve files remain unused and the existing speed-pad cue is retained.
- Reused AudioDirector, KartAudio, ItemBoxAudio, MusicManager and existing buses/settings. Added reusable RaceAudioProfile/RaceEffectsAudio/ProjectileAudio: four protected local voices, four prioritized spatial one-shots and three nearest shell loops. Local item impacts cannot be stolen by AI/collisions; quieter distant effects are culled. No extra opponent engines or framework/save system.
- Added observation-only item activation/accepted-hit, actor-expiry, identified relative contact and successful-recovery notifications. Controller, physics equations, item rules/probabilities, AI/roster/circuit data and current engine/drift/item-box/music code are unchanged. Reverse-addition source comparisons reproduce all four observer owners' task-start text exactly.
- Adaptive collisions use actual relative/normal approach speed, category-dependent pitch/gain/tail and per-pair/wall cooldowns. Genuine human spin entry plays the complete vocal once; actual successful recovery follows repositioning, clears local tails and avoids grid/restart/fall false positives. AI-only debug racers cannot trigger a human vocal.
- Successful local/AI shell launches are spatial; assigned flight loops follow existing actors without replaying and release on hit/expiry/deletion/range loss. Dedicated shell/banana impacts follow accepted hits only, with spent/immunity guards. Actual banana deployment and mushroom consumption use separate recordings; existing engine boost accent is reused. No new power-up, gameplay, HUD/VFX or menu/music redesign.
- Final headless import and full suite **5,376/0**, including **470** new audio/scope checks. Native consolidated mixer **42/0**, existing item-box **14/0**, kart **59/0**, music **2,018/0**; Blender roof/locality **114/0 and 115/0**. Sampled consolidated Master peak **0.250**, below clipping at isolated defaults. Five reviewed integration/observer paths supersede historical hashes; **423** existing runtime/resource paths are preserved. Fresh reports use v074_consolidated prefixes; historical fixtures/reports retain their context.
- README/current guides/index, first-person history, current roadmap scope, version-policy/checklist counts and validation updated. Checks **369-386** append to unchanged 1-368; version metadata checked and preserved at **0.7.4-dev / 0.7.4.0**, title **Sound of Speed**. Perceived loops/vocal/mix, physical latency, prolonged full-grid target-PC performance and exported-device acceptance remain pending. No release or Git/GitHub operations.

### Pickup and drift-entry responsiveness - 2026-12-01

- Raised item-box break gain from -10 to **-7 dB**, and drift ignition from -6 to **-3 dB**. Playback starts about **14.8 ms** into the break and **9.3 ms** into ignition, skipping their quiet lead-ins near low-amplitude stereo crossings. Original WAV data and authoritative pickup/drift triggers are preserved; no event is predicted or played before a valid action.
- Added configurable start offsets to the existing item audio component and kart audio profile. Tick/confirmation, engine, sliding, sparkles, mini-turbo release, bus levels and gameplay tuning are unchanged.
- Preserved the developer's four pre-existing local WAV revisions (break, confirmation, ignition and exit burst); recorded their task-start hashes in a later scope fixture instead of reverting them to older test snapshots. Appended manual listening checks 367-368 and updated current guides/README/history within 0.7.4-dev. Listening acceptance remains pending.

- Validation of the onset/gain correction: headless editor import, full suite **4,906/0**, native item playback **14/0** and native engine/drift **59/0**. Sampled combined item mix peak **0.269**, below clipping at test settings; source-file hashes preserved. Manual listening remains pending.

### Item box audio integration - 2026-12-01

- Integrated the existing `item_box_break.wav`, `scrolling_item_box.wav` and `item_box_confirmation.wav` without changing source WAVs/import settings. AudioDirector owns one reusable ItemBoxAudio with three fixed Effects voices: spatial collection burst, non-overlapping tick and confirmation. Removed duplicate generic pickup feedback from its item callback; existing engine/drift, music and other item cues retain their implementation.
- Added observer-only successful-collection notification carrying kart identity and inventory cancellation notification. Local kart/collection serial gates exclude AI pickups and duplicate contacts. Eligibility, box collision/respawn, reward selection/probabilities, ownership, item use and AI timing remain unchanged.
- ItemSlot emits after actual displayed icon changes and final predetermined-item assignment. Cosmetic scroll phases use 90/150/300 ms; the existing final visual at 1.9 s and two-second inventory use gate are preserved. One tick per displayed change with pitch 0.985-1.015; skipped renders cannot generate catch-up sounds. Final reveal stops ticks and plays one confirmation; cancelled/cleared/recovered/finished sequences cannot sound successful.
- Pause preserves active decoder positions and reveal timing. Restart, disposal and menu return stop old audio/disconnect old state. Existing Effects/Master settings control all new playback; no additional save system or gameplay/audio manager is introduced.
- Full suite **4,906/0**, including **451 item-audio/preservation checks**; native item mixer/visual probe **14/0**, engine/drift **59/0**, music **1,983/0**, Blender roof/locality audits **114/0 and 115/0**. Explicit later fixture authorizes five observer/presentation integration files and preserves **404** existing runtime/resource paths. Native captures and detailed results are in docs/item-box-audio.md and docs/validation.md.
- README, first-person history, audio/index/version-policy documentation and cumulative acceptance updated; checks **357-366** append to unchanged 1-356. Metadata checked and preserved at **0.7.4-dev / 0.7.4.0**, title **Sound of Speed**. Subjective tick-tail quality, mix/spatial balance, physical-driver latency, exported-device and prolonged full-grid acceptance remain pending. No Git/GitHub operations or release declaration.

### Recorded engine and drift feedback - 2026-11-30

- Replaced local engine/drift placeholders with the seven existing recordings: Engine 5, sliding 2, drift_ignition, drift_exit_brust and Spark 1/2/3. Source WAV bytes and imported PCM are unchanged; no audio asset was generated or replaced. Selected stereo-matched loop boundaries in per-instance playback metadata.
- Added reusable KartAudio/KartAudioProfile and one recording profile owned by the existing AudioDirector. Six reusable players separate engine/friction, entry/release and bounded two-voice sparkles; existing Effects/Master settings and music architecture remain intact. Standalone main.tscn delegates item cues to its one director, matching managed-session ownership.
- Continuous engine uses smooth conservative speed/throttle/measured-acceleration pitch and gain, plus a brief accepted-boost accent. It does not restart on speed changes or simulate RPM. Authoritative drift edges trigger ignition once and a single fading friction loop.
- Three sparkle variations avoid immediate repeats, apply small pitch/gain variation and progress through 400/250/180/140 ms intervals from existing drift tiers. Drift ending cancels sparks immediately. Accepted mini-turbo serials play one release burst, including same-source refreshes, while rejected/aborted/airborne/hit-interrupted drifts cannot receive success feedback.
- Pause preserves loop decoder positions and freezes feedback clocks. Recovery clears transients without restarting the engine; finish, fresh restart, unbind and menu return stop obsolete voices and disconnect old kart state. Audio observes gameplay without changing physics, charge thresholds, boosts, AI, items, identity or circuits.
- Updated current metadata, README features/dependencies/configuration/testing, first-person development history, architecture/index/version policy and roadmap current identity. Appended manual checks 341-356 to unchanged checks 1-340; no release acceptance is inferred.
- Validation: Godot headless editor import and full suite **4,455 checks / 0 failures**, including **470 audio/scope checks**; native kart mixer **59/0**; unchanged real-time music probe **1,932/0**; read-only Blender roof/locality audits **114/0 and 115/0**. Explicit preservation scope retains **371** pre-existing runtime/resource files and permits exactly five integration/version changes; historical fixtures and reports are retained. See docs/sound-of-speed.md and docs/validation.md.
- Remaining acceptance: perceived loop quality, playful pitch character, ignition/release clarity, maximum-charge density, headphone/speaker balance, physical audio-driver latency and exported-device/full-grid testing. Sampled native PCM headroom does not certify every simultaneous event or user gain setting. No spatial AI engine mix is introduced. No Git or GitHub operations performed.


## Unreleased - v0.7.3-dev - Race Interface

Pending developer acceptance. Authoritative project version is **0.7.3-dev**, Windows numeric metadata **0.7.3.0**, player-facing label **v0.7.3 - Race Interface**. The developer's exact v0.7.0/v0.7.1/v0.7.2 titles supersede earlier shorthand headings; dated changes, measurements and prior acceptance status are preserved below.

### Development-history presentation - 2026-11-30

- Refined VERSIONING.md into a first-person account of game implementations, challenges and fixes, preserving the developer's v0.2.1 correction and technical detail. Removed citations and non-game editorial commentary; standardized dash punctuation. No game behaviour, version metadata or acceptance status changed.

### Document and commit-title punctuation - 2026-11-30

- Replaced 282 occurrences of U+2014 with plain ASCII hyphens across 43 project documents, including the chronological history, technical records and archived notes. Version numbers, historical figures and acceptance status are unchanged.
- Recorded the no-U+2014 convention in AGENTS.md, version policy and README. Aligned the configuration-derived public version label and its existing interface assertion with the hyphenated title. The current commit-message draft already contained no U+2014; existing commits were not rewritten.
- Verified documentation punctuation, title/link consistency and the existing focused interface suite. This is maintenance within 0.7.3-dev; no staging, commits, pushes, tags, branches or GitHub operations.

### Chronological history reconstruction - 2026-11-30

- Rebuilt VERSIONING.md as the requested detailed development/release history from v0.1 through all v0.7.x patches, using 25 Turbo Riot briefs, 44 existing project documents, the conversation and technical implementation records. Included the full v0.6.1 circuit-authoring/correction sequence and successive v0.7 music/asset/identity/interface stages rather than replacing them with a short audit.
- Moved metadata/naming/maintenance policy to docs/versioning-policy.md; added docs/history-sources.md and aligned README, documentation navigation and AGENTS.md with those distinct roles. Existing technical change records are preserved; the earlier short overview is superseded by the full narrative.
- Retained v0.2.1/v0.5.1 historical label distinctions and the v0.6.2 Classic validation decision without inventing missing implementation or publication details. Validation passed **737 documentation/history checks, zero failures**, including preserved technical records, all 340 acceptance checks and 288 runtime/resource files. No runtime version, gameplay/resource file, acceptance result, roadmap priority or Git/GitHub state changed.

### Documentation and development-history audit - 2026-11-30

- Reconciled the supplied draft with source/registry/roster evidence, retaining the four agreed v0.7 titles and **0.7.3-dev / 0.7.3.0** metadata. Added this readable canonical history overview while preserving all original implementation records.
- Corrected the draft's six/eight identity distinction, Deep Sea naming and sandbox-versus-race readiness; retained reported underwater/carnival progress as developer reports rather than fabricated independent acceptance. The v0.6.2 championship claim remains unverified/planned, not a new released entry.
- Simplified README/current versioning, added a documentation index, archived the previous versioning prose with rebased links and reduced docs/roadmap.md to a canonical pointer. Future work is separated from implemented history.
- Recorded the developer's Grand Prix-first priority, Classic-before-Deluxe acceptance gates and multiplayer deferral without inventing a replacement multiplayer version or implementing those modes. Runtime/code/resources and cumulative acceptance checks remain unchanged. Documentation/preservation validation passed **598 checks, zero failures**, including **288 unchanged runtime/resource files** and all **340 unchanged acceptance checks**. Results are recorded in docs/validation.md; old gameplay results are not presented as a new run.

### Race Interface implementation (preceding delivery)

- Reworked the default race HUD into a square top-left inventory, outlined ordinal bottom-left position with the supplied eight-colour palette, monospaced top-right official timer/lap counter, and bottom-right cached minimap. Normal play no longer displays testing descriptions or technical labels.
- Moved existing driving telemetry behind named **F2 / testing_hud**, independently of **F3 / debug_hud**. F3 retains checkpoints, AI/presentation diagnostics and the F4/F6/F7/F8 tools; its long panel scrolls. Existing display/UI scale settings apply to both corner HUD and menus.
- Added reusable ItemSlot presentation: approximately two-second fast/decelerating icon roulette reveals the existing predetermined reward, followed by a short flash. The existing inventory owns the human use gate and reveal clock; AI delay/probabilities/ownership stay unchanged. Pause freezes it; loss, recovery, restart, finish and race disposal cancel obsolete presentation.
- Added the official logo/left-aligned six-entry home presentation and one shared 3D showcase viewport using actual driver-free kart scenes. Resource catalog maps Quick Race/Vandal, Time Trial/Stardust, Choose Racer/Grand Prix, Settings/Deep Sea, Credits/Spark and Exit Game/Wildfire. Cached scenes and one visible vehicle support brief fade transitions; showcasing never changes the saved racer or restarts music.
- Minimap reuses cached authoritative curve snapshots, includes branch routes, outlines dark roster colours and draws the enlarged player marker last. Higher-road clearance bands distinguish Circuit 8; top-down racer markers still cannot convey which level they occupy at an exact overlap.
- Updated runtime/export version metadata, current documentation, exact version-title policy, README and cumulative acceptance checks 321-340. No kart/character art, physics, AI driving, circuits, roster mappings, new modes/items or music implementation changed. Grand Prix sequencing/points UI remains absent; manual controller, fullscreen/device and artistic acceptance remain pending.

- Validation: Godot headless import, **3,985 cumulative checks / zero failures**, including **462** new interface checks; real-time music/mixer **2,140/0** and Blender architecture/locality **114/0**, **115/0**. Fifteen native screenshots cover menus, HUD layers, roulette and all four circuits; measured 1080p seven-racer means are 171.1 FPS player / 150.9 testing / 138.3 testing + debug, with sequential-sample limitations. [Architecture, files, captures and remaining acceptance](docs/race-interface.md).

## Unreleased - v0.7.2-dev - Character selection and AI identity implementation

Pending developer acceptance. Runtime/menu/HUD identify **0.7.2-dev**, Windows metadata **0.7.2.0**. Older development sections below are preserved as history; no prior release or acceptance is fabricated.

### Versioning and documentation maintenance - 2026-11-29

- Aligned project/HUD development identity to **0.7.2-dev**, Windows file/product metadata to **0.7.2.0**, and active README, roadmap, selection/asset guides and acceptance labels to the developer-confirmed development sequence: v0.7.0 menu/initial identity, v0.7.1 six-kart roster, v0.7.2 selection/AI identity and the final two kart assets.
- Reviewed README feature, play, architecture and testing sections in place; retained dated validation measurements and original implementation notes. Added the mandatory ongoing maintenance/delivery and manual-only version-control policy to AGENTS.md and VERSIONING.md. No gameplay or asset content changed; developer acceptance remains pending.

- Validation: Godot 4.7.2 headless import and **3,523 cumulative checks, zero failures**; metadata/documentation consistency passed. Historical fixtures/reports are retained with an explicit three-file metadata scope. [Maintenance file inventory and limitations](docs/version-maintenance.md).

### Additional karts - Alleycat and Sovereign - 2026-11-29

- Produced editable Blender sources and consolidated GLBs for pink Alleycat and black/gold Sovereign. Shared standard wheels/pivots/cockpit/effect attachments remain compatible; front arches steer independently of tyre spin. Alleycat has actual recessed claw grooves; Sovereign retains separate satin-black and metallic-gold finishes.
- Added wrapper/config resources, extended the development collection to eight karts and refreshed only Kat/Baron thumbnails. Their existing roster data now points to actual assets rather than the shared temporary visual; selection/AI/physics/race/music/circuit code is unchanged. No character models, rigs or animations added; character modelling is deferred to v0.8.
- Measured: Alleycat **4,348 triangles / 3 materials**, Sovereign **6,264 / 4**, each eight render objects. Eight-kart contract suite **480 checks**, preservation/material suite **262**, source steering audit **56 cases**, all zero failures. Full results and limitations are in [the asset guide](docs/additional-karts.md) and [validation](docs/validation.md). Manual art/fit/exported-device approval remains pending.
- Remains 0.7.2-dev, Unreleased. No staging, commits, pushes, tags or GitHub actions.

### Initial v0.7.2 selection implementation - 2026-11-28

- Added Choose Racer with an eight-card, four-column/two-row screen, actual cached kart previews, canonical colour strips, visible selection, mouse/keyboard/controller navigation, Confirm/Back and safe optional-preview fallback. Saved choice uses the existing settings.cfg and defaults safely to Rivet.
- Added eight centralized identity resources with fixed signature karts: Rivet/Vandal, Comet/Stardust, Dash/Grand Prix, Echo/Deep Sea, Volt/Spark, Blaze/Wildfire, Kat/Alleycat, The Baron/Sovereign. Six real kart assets are used; Alleycat/Sovereign remain explicitly unproduced and use a shared temporary visual. All characters retain the Rivet prototype pending artwork replacement.
- Replaced fixed AI names/palettes with random sampling without replacement, excluding the selected player and retaining the six-opponent cap. Participants carry one identity, intended kart and assigned visual profile; HUD/results/world names and minimap colours agree. Neutral materials and shared meshes are preserved.
- Added copied event snapshots: standalone new events draw fresh opponents; restart preserves the field; an event can span circuits for a future Grand Prix controller. Actual Grand Prix mode/points/standings UI does not exist and is not claimed implemented.
- Full suite **3,165 checks, zero failures**, including 592 selection assertions. Seven racers finish three item laps on each of four circuits without DNF; one recovery is recorded on Desert Run. Native music/mixer, import, captures and 115/114 City audits pass. Manual criteria 300-312 remain pending. [Files, roster schema, persistence, event API, screenshots and limits](docs/racer-selection.md).
- No kart handling, AI difficulty, item rules, circuit geometry, music implementation, free kart selection or character-specific stats added. No Git/GitHub operations performed.

## Unreleased - v0.7.1 - Character Selection & AI Roster System

Developer-confirmed development classification. The dated evidence below retains its original runtime metadata and validation context; no release is inferred.

### v0.7 Phase 3 complete kart collection - 2026-11-28

- Added five distinct editable Blender/GLB kart assets: Stardust, Grand Prix, Deep Sea, Spark and Wildfire. Reused the common wheelbase, pivots, seating/effect interfaces and mechanical authoring helpers; no new characters or kart statistics. Vandal, Rivet and the pre-task production pairing remain byte-identical.
- Added independent RosterAsset resources/wrappers, compatible preview profiles and a six-kart development collection. Supports common-scale comparison, individual front/rear/side views, seated/empty inspection, steering/axle animation, attachment markers and Deep Sea's optional propeller. Production menus/lineup are unchanged.
- Consolidated static geometry and materials; identical wheel pairs share mesh data while retaining independent pivots. New karts use 2,624-7,020 assembled triangles, three/four materials and six/seven render objects. Neutral swatches use vertex colours, with separate tintable paint and emissive/window surfaces.
- Full suite: **2,765 checks, zero failures**, including 384 collection assertions; final post-export asset checks also pass 384/0. Read-only wheel/body clearance audit: **40 cases, zero failures**, excluding intentional axle/wishbone-to-hub connections. Native import and 31 comparison/individual captures pass. The checks caught/fixed Boolean cutter orientation, bonnet stripe/tiny triangles and a Wildfire splitter steering interference.
- Original designs are adapted to the common chassis: shortened vintage proportions, open submarine canopy and compact fins. Art acceptance, extreme-steering hand separation, detailed seat/boot clipping, transparency/device review and future mixed-grid performance remain pending. No production race assignment or final artwork approval implied. [Exact sources, exports, wrapper paths, counts, controls, validation and limits](docs/kart-collection.md).
- Remains Unreleased, with unchanged runtime version. No staging, commits, pushes, tags, branches or GitHub actions.

## Unreleased - v0.7.0 - Menu and Music System Update

Developer-confirmed development classification. Original implementation records and their runtime metadata are retained below; no release is inferred.

### v0.7 Phase 2 character/kart integration - 2026-11-28

- Replaced gameplay visual geometry with configurable character/kart resources for the local player and every AI, across all four circuits and both existing race modes. Preserved gameplay controller, collisions, inventory, camera, AI and race algorithms. Rivet's temporary appearance is accepted for this phase; no remodelling.
- Added a generic visual adapter: pelvis-anchor attachment, independent idle/left/right pose blending, signed axle rotation, front/steering-wheel pivots, existing chassis lean and dust, twin marker-aligned boost exhausts and reset cleanup. Racer palettes use per-instance overrides only on designated purple material slots; original canonical wrappers remain purple.
- Optimised GLB export without modifying Blender masters or triangle counts: Rivet 48 objects to one; Vandal 28 to six. Shared neutral vertex-colour materials reduce runtime surfaces while preserving separate tintable slots, meshes and independent poses.
- Final suite **2,381 checks, zero failures**, including 396 integration assertions; 114 asset checks and 115/114 City audits pass. Seven racers finish three item-enabled laps on all four circuits with no DNF; City records two recoveries. Real local three-lap progression/music and native mixer pause/loop validation pass.
- Matched seven-racer 1080p sample: **200.88 -> 170.57 FPS**, mean **4.978 -> 5.863 ms**, P99 **9.308 -> 10.610 ms**. This is a measured performance cost, not a regression-free claim; broader device/circuit performance acceptance remains pending. Steering hands have no IK and prototype clipping needs manual review. Actual Grand Prix sequencing is absent; consecutive ordinary races/restarts are covered. [Architecture, files, replacement procedure, screenshots and evidence](docs/roster-integration.md).
- Remains Unreleased with unchanged runtime metadata. No Git/GitHub operations or additional roster content.

### v0.7 Phase 1 authoring foundations - 2026-11-28

- Added neutral editable character/kart Blender templates, independent Rivet/Vandal source prototypes and explicit GLB exports. Shared 20-bone A-pose rig, four initial animated poses, reference seat/collision guides, wheel/steering pivots and driver/hand/foot/exhaust attachment transforms establish a visual contract.
- Added data-driven visual roster resources, reusable imported-model wrappers, compatibility diagnostics and an isolated orbit/view/animation/pivot workshop. Existing vehicles, physics, AI, circuits, menus, music and race progression remain unchanged; no other racers or gameplay selection added.
- Godot import/native captures pass; 114 isolated contract assertions and all 1,985 existing regressions pass. Rivet: 6,100 triangles, five materials, 20 bones; Vandal: 2,456 triangles, four materials. Material count is not draw-call count.
- **Production art is not complete:** generated faceted character/clothing/hair, segmented joint topology, kart finish and batching require substantial manual refinement and fit review. No final art approval, universal proportion retargeting, full-grid performance or clipping certification is claimed. [Sources, contract, export/registration procedure, previews, evidence and limitations](docs/asset-contract.md).
- Remains Unreleased with unchanged runtime version; no Git/GitHub operations. Gameplay integration awaits explicit approval.

### Menu and music system - 2026-11-27

- Added persistent `MusicManager` Autoload with looped existing `main_menu_first.wav`, `racing_general.wav` and `racing_final_lap.wav`. Sequential configurable fades keep only one music transport audible; assets and their import settings remain unchanged.
- Existing menus share uninterrupted menu playback. Racing starts at GO; only the local validated RaceSession selects final-lap music, once per race, including single-lap races. Results return to menu music; restart/new races reset independently.
- Pause suspends the actual race decoder, plays menu music and resumes the same decoder/position, including final-lap state. Pause settings and paused abandonment retain menu continuity. Existing persistent Master/Music/Effects settings remain authoritative; sound effects and handling are unchanged.
- Added optional circuit racing/final theme metadata with global fallbacks and safe missing-asset handling. No new menus or Grand Prix implementation. Existing synthesized sound effects remain; synthesized placeholder music is no longer used by the application.
- Verification: **1,985 Godot checks, zero failures**, including 302 music assertions; real-time Dummy-mixer PCM/loop/pause validation passes, plus physical one- and three-lap local races. City locality/roof audits pass 115/114 checks. Human listening and exported-device acceptance remain pending. [Implementation, changed files, commands and limits](docs/music.md).
- Remains **0.6.1-dev, Unreleased**. No historical version entries rewritten or Git/GitHub operations performed.

## Unreleased - v0.6.1-dev - Circuit Selection & First Testing Grounds

Pending developer acceptance. Project/menu/HUD identify `0.6.1-dev`; Windows numeric metadata uses `0.6.1.0`. Historical entries below remain unchanged; no prior milestone is retrospectively accepted or released.

Initial circuit delivery: circuit selection, **two new beta test circuits without finished environments or scenery - Figure-8 Circuit and GCN Yoshi Circuit (DS)** - and corrections for racing FPS drops and Figure-8 crossing collisions. The subsequent Figure-8 and Yoshi environment assemblies below remain within this same Unreleased version. The existing reference circuit remains available. No beta release or developer acceptance is implied.

### City Square local transition fixes - 2026-11-27

- Closed both avenue/fountain frontage gaps with four shared-module houses. Replaced only the two irregular garden entrance infills/colliders with normal modular framing; relocated two existing west-side houses and added seven garden lots, including the missing land-side connection to the coast frontage. Total 128 house instances, still sharing six unchanged masters; 115 original house placements and all ten other connector meshes remain unchanged.
- Expanded the garden bend from a 10 m path to an 18 m paved apron, with a local forecourt meeting the house fronts. Remeshed only the bounded garden entrance, clipped grass beneath it and matched seam heights to actual paving. Removed clipping dust and validated imported collision triangles. Fountain paving, centreline/width resources, other streets, stairs, docks, water, kart physics and camera code remain unchanged.
- Complete suite: **1,683 checks, zero failures**; source/locality audit **115 checks**, roof audit **114 checks**, both zero failures. Native 1080p lap **74.850 s**, no recovery/camera obstruction. All seven finish three item-enabled laps with no DNF; one recovery is recorded. Manual checks **255-262** remain pending. [Exact lots, paving method, evidence and limits](docs/city-square-transitions.md).
- Kept **0.6.1-dev**, Unreleased. No next milestone, release acceptance or Git/GitHub operations.

### City Square final architectural corrections - 2026-11-27

- Reworked the six existing house masters/GLBs with closed 18 cm terracotta roof shells: gabled townhouse/narrow/merchant/harbour roofs and hipped wide/corner roofs, solid gable wall caps, seated eaves and no shared-side overhang overlap. Original facade meshes, transforms and UVs remain unchanged. All 117 instances still share six models; no individual roof tiles or inaccessible interiors.
- Corrected the actual open-sheet defect in all twelve existing architectural-link groups: added roof undersides/edge thickness, closed gable returns and bottom caps, repaired clipped base seams and separated roof vertex fans before thickening. No new decorative assets or runtime generation.
- Set back only the garden/avenue entrance architecture: eight existing houses and two connector groups, 2 m outward per side, with matching saved collision. The former pinch at route offset 1105 now has about 13.79 m facade clearance versus 9.80 m. Road, routes, widths, stairs, terrain, elevations, checkpoints, recovery, physics and camera code remain byte-identical to the pre-pass baseline.
- Verification: **1,460 Godot checks, zero failures**, plus **120 Blender/source/freeze checks, zero failures**. Native 1080p lap: 74.817 s, no recovery/camera obstruction; seven racers finish three item-enabled laps without recovery/DNF. Editor opening and headless import pass. Manual criteria **245-254** remain pending. [Architecture, exact files, visual evidence and performance limits](docs/city-square-architecture.md). Still **0.6.1-dev**, Unreleased; no Git/GitHub operations.

### City Square annotated structural refinements - 2026-11-27

- Applied the black/red/purple/orange reference annotations through targeted edits of existing masters. Widened docks 13 → 19.5 m with matching support/collision; removed the island and three houses. Added 38 reused houses and 12 named, roofed/windowed architectural-link groups while retaining 79 original street houses; removed only the 53 marked rear houses. Approved house/fountain model masters and exports remain byte-identical.
- Repositioned the four visible stair flights onto straight, junction-free footprints over continuous inclined collision. Redistributed only elevation: all curve point/handle XZ coordinates are unchanged. Added compatible graded garden grass, paving cutouts, terrain support and visible footing extensions; retained off-road handling and checkpoint rules. Corrected overlapping-surface height mapping at the left merge rather than changing kart physics.
- Added permanent structural regressions for annotation coverage, uphill/downhill/standstill/reverse driving, genuine grounding, garden exit/re-entry and both-sided dock falls/recovery. Guarded original generators against overwriting authored refinements; added collision-only refresh tooling. [Files, editing guide, evidence and manual checks 231–244](docs/city-square-structure.md). Version stays 0.6.1-dev, Unreleased; no Git/GitHub operations.
- Final verification: **1,417 checks, zero failures**; all seven finish a three-lap item race without recovery/DNF; native 1080p lap 74.817 s with no recovery/camera obstruction. Headless import/runtime and native editor opening pass. The current City performance sample averages **76.12 FPS**, down from 92.79 before the added architecture, with P99 60.81 ms; sustained target-device performance remains pending. [Actual results and limits](docs/validation.md).

### City Square race/camera launch correction - 2026-11-27

- Removed a saved +67.18084 m X translation on the City Square `Ground` environment instance. The environment/collisions had moved away from the unchanged curve, grid and checkpoints, leaving the kart unsupported and collapsing the chase camera against misplaced scenery. Corrected only that transform; retained the other local scene/resource metadata edits. No camera/handling constants or geometry rebuilding.
- Added application-level human-input launch regressions for Time Trial and Quick Race: paved support, countdown/control activation, actual acceleration/grounding, active camera target/distance and visible kart framing. Complete suite **1,312 checks, zero failures**; native launches **12 checks, zero failures**. Added manual checks 229–230. Still 0.6.1-dev, Unreleased; no Git/GitHub actions. [Evidence and launch instructions](docs/validation.md).

### City Square feedback corrections - 2026-11-27

- Widened city streets/stairs from 10 to 20 m, retained 22 m avenue/plaza approaches, removed obstructing avenue-end placements, and assembled continuous terrace lots using the approved house models. The current site has 135 house instances; all six house GLBs and Blender masters remain byte-identical. Existing corner-house modules are reused.
- Removed the road closure's coincident-cap collision seam that reproduced a 4.4 m sideways solver displacement at the finish. Closed the avenue/fork paving gaps and levelled the plaza landing before the broadened junction. Three-lane finish/plaza physics regressions now retain normal motion without lateral ejection.
- Moved the last avenue checkpoint before the fork and widened avenue coverage. Added resource-configured connected garden runoff to both checkpoint extents and legal-progress corridors, retaining ordered/directional/travel validation and water recovery.
- Hardened native-editor initialization with deferred helper generation, a reusable rebuild queue and idempotent material overrides. The initial native signal-11 crash was intermittent, not a proven GDScript exception; three native full-scene opening checks pass, with developer-session confirmation still required. [Diagnosis, changes, evidence and manual checks 222–228](docs/city-square-feedback.md). Still 0.6.1-dev, Unreleased; no Git mutations or GitHub operations.
- Final validation: **1,300 checks, zero failures**, headless import/runtime pass; native lap 74.567 s with zero recovery/camera obstruction. All seven finish the final three-lap item race, two recoveries total. Stair-sector times are now 9.3667 / 9.4000 s without recovery. The isolated current 1080p comparison averages 127.11 FPS on Circuit 8 / 96.52 on City Square; City P99 is 35.88 ms, so sustained minimum-60 performance remains unaccepted. [Detailed results](docs/validation.md).

### City Square initial construction - 2026-11-27

- Added City Square through the reserved `delfino_square_ds` entry: traced avenue, fountain plaza, technical parallel streets, supported open wooden docks and grass gardens. Built six reusable original house models and 206 deterministic instances, authored surfaces/junctions/stairs, coast and simple water. No decorative scenery or speed pads.
- Added reusable authored-track loading and directed branch stations for common checkpoint/ranking validation, AI route choice and route-aware recovery. Left/right city streets share a 5.4 m drop and effectively identical 120.1596 m lengths, with one long versus three short stair flights. Existing recovery handles genuine water falls at a track-specific threshold; other track defaults remain intact.
- Source/capture/test evidence and known limitations are in [City Square](docs/city-square.md). Measured traversal time still differs by approximately 1.35 s; traffic can require AI recovery and earlier item-race runs included a DNF. These are outstanding beta tuning issues, not accepted gameplay. Version remains 0.6.1-dev, Unreleased; no Git mutations or GitHub actions.
- Final regressions: 1,274 checks, zero failures; headless import/runtime pass. Native lap completes in 75.483 s without recovery/camera obstruction. Joined decorative stair treads to actual road cross-sections, shared branch resources directly in gallery previews, and corrected a render-frame-dependent analog-repeat test to wait for its real timer. Cumulative manual checks 214–221 append to preserved history; [validation and performance comparison](docs/validation.md) distinguish passing runs, earlier failures and remaining limits.

### Circuit selection gallery - 2026-11-26

- Replaced the technical vertical list with reusable visual cards, large cached authoritative-curve outlines, clear selection/focus treatment and a single selected-circuit description. Three playable cards fit together without vertical scrolling; additional registered tracks use horizontal focus scrolling. Existing logo/colors/theme and menu audio are reused.
- Player names are Desert Run, Circuit 8 and Serpent Coast, with unchanged launch IDs/paths. Metadata records Legend Park, Riot Arena and Sunhaven Square for deferred authoring/catalog entries; unavailable entries remain outside the normal gallery without invented outlines or launch scenes. Internal reference/category information remains in metadata, not player cards.
- Mouse, arrows/D-pad, Enter/A, Escape/B and analog navigation retain separate selection/Start actions. Analog deadzone/repeat/release, responsive layout, return-selection persistence, both race-mode launches and normal-menu teardown are covered by regression tests. No circuit meshes, physics, scenery or version metadata changed. [Implementation, screenshots and validation](docs/circuit-gallery.md). Manual checks 208–213 appended; version stays 0.6.1-dev, Unreleased. No Git mutations or GitHub operations.

### Circuit 8 final polish - 2026-11-26

- Following developer approval of the stadium/environment direction, removed only the gantry's baked wordmark and placed the supplied official transparent Turbo Riot artwork on both faces at its original aspect ratio. Runtime PNG is byte-identical to `references/brand/logo_overhead.png`; original source, arch structure, lights and surrounding architecture remain intact.
- Added two authored, flush centerline speed pads at route offsets 278 m and 614 m. Both reuse BoostPad and its existing directional boost, occupancy latch, cooldown, surface/feedback and player/AI behavior: 1.25× strength, 1 s duration, 5 m/s entry impulse, 2 s cooldown. Optional visual skin supplies original cyan/ivory chevrons without changing existing pad defaults or adding movement physics.
- Full suite **1,183 checks, zero failures**, including 29 new branding/pad contracts. Three-lap seven-racer item race and native 1080p lap complete with zero recoveries; both pads activate for real AI input and human-input fixtures, with no approach lift-off. Manual criteria 203–207 appended. [Exact file scope, screenshots and validation](docs/figure8-final-polish.md). Version remains 0.6.1-dev, Unreleased; no Git mutations or GitHub actions.

### Circuit 8 stadium environment and immersion - 2026-11-26

- Built the requested environment around the unchanged reconstructed road: continuous structural deck/girders, four grounded piers and abutments, supported grass approaches and retaining toes; fifteen curved nine-tier canopy stands with modeled seats, stairs, closed backs and batched crowds; eight detailed garage bays, observation/balcony frontage and race-control tower.
- Added a braced branded start gantry, decorative light/timing panels, service apron, original signs, continuous metal safety rails, opaque catch fencing, varied perimeter architecture, six lighting masts and modest turf/planting. Ten editable Blender sources/GLB exports and six native module scenes form an organized stadium assembly. Offline tools guard replacement of artist edits; runtime only binds presentation and detail visibility.
- Preserved the exact road-study scene as an archive and retained all driving geometry, handling, race, recovery and camera systems. Added 21 stadium assertions: **1,154 checks, zero failures**. Seven-racer three-lap item race and native 1080p Time Trial finish with zero recoveries; 2,184 camera-ray samples detect no obstruction. Manual criteria 193–202 appended. [Assets, screenshots, test evidence and limitations](docs/figure8-stadium.md). Version stays 0.6.1-dev, Unreleased pending developer acceptance; no Git operations.

### Circuit 8 reconstruction - Milestone A - 2026-11-26

- Audited the road and rejected environment composition before rebuilding. Preserved all horizontal interpolation positions and 15 m width; replaced independently chosen handles with a periodic smooth cubic and extended the approximately 8 m rise across 195/205 m approaches. Measured maximum grade falls from 12.55% to 7.69%; minimum sampled turn radius increases from 21.22 m to 24.40 m. Road rows now sample at 0.5 m with continuous batched temporary kerbs and neutral barrier visuals.
- Archived the exact previous Figure-8 scene and authored placement overrides; its scenery/assets remain intact and its 13 environment contracts still run on that archive. The active circuit is a road study. Terrain/structural bridge, curved stadium/pits and final safety/lighting remain milestones B–D, not implemented or accepted. Saved Curve3D remains editable; an offline reconstruction tool explicitly guards replacement of subsequent scene edits.
- Added 17 road-geometry assertions; full suite **1,133 checks, zero failures**. Retained crossing/contact/handling regressions pass. Seven-racer three-lap item race and native one-lap Time Trial complete with zero recoveries. [Audit, screenshots, evidence and remaining defects](docs/figure8-road-reconstruction.md). Manual checks 188–192 appended. Version remains 0.6.1-dev, Unreleased pending developer acceptance; no Git mutations.

### Banana spin direction correction - 2026-11-21

- Changed banana rotation from 540° to 360° through its existing ItemDefinition, eliminating the forced backward-facing finish for both human and AI racers. The physical spin, 1.65-second disruption, slowdown, grip/control recovery, hit immunity and shell reactions retain their existing behavior. No heading snap or separate movement implementation added.
- New real-body regressions reject the prior reversal and require both human/AI victims to finish facing and moving forward on a straight. Historical 540° entries remain preserved; current tuning/docs and manual criteria 185–187 are updated. Version remains 0.6.1-dev, Unreleased pending developer acceptance.

### Yoshi coastal environment assembly - 2026-11-21

- Replaced Yoshi's greybox ground with a grass island, sand rim and low coastal cliffs, surrounded by subtle animated opaque sea. Preserved its road Curve3D, layout/elevation, driving collision, colored barriers, gates, AI and kart/camera systems.
- Added 21 reusable broadleaf trees, 12 flowerbeds, two collidable short arched garden tunnels, two paddock houses, a control tower, two start-area canopy stands and a pedestrian square/walk. New Blender sources, GLB exports and independently editable native scene instances are included. Stand geometry is shared with Circuit 8; no runtime scenery scattering or generation. See [asset/editing guide and screenshots](docs/yoshi-environment.md).
- Full suite: **1,114 checks, zero failures**, retaining 1,103 and adding 11 Yoshi environment assertions. Sampled tunnel headroom is at least 9.768 m. Manual criteria 177–184 appended; developer/artistic acceptance remains pending.
- Same-process native 1080p full-field benchmark: **130.9 → 126.7 FPS**, P99 frame time **15.91 → 15.02 ms**. These are short-run hardware-specific measurements, not a universal minimum-FPS guarantee. Version stays 0.6.1-dev; no Git actions performed.

### Circuit 8 environment assembly - 2026-11-14

- Preserved the complete Figure-8 road/Curve3D/elevation, driving collision, colored boundaries, 24 gates, AI route, recovery and kart/camera mechanics. Added a separate Blender-authored gold bridge shell with 0.7 m deck thickness, four clear-of-road piers, two reusable six-tier canopy grandstands, four modest approach verges and four editable race flags. Blender sources and GLB exports are included; no reference artwork or advertising assets enter runtime resources.
- Added native modular environment scenes with simple structural collision, shared meshes/materials and original Turbo Riot banners. TrackDefinition now retains authored source-scene children rather than discarding them; procedural Generated geometry remains separate. Other circuit environments and owner-authored Blender files are unchanged. See [editing workflow, screenshots and validation](docs/figure8-environment.md).
- Full suite: **1,103 checks, zero failures**, including 13 new environment assertions and the unchanged 52 crossing regressions. Physical seven-AI three-lap item race and native one-lap Time Trial pass; sampled underpass clearance is at least 4.641 m. Manual acceptance criteria 167–176 appended without replacing previous checks.
- Controlled same-process 1080p full-field benchmark on RTX 3070 Ti: **170.4 → 164.5 FPS**, 99th-percentile frame time about 12.63 ms in both cases, approximately 20 extra draw calls and 52 additional collision shapes. These are measured short-run results, not universal minimum-FPS or sustained-120-FPS guarantees. Version remains 0.6.1-dev, Unreleased pending developer/artistic acceptance; no Git actions performed.

### Bikini Bottom test_v2 recovery wiring - 2026-11-13

- The new `Bikini_bottom_test_v2.tscn` lacked the original sandbox's recovery setup and reverted to shared limits, reproducing low/outer-road resets. Attached the existing imported-road recovery script and explicitly bound the v2 road/kart. Bounds now derive from that scene's road at startup; no model, collision, spawn, camera or shared controller changes.
- Extended the same physical regression tests to both test scenes. Before wiring, v2 fails four assertions; afterward all **1,090 checks pass**. Headless import and a direct v2 runtime smoke also pass. Manual checks 165–166 added; version remains 0.6.1-dev, pending developer acceptance.

### Bikini Bottom evaluated-road export - 2026-11-13

- Diagnosed the missing road in the owner's new environment exports: the Curve/Geometry Nodes road node had no mesh reference in GLB, while buildings and seabed exported normally. Created a separate `bikini_bottom_test_track_mesh.glb` using in-memory evaluated road conversion, preserving the saved Blender source and earlier exports. Godot headless import and mesh-surface verification pass.
- Documented the repeatable non-destructive export procedure in [Blender road export](docs/blender-road-export.md). This does not replace the existing driving-test model/collision, add race integration or establish full-environment performance acceptance. Runtime version remains 0.6.1-dev.

### Bikini Bottom sandbox recovery correction - 2026-11-12

- Reproduced valid-road resets caused by the shared fall threshold of −8 m and X bounds of ±178 m: the imported blockout reaches about −12 m elevation and extends beyond ±178 m. The Bikini Bottom test scene now computes its own world-space recovery envelope from the imported road on startup, with configurable 12 m horizontal margin and 10 m fall clearance. Shared recovery defaults, kart physics, model geometry/placement and the authored safe spawn remain unchanged.
- Added 14 regressions: both original reset paths reproduced, real kart contact retained at low/outer road locations, every road collision triangle inside the envelope, out-of-bounds/fall/manual recovery, spawn support, cooldown and unchanged shared defaults. Full suite: **1,076 checks, zero failures**. Permanent manual criteria 162–164 extend the existing checklist. This is a sandbox correction, not completed Blender race integration or developer acceptance; version remains 0.6.1-dev.

### Circuit racing performance correction - 2026-11-11

- Reproduced Yoshi's racing-only slowdown with overlays off. Profiling localized expensive kart motion queries against the full concave asphalt mesh and unnecessary per-frame rebuilding/drawing of the 8,927-point minimap route.
- Flat, unbanked asphalt now uses convex sections with the same top vertices and road footprint. Elevated/banked roads retain their triangle collision, including Figure-8's crossing. Cached display-sized minimap paths redraw on configuration/resize; a separate layer keeps racer markers live. Handling, camera, AI difficulty, items and scenery remain unchanged.
- Same-process, same-GPU native seven-racer A/B at 1280 × 720 measured Yoshi **10.5 → 77.4 FPS**, reference **48.4 → 116.9 FPS**. These are hardware-specific results, not guarantees. Added 21 collision/minimap assertions and manual criteria 157–161; full suite **1,062 checks, zero failures**. See [performance diagnosis and benchmark](docs/circuit-performance.md). Version remains 0.6.1-dev, Unreleased pending developer acceptance.

### Figure-8 crossing collision correction - 2026-11-11

- Reproduced the upper-road stop as an opposing false wall contact inside the inclined asphalt collision, caused by the kart's sharp box underside catching a triangle edge. Disabling barriers did not remove it; the original box still fails the new regressions.
- Replaced the single kart box with an upper box and two native spherical lower contacts, retaining the combined 1.25 × 0.75 × 2.1 m bounds and broad side-contact surfaces. Shared human/AI scene; no controller constants, road geometry/elevation, barriers, surfaces, camera or jump/contact corrections changed.
- Added 52 physical crossing/contact assertions and manual criteria 152–156. Full suite: **1,041 checks, zero failures**, retaining all prior tests without relaxed tolerances. Tests cover normal/boosted/opposite-direction upper traversal, lower underpass, multiple lanes, complete collision-contact reports, terrain detection and dimensions. Restoring only the original box fails 13/52 crossing checks. See [diagnosis and validation](docs/figure-8-crossing-fix.md).

### Initial circuit delivery

- Added Circuit Selection after Quick Race/Time Trial configuration, three selectable entries, geometry-derived previews, selected/availability state and keyboard/mouse/controller navigation. RaceSetup carries the circuit ID through Back, loading, fresh restart and per-mode preferences.
- Added reusable TrackDefinition/TrackRegistry and two original greybox track scenes traced from the directly inspected private DS overhead maps: Figure-8 Circuit and GCN Yoshi Circuit (DS). Shared grid, ordered gates/finish, cached AI route, surfaces, recovery bounds and circuit-local pickup fractions feed the existing race controller. The original reference circuit and its exact three item rows/pads/ramp/runoff remain preserved.
- Extended the road mesher with opt-in authored elevation/banking, normalized cross-sections and slope normals. The developer approved a simple raised Figure-8 crossing; conservative heights are documented assumptions. Yoshi remains flat. Curvature-constrained trace fitting fixes initially detected inner-edge folds without changing driving physics. Height-aware AI route acquisition distinguishes crossing decks.
- Added the same curve-derived minimap to menu previews and the race HUD, with player/AI indicators. Private annotated source traces, overlays and side-by-side comparisons remain ignored under `references/analysis/`; native geometry-only renders and numerical comparison reports are in `artifacts/`. No Nintendo artwork or source assets enter runtime resources.
- Added geometry/topology/grid/gate/recovery/navigation/mode/switch/restart regressions, native menu/Time Trial captures and cumulative manual criteria 120–151, preserving 1–119. Seven AI completed item-enabled three-lap races on both new circuits; native Time Trials also complete. Detailed test results, scale assumptions, source-fitting limitations and manual review procedures are in [Testing Grounds](docs/testing-grounds.md) and [validation](docs/validation.md).
- Updated current metadata, README, architecture, controls, versioning and roadmap. Original circuit development remains within Testing Grounds; Baby Park, Wario Stadium (DS) and Delfino Square (DS) are deferred. v0.7+ scope is preserved. No staging, commits, pushes, tags, releases, GitHub actions or remote mutations performed.

## Unreleased - v0.6.0-dev - Playable Alpha

Pending developer acceptance. Current project/menu/HUD use `0.6.0-dev`; Windows numeric metadata uses `0.6.0.0`. Local commit labels v0.5.0/v0.5.1 do not establish acceptance; all earlier entries below and the developer-reported v0.3.2 baseline remain preserved.

### Added

- Application entry scene with Main Menu, Quick Race, Time Trial, Settings, Credits and Exit; responsive scrollable pages, consistent focus/hover states, keyboard/mouse/controller navigation and explicit A/B UI bindings.
- Central validated RaceSetup, per-mode preferences, existing-circuit initialization/READY/countdown/results flow, fresh-scene restart and complete disposal. Quick Race supports 0–6 AI, three existing difficulty profiles, laps defaulting to three and available controller assignment. Time Trial has one human, no AI/competitive items, lap/total results and the same fresh restart/menu flow.
- Pause overlay with Resume/Restart/Settings/Main Menu. PAUSABLE gameplay stops physics, AI, race/item/boost/spin timers together while UI/audio remain responsive. Focus loss and assigned-controller disconnect pause; resume guards held item input. Overall completion clears competitive effects and seals timers; results remain interactive while existing DNF/other-racer policy is preserved.
- ConfigFile display/audio persistence and safe defaults/range validation: window/fullscreen, common resolutions, VSync, UI scale, independent Master/Music/Effects volumes/mutes. Live audio preview can be cancelled; controls reference is included. Canvas expansion and menu scrolling support different aspect ratios.
- Modular audio director, separate bounded UI/race voice pools, persistent speed-modulated engine/drift/music loops and original synthesized placeholder cues for required menu/race/item/lap/finish events. Managed item sound delegates centrally; raw race fixtures retain compatibility. No external music or samples downloaded.
- Alpha lifecycle/settings/audio/input tests, native menu/display/pause/race/Time Trial captures and permanent manual criteria 105–119, preserving all previous checks.

### Integration and scope

- Existing race scene remains the raw authoring/test fixture, wrapped by the new application. Small changes add managed shortcut/result routing, device assignment, safe deferred focus, overall-completion and wall/item/accepted-boost audio hooks. Handling, source geometry, camera/interpolation, surface/drift/spin and projectile mechanics are retained.
- Approved roadmap amendment: v0.6.0 contains no new circuits; v0.6.1 owns Testing Grounds & Circuit Framework and original/private educational circuit development. v0.7 retains Graffiti Speed / Graffiti Impact and full identity/audio work; unrelated future milestones are preserved. Canonical and documentation roadmap pointers are synchronized.
- Metadata, README, controls, architecture, version table, cumulative checklist and validation updated. v0.4/v0.5 are not retrospectively accepted or released.

### Validation and limitations

- Baseline **842 checks, 0 failures**; expanded suite **925 checks, 0 failures**. Headless import/runtime validation and native application/display checks pass; actual results and procedures are recorded in `docs/validation.md` and `docs/playable-alpha.md`.
- Native validation includes 720p/1080p, 4:3 at 125% UI scale, window/fullscreen transitions, engine pause/restart and complete physical Quick Race/Time Trial flows driven by test AI commands. These are not physical-controller, human driving, audio-mix or developer acceptance claims. Exported builds, DPI/multiple-monitor coverage and real devices remain manual work. Audio/visual menus are temporary, not v0.7 branding or soundtrack.
- No staging, commits, pushes, tags, releases or GitHub/remote actions by Codex.

## Unreleased - v0.5.0-dev - Power-Up Mayhem

Pending developer testing/acceptance. Project/HUD identity is `0.5.0-dev`; Windows numeric versions are `0.5.0.0`. This is not a release. The v0.4.0 Unreleased record and all earlier history below are preserved.

### Power-Up Balancing & Feedback correction - 2026-11-10

This correction remains inside **v0.5.0-dev**. Read-only local history showed HEAD `0d69490` (v0.4.0), no tags and v0.5.0 explicitly Unreleased; no v0.5.1 version or release is introduced. Earlier entries below are preserved.

- Mushroom-only sand/grass acceleration, speed-cap and grip immunity now composes through BoostController/SurfaceDetector. Detection/name/resistance remain live; expiry smoothly restores terrain penalties. Independent source timers prevent retained pad caps from extending immunity. Pads and mini-turbos alone retain their previous terrain behavior.
- Reusable KartEffects spin/recovery state now rotates the actual CharacterBody/collider: red/green shells turn 360° over 1.35 seconds; bananas turn 540° over 1.65 seconds. One bounded planar hit reduces momentum substantially, impairs input and then restores traction/control over 0.35 seconds. Inertial sliding avoids scripted circles, while final physical heading affects driving. Configurable tuning, whole-reaction overlap protection and recovery/restart/finish cleanup are shared by human/AI.
- A physics-interpolated traction-heading child keeps the chase view steady while the kart spins visibly. Existing camera moving-target integration, vertical contact, ramp/jump rules, visual animation and collision geometry remain. No vertical bob, shake, teleport or artificial zero-speed reset is added.
- Reusable screen-space speed lines for mushroom/pad activation: brief burst, subtle sustained radial edge streaks, strength-scaled intensity and smooth fade. Camera/canvas projection supports different resolutions/follow positions; lines stay behind the HUD and avoid the central kart area. Mini-turbos alone do not activate them. F3 adds immunity/spin/control telemetry.
- Added permanent checks 91–104 without changing checks 1–90, balancing/state/real-body tests, native 720p/1080p previews, distinct seeded AI reports and prefixed native presentation traces. Current implementation/controls/architecture/validation docs are updated; ROADMAP and version metadata retain their scope/values.
- Validation: baseline **691 checks**, expanded **842 checks, 0 failures**; all 12 native presentation scenarios pass at 60/120/uncapped rendering. Seven AI finish item-enabled races on all three difficulties, including a three-lap Challenging run with 29 pickups, 28 uses and one ordinary recovery. Details and limits are in `docs/validation.md` and `docs/power-up-balancing.md`.
- Developer acceptance remains pending, including real controller feel, spin recovery/motion comfort and line intensity. No staging, commits, pushes, tags, releases or GitHub actions performed by Codex.


### Added

- Shared data-driven ItemDefinition/catalog, one-slot KartInventory and DrivingCommand item activation for human and AI. Space / Pad B activates on a new press; full inventory cannot consume/replace a pickup. Weighted pool contains only 5A–5D; 5E is reserved.
- Mushroom acceleration/speed boost, bounded-turn red-shell homing with forward fallback, non-homing green shells with swept thin-wall ricochets, and settling banana traps. Bounded hit impulses/speed/grip penalties, owner grace, repeat-hit protection, lifetimes and active-object caps preserve driving controls and race rules.
- Four reusable original low-poly item models, native SVG HUD icons, jewel-panel/question-mark loot-box scene, float/rotation, atomic Area pickup and configurable five-second respawn. Private reference PNGs remain ignored and unused at runtime.
- Exactly three editor-visible rows of four boxes, projected from inspected blue-map anchors and spaced across the existing road. Reusable row resources expose anchor/count/spacing/respawn; no circuit geometry changes.
- Contextual AI box-lane selection and item use through the same inventory/command/physics rules. Item HUD name/icon/readiness, bounded feedback rings and pooled synthesized spatial cues.
- Permanent manual checks 66–90, item/momentum/real-pickup/projectile/lifecycle tests, item-enabled AI race reports, native model/row/HUD captures and a sustained seven-item rendering benchmark.

### Changed and fixed

- Kart contacts no longer receive the static-wall speed-retention penalty. A common post-movement solver deduplicates actual pairs and exchanges mass-weighted normal momentum from relative closing speed, preserving tangential motion and avoiding additive contact energy. Existing world-wall sliding/retention remains.
- Pads now apply one initial arrow-aligned impulse and temporary bonuses. Removed the continuous propulsion/yaw authority branch; steering, braking and drift are available immediately, including reverse entry. Pad/mushroom overlap retains stronger caps/longer timers under default policy without additive stacking; mini-turbo rules remain.
- Recovery clears inventory/combat effects/pending impulses; restart/Return to Ready clear all inventories, actors, traps, box timers, feedback and AI item state. No item effect can grant checkpoints or race progress.
- Metadata, roadmap, architecture, controls, README, audit and validation describe v0.5 development. Prior ground/ramp and camera/render-pose corrections, source circuit and saved Challenging difficulty remain.
- Updated explicitly superseded regression assumptions: pad tests measure the initial impulse and immediate control rather than a prolonged lock; kart collision retains nonpenetration coverage and gains moving-pair momentum tests rather than requiring a full stop. Pre-item fixtures disable ItemSystem; new integration tests and real item races enable it.

### Validation and limits

- Baseline **568 checks, 0 failures**; expanded suite **691 checks, 0 failures**. Headless import/runtime validation and native review captures pass; details and real AI race/performance evidence are in `docs/validation.md`.
- Seven AI completed a three-lap item-enabled race, with 30 pickups, 27 uses, zero recoveries/DNFs. Manual art/feel/controller/high-speed visual acceptance remains pending. Homing is bounded pursuit, not obstacle navigation; dense contacts use a simple sequential solver. Performance observations cover one Windows/GPU setup.
- No staging, commits, pushes, tags, releases or GitHub actions performed by Codex.


## Unreleased - v0.4.0-dev - Racing Competitors

Pending developer testing/acceptance. Project/HUD use `0.4.0-dev`; Windows numeric fields use `0.4.0.0`. No v0.4.0 release, tag or publication is claimed.

### Added

- Default seven-kart field (one human/six AI), configurable opponent count, three difficulty resources, curve-following staggered grid, per-driver colours/names and simultaneous countdown/GO.
- AIInput implements the existing DrivingInput/DrivingCommand contract and reuses the shared kart controller/config. Cached circuit-derived pursuit, curvature/braking-horizon speed planning, bounded steering, drift/mini-turbo decisions and shared-API recovery for stalls/off-road/missed gates. No AI transform driving, physics advantages or rubber-banding.
- Straight-line traffic passing with lane occupancy checks, retained side/target, smooth lane transitions, close-traffic braking and return to the line. Lane interpolation initializes at the actual grid/recovery offset to prevent an initial inward swerve.
- Independent CompetitorState/RaceSession data per kart; legal route/travel-constrained live ranking, subtick ordering of simultaneous finishes, continued AI racing after human results and configurable finish grace/timeout DNF. Finishers become nonblocking until restart.
- Position/lap/time HUD, live result standings with names/times/RACING/DNF, optional F3 line/waypoints/targets and selected-driver telemetry; F8 cycles AI debug selection. Presentation A/B controls remain available.
- Competitor unit/integration tests, physical overtake and kart collision checks, real AI-only/mixed races, rendered race capture and one/seven-kart native benchmark. Manual acceptance checks 50–65 appended; all previous checks and v0.3.2 visual-stability coverage retained.

### Changed

- RaceManager coordinates the whole field while preserving its player `session`/movement API. Kart collision mask now includes other kart bodies; all competitors share identical movement/handling rules.
- Restart/Return to Ready reset the entire field; recovery/finish/reset samples remain competitor-local. Cached line data rebuilds with track geometry without duplicating opponents.
- Current roadmap/README/versioning/architecture/controls/validation updated for v0.4.0 development. Source circuit geometry, controller dynamics, camera and visual-oscillation corrections are preserved.

### Validation and limits

- Before implementation: 519 checks, 0 failures. Final expanded suite: **568 checks, 0 failures**. Physical race/render/performance results are recorded in `docs/validation.md` and `docs/racing-competitors.md`; automation does not claim manual acceptance.
- Passing is basic and primarily on straights; hard blocking can require shared recovery. Performance observations cover one Windows/RTX 3070 Ti Laptop GPU configuration. Real devices/feel/controller/export testing remains pending. No networking, split-screen, items, weapons, new circuit, selection menu or persistent leaderboard.
- No staging, commits, pushes, tags, release creation or GitHub actions by Codex.

## v0.3.2 - Persistent Visual Oscillation fix - developer-reported released baseline

The v0.4.0 brief identifies v0.3.2 as the latest released baseline. Local history contains commit `96934a4` with that title, including the shoulder-contact correction, camera/shared-render-pose interpolation and moving-target follow, retained A/B diagnostics and 519 passing automated checks. No local tags are present. That commit's project/HUD/export metadata still read `0.3.0-dev` / `0.3.0.0`; no release date, tag or corrected historical metadata is invented here. See `docs/v0.4.0-audit.md`.

The earlier v0.3.0/v0.3.1 entries below are preserved as originally recorded. Their development/pending wording is historical, rather than a new assertion about the developer-reported v0.3.2 release. Granular manual checkbox results are not reconstructed from a release label.

## Historical development record - formerly Unreleased

### v0.3.1 - Corrective Patch

Corrects v0.3.0-dev - Arcade Handling. Implementation and automated validation are complete; developer manual acceptance and release remain pending.

#### Fixed and changed

- Reinspected all three private references at their actual `references/` location. Re-proportioned the closed source curve and 14.4 m road from the overhead; authored the stepped outer fence and T-shaped infield fence independently at 0.18 m/pixel. Smoothed corner tangents to keep road/shoulder triangles valid. Added two intentional infield grass openings, matching grass footprints and more distant hills. The optional generic rectangle is disabled for this circuit.
- Added editable BarrierRun points/gaps and configurable five-block red/blue/yellow/green groups, continuous around corners and resource seams. Blocks and colliders use identical endpoints; closed runs preserve complete colour cycles.
- Repositioned twelve gates after corners and widened them asymmetrically to enabled physical boundaries and connected route sectors. Legal sand/grass lines now count. Finite height/outer polygon/route-window checks, expected order/direction, minimum interval travel and oversized-sweep rejection preserve route validation; recovery resamples the guards.
- Directional pad entries now accelerate toward pad forward, including reverse/wrong-heading entries, with bounded acceleration/yaw during a configurable redirect phase. Pad duration/latch/cooldown remain; strongest-wins preserves a stronger active cap/longer timer while always applying pad direction. Mini-turbos retain normal kart-forward movement.
- Added one reused lightweight cylinder shape for procedural trunk obstacles; foliage remains non-solid. Moved the optional sand ramp outward to clear the wider road.
- Added a short obstacle-verifying ray for sustained wall jams that report floor-only slide contacts, preserving existing recovery gates/cooldown.
- Appended manual checks 27–36 and added corrective geometry, gate coverage/off-road laps, directional pad and real trunk/foliage scenarios. Updated earlier synthetic race fixtures to feed continuous movement; retained the accepted v0.2.0 checklist and all earlier scenarios. Actual results are recorded in `docs/validation.md`.
- Recorded as v0.3.1 - Corrective Patch following v0.3.0-dev - Arcade Handling. Unreleased and awaiting developer acceptance. This documentation update leaves project/HUD/export build metadata unchanged; no Git mutations or GitHub actions.

#### Known limitations

- The new runoff correction still needs developer manual acceptance. Automated/visual validation does not carry forward manual acceptance to new geometry.
- Profile edits must avoid intersecting neighboring roads or creating tight/overlapping outer contours; arbitrary edits are not automatically repaired.
- Legal runoff is included in route-owned checkpoint corridors; large or irregular custom layouts require reauthoring fractions/windows and validating coverage. Recovery remains at the latest valid road checkpoint.
- Human driving feel, real controller hardware, manual checks 1–49 and packaged Windows export remain unverified for this new build. Automated/visual checks are reported separately.
- Surface regions assume the current flat sand/grass terrain; banked or layered original circuits need authoring review. Grass is a tagged polygonal region over the continuous sand support collider, avoiding a new collision step.
- The ramp is an optional test feature in runoff, not a route shortcut. Keep authored ramp inclines below the body's floor-angle limit.
- Camera obstruction uses a ray rather than a swept camera volume; very tight geometry/corner clipping still needs manual review. Small barrier shadows may show aliasing.

### v0.3.0-dev - Arcade Handling

Full handling development patch, pending developer acceptance. Metadata remains `0.3.0-dev`; this is not an accepted/released v0.3.0 build. The geometry correction was implemented and its 203 checks passed before adding surface/drift/boost/jump physics.


#### Persistent visual oscillation - second investigation, same version

- Recorded the developer's manual report that high-speed visual porpoising remains despite `Ground true`; retained the validated shoulder-contact fix. Compared v0.2.0 through v0.3.1 history read-only. Cosmetic pitch/roll and wheel animation were new in v0.3.0, while raw-target render-loop chase smoothing predates it; the straight A/B trace did not implicate cosmetic pitch or camera obstruction.
- Reproduced camera-to-kart screen-space oscillation at mismatched render/physics rates. Enabled physics render interpolation, made the camera position/focus/look point use one shared interpolated target pose, and excluded the camera/render-updated Visual local transforms from double interpolation. Replaced endpoint-only position lerp with exact exponential follow of a moving target at the same smoothing rate; orientation smoothing and driving physics remain unchanged.
- Added retained A/B diagnostics: F4 cycles Normal / Static visuals / Fixed camera orientation / Minimal rendering, F6 toggles optional transform/screen-position CSV, and F7 tests 60/120/uncapped rendering. F3 shows the active mode and measured rates. Diagnostic modes never change kart motion/configuration.
- Added 28 presentation assertions, a native multi-rate renderer probe, committed-camera comparison fixture and rendered-pixel inspection. Final straight probe reduces Normal-mode screen-Y range from 3.332 to 0.211 px at 120 FPS and 6.465 to 0.218 px uncapped; saved marker centroid variation drops from 3 px to zero in the sampled frames. Appended pending manual checks 46–49. Full results and limits are in `docs/presentation-investigation.md` and `docs/validation.md`.
- Original symptom acceptance remains pending on developer hardware; stable body Y alone is insufficient. No version advance, roadmap change or Git actions.

#### Vertical-contact corrective pass - same development version

- Diagnosed physics-body false takeoffs at asphalt/shoulder joins using body Y, vertical velocity, floor state/normal/distance, visual-child height and camera Y traces. Straight flat asphalt was stable; the circuit trace reproduced 56 airborne frames in 6,000 ticks before correction. Upward tangent velocity disabled automatic floor snapping, and cached ground motion then amplified those false takeoffs.
- Ordinary grounded movement now requests horizontal velocity with the existing downward contact speed, allowing CharacterBody3D to resolve slopes and snap to connected ground. Upward tangent/takeoff momentum is limited to actual floor contact with an authored launch ramp; ramp colliders carry an explicit launch marker separate from asphalt surface identity. No gravity, collider sizes/margins, road geometry, visual bobbing or camera smoothing constants were changed.
- Added quantitative flat-floor idle/acceleration/braking/steering/drift and real asphalt/sand join regressions, plus recovery/restart assertions. Appended pending manual checks 37–45. Existing ramp takeoff/landing, pad, race and camera scenarios remain required. See `docs/vertical-stability.md` and `docs/validation.md` for measurements and actual results.
- Remains within the existing v0.3.0 development patch, Unreleased and pending developer acceptance. Existing v0.3.1 documentation history, roadmap milestones and project/HUD/export version metadata are preserved; no version advance or Git actions.


#### Added

- SurfaceConfig resources for asphalt, grass, sand and boost pads; tagged physical ground plus procedural surface-region queries; debounced, exponentially smoothed handling multipliers and gradual excess-speed removal.
- Normalized drift commands on Shift/LB, grounded/speed/steering activation, reduced grip and steering response, countersteering, activity-based three-tier mini-turbo charge and valid-release-only rewards.
- Temporary BoostController with configurable strongest-wins/replace policy, expiry, smooth cap restoration and no mutation of base KartConfig.
- Reusable editor-visible cyan directional BoostPad scene, grounded Area activation, per-kart entry latch/cooldown and two source-curve-positioned pads.
- Reusable configurable amber ramp scene, placed in the wide outside sand of the long left straight. Ramp tangent movement supplies launch momentum; airborne movement retains inertia with reduced yaw authority, gravity and stable landing.
- Wheel pivots/steering/spin, body lean/pitch, procedural tyre dust/smoke, coloured charge feedback, boost exhaust, normal HUD charge indicator and expanded hidden debug information.
- Additional tuning for surfaces, drift, turbo tiers, boost policy, air steering, landing and probe/snap behavior. Original base speed/acceleration/braking/coasting/steering/gravity values are retained.
- BarrierSection resources with side selection, enabled/disabled intervals and optional clearance override; one outside opening on the upper diagonal and a faceted playable perimeter. Recovery has independent world bounds and upright checks.
- Exact cumulative manual checklist at `docs/testing/ACCEPTANCE_CHECKLIST.md`, preserving previously accepted 1–10 and adding pending 11–26 without claiming a new manual retest.
- Handling unit/integration tests for surface penalties/transitions, drift validity/countersteer/charge/release/interruption, boost overlap/expiry, real pad entry, ramp takeoff/landing, air restrictions, cleanup and barrier openings/perimeter.
- Independent editable left/right clearance Curve resources for segment-specific physical barrier placement along the closed circuit. Selected straights have sand/grass runoff; start and inner tight bends retain narrow containment.
- Separate closed outer-boundary polylines, with blocks spaced along their own arc length and box colliders at the same visible block positions.
- Sloped sand shoulders joining asphalt to the existing lower sand floor, allowing road re-entry without recovery.
- Decorative tree placement now respects each side's outer runoff envelope with a margin instead of populating the newly accessible aprons.
- Automated runoff checks covering side/segment variation, closed paths, asphalt clearance, block spacing, collider/visual source alignment, profile edits and actual kart exit/re-entry through sand and grass.
- A durable manual acceptance/regression document, preserving the v0.2.0 baseline and adding the current correction criteria and an append-only policy for future patches.

#### Changed

- KartController composes surface, drift and boost models. Its grounded motion follows floor tangents and air movement no longer manufactures speed from throttle. Recovery, restart, race finish and pre-GO locks clear temporary states.
- Camera retains its chase architecture with a terrain obstruction ray and height floor for jump/landing follow.
- Runoff drive-test durations account for the new speed penalties while preserving wall/access/re-entry assertions.
- Coloured barriers no longer universally follow kerbs at a fixed distance. This prerequisite separated road and fence geometry; the subsequent v0.3.1 corrective patch above reauthors the source road proportions and gates.
- Barrier collider segments now follow individual visual block endpoints, including transitions, so no kerb-side collision wall is left in widened areas.
- Updated milestone/version metadata, README, architecture and testing policy for v0.3.0 development.

#### Fixed

- Grounded ramp motion presses into the floor normal so an ascending tangent does not prematurely detach the kart before the launch edge. The later vertical-contact correction restricts this path to authored launch-ramp contact; ordinary ground uses downward movement and automatic snapping.
- Recovery/restart/finish no longer leave temporary drift charge, boost or launch motion; pad reset guards prevent immediate boost farming while remaining on a pad.
- Surface/boost cap reductions remove excess speed gradually rather than snapping velocity when a multiplier changes.

## v0.2.0 - Race Foundations - Developer-accepted baseline

On 2026-11-08 the developer confirmed all ten manual acceptance checks passed. This records acceptance, not a Git tag, publication or release action. The following entries describe the actual earlier patch. Its automated/rendered results remain historical records.

### Added

- RaceManager orchestration and a deterministic RaceSession model with explicit READY, COUNTDOWN, RACING and FINISHED states.
- Three-second 3/2/1/GO countdown, pre-GO/post-finish driving lock and configurable default three-lap race length.
- Reusable directed checkpoint planes, 12 gates generated from the saved circuit, swept bounded crossing detection, ordered progression and finish validation.
- Total/current/last/best/final times, per-lap results, Restart Race, Return to Ready and Exit buttons.
- Enter/Space/Pad A to start; F5/Pad X to restart. R/Pad Y now recovers without clearing race progress or timing.
- KartRecovery with latest-validated recovery transforms, camera synchronization, configurable fall threshold, cooldown and conservative sustained-wall-jam recovery.
- Race tests for invalid order, repeated entries, reversed crossings, timing/state transitions, three-lap completion, restart, recovery and UI orchestration.
- Root ROADMAP.md, CHANGELOG.md and VERSIONING.md, previously absent. The prior milestone list is preserved.

### Changed

- Preserved the reference-based centerline and its corner sequence/width; moved the spawn 4 m behind the start/finish plane and added grid marks.
- Replaced rectangular barrier visuals with a reusable faceted X-face mesh, four shared colour batches and separate simple colliders.
- Neutral grey asphalt, an editable reference-shaped grass infield, sand, rounded polygonal trees and hills. Existing reference files remain private/ignored.
- Environment rebuilding now follows track geometry changes, including width changes, and coalesces queued rebuild requests.
- Existing physics tests now explicitly enter RACING before testing movement. The underlying handling defaults are unchanged.
- Version metadata and development HUD updated for the current milestone; Windows numeric version fields use `0.2.0.0`.

### Fixed

- Recovery teleports reset the checkpoint sweep baseline instead of creating crossings across the map.
- Repeated start/restart uses one countdown value rather than overlapping timers/coroutines.
- READY/results panels no longer overlap normal race telemetry.

### Known limitations

- The developer subsequently confirmed all ten manual acceptance checks passed. The exact checklist, absent at that review, was supplied in the full v0.3.0 brief and is now stored in the canonical checklist. Original device details are still not recorded; automation does not establish packaged Windows export validation.
- Timing uses active physics ticks, with finish/checkpoint times quantized to one tick; no sub-tick or real-time wall-clock timing.
- Swept gates assume continuous kart motion except through the supported reset/recovery API. Arbitrary external transform changes must also resample the baseline.
- No persistent records, penalties, pause/menu system, camera obstacle avoidance, off-road speed changes or network racing.
- Wall-jam recovery intentionally triggers only under sustained throttle, near-zero speed, ground and wall contact, without braking/steering; it is not a general stuck detector.
- Very tight/self-intersecting source curves still require author correction. The reference grass footprint must be edited separately for replacement layouts.
- Godot reports a certificate-store warning in the restricted validation environment; it did not block the checks.
- Small faceted blocks can show shadow-map aliasing at some camera angles; target-hardware lighting polish remains for developer review.

## v0.1.0 - Existing baseline

First Drive: CharacterBody3D kart, normalized keyboard/gamepad provider, KartConfig, chase camera, procedural reference circuit, primitive scenery, basic HUD and 58 automated checks. This entry records the pre-patch baseline rather than asserting release acceptance.
