# v0.7 Phase 2: reusable racer visuals

2026-11-28. Unreleased, pending developer gameplay acceptance. The supplied brief accepts Rivet's current prototype appearance; no remodelling, new characters or visual redesign was performed. Runtime version metadata remains unchanged. This integration makes the existing prototypes playable through a visual-only adapter.

## Architecture and configuration

`scenes/kart.tscn` retains the existing CharacterBody3D/controller, all three collision shapes, input, recovery and Inventory. Its Visual node exports a `RacerVisualProfile`, currently `resources/roster/default_racer.tres`. That resource references independent character/kart `RosterAsset` resources, wheel radius, steering limits and animation blend duration. All racers and all four circuit assemblies use this same shared kart scene.

KartVisuals continues to own the existing render-time slope pitch, corner/drift roll, dust and boost timing, with physics interpolation disabled on cosmetic transforms as before. It delegates imported geometry and animation to `RacerPresentation`. The adapter knows bone/attachment/animation conventions, not character IDs. It never writes the physics-body transform or velocity. RaceManager's only behavioural wiring change is replacing old Chassis/Nose recolouring with `Visual.set_racer_colour(COLOURS[index])`, including the local racer. Grid, AI, items and progress algorithms are unchanged.

The adapter instances the kart wrapper and parents the character at DriverAnchor with identity local transform. Driving actions already place the pelvis at the origin. Idle/left/right use the actual racer's smoothed steering, switching beyond +/-0.12 with the configurable 0.15 s AnimationPlayer crossfade. AnimationPlayer is advanced manually once per render update; each racer owns its controller and skeleton pose. Existing visual lean applies to the complete chassis/driver. Front pivots steer about Y, axle children spin about X using signed speed/radius (including reverse), and the steering wheel turns about Z. Reset clears cosmetic steering/pose. Pause freezes the visual update through the existing process hierarchy.

Existing dust is retained. Both existing-style boost flames share geometry/material and are positioned at the two exhaust attachments, extending rearward; activation and pulse timing remain unchanged. Item spin reactions continue to rotate the real controller through the unchanged item-effect state, so the entire visual follows. No decorative collisions are introduced.

## Colour independence and canonical appearance

`RosterAsset.tint_materials` names the imported materials eligible for variation: MechanicPurple on the character, TubularPurple on the kart. MeshInstance surface overrides duplicate only matched materials per racer; mesh, skin, animations and neutral materials remain shared. Skin, tyres, metal and other neutral colours are never recoloured. Changing a racer cannot mutate another racer's palette or the imported source. RaceManager retains its seven existing colours, including red for the local racer. The original purple resources remain available in the asset workshop; `presentation.set_colour(Color.WHITE, true)` restores canonical colours on an instance.

## Runtime export optimisation

The manual Blender sources and source topology are byte-unchanged. `tools/export_roster_runtime.py` opens each source, joins compatible objects by their parent pivot for export only, preserves vertex positions/skin weights and triangle counts, and consolidates neutral swatches into vertex colours. Purple remains a distinct material slot for tinting. No textures or shaders beyond standard vertex-colour PBR are introduced.

| Asset | Triangles | Render objects before / after | Runtime material surfaces |
| --- | ---: | ---: | ---: |
| Rivet | 6,100 | 48 / 1 | 2 |
| Vandal | 2,456 | 28 / 6 | 12 across six objects |

Each GLB has two distinct materials. This differs from the five/four source swatches documented in Phase 1. Wheel and steering parents are retained. `artifacts/roster_integration_export.json` records the export counts. Do not overwrite manual Blender work with the Phase 1 generation seed. After manual source edits, run the runtime export tool or use an equivalent optimised manual export retaining the contract.

## Verification and performance

- Full Godot suite: **2,381 checks, zero failures**, including **396 new integration assertions**. New checks cover shared mesh references, independent material/animation/steering state, canonical colours, body/collision preservation, resets, all four circuits in Quick Race and Time Trial, pause/resume and restart.
- Phase 1 contract validation still passes **114 checks**, including four animations, skeleton hierarchy and seated hand-head/grip alignment. The validator now also checks the four named axle-spin children and their direct parent relationship.
- All seven racers finish three actual item-enabled laps on Desert Run, Circuit 8, Serpent Coast and City Square, with no DNF. Desert Run/Circuit 8/Serpent Coast record no recoveries; City Square's report records recoveries during the item race. These are real physics/checkpoint runs, not injected finish events. See the four `roster_integration_*_ai_race` reports.
- A real local three-lap Time Trial retains lap times 31.767 / 30.900 / 30.900 s, no recovery, with exactly one final-theme selection after two completed laps. Native real-time music PCM/loop/pause validation passes; the mixer run recorded 2,158 checks, zero failures. Music code/assets are unchanged.
- Godot editor import and native gameplay rendering pass. Blender locality/roof audits pass 115/114 checks; exact historical frozen fixtures are retained with a separately documented three-file visual-integration override. The unchanged-runtime manifest protects camera, physics, AI, item, audio and circuit sources. Windows certificate-store warnings remain unrelated.

Native 1920x1080 comparison uses seven actual racers, the same item seed 7102, vsync off, a 240-physics-tick warmup and 12 s sampling window. The historical Visual subtree is loaded from the baseline commit into ignored `.godot` files for the control run; no source/ref/index changes are needed. Same current gameplay is used in both runs. The two runs are sequential, not concurrent with other validation jobs.

| Visuals | Mean ms | Mean FPS | P95 ms | P99 ms | Mean draw calls |
| --- | ---: | ---: | ---: | ---: | ---: |
| Previous kart | 4.978 | 200.88 | 8.546 | 9.308 | 1,277 |
| Final integrated assets | 5.863 | 170.57 | 9.326 | 10.610 | 1,369 |

**There is a measured performance cost:** about +0.885 ms mean frame time / 15% lower FPS on this sampled reference-circuit workload. It exceeds 60 FPS here, but this does not establish no regression or 60 FPS on every circuit/device. Initial unbatched geometry measured about 129 FPS under the earlier sampling protocol; it was replaced by the consolidated export. Further skinning/render profiling may be warranted on the target PC. Different camera visibility, AI/item interactions, warmup and machine load limit precise attribution from short runs. The earlier preliminary samples are retained separately; they should not be mixed with this matched comparison.

## Replacing or adding a model

1. Follow [asset contract v1](asset-contract.md): metres, rest A-pose, named bones, four animation clips, pelvis-origin driving poses, no physical collisions, compatible pivot/attachment hierarchy. Current contract also requires FrontLeftSpin, FrontRightSpin, RearLeftSpin, RearRightSpin directly under the corresponding wheel pivot.
2. Replace an existing GLB at the same path and reimport, or create a wrapper scene instancing a new GLB. Keep character/kart independent. Character wrappers use the shared loop script; do not edit the imported scene.
3. Configure a RosterAsset resource with stable ID/kind/scene and designated tint material names. Register it in the catalog. Choose its reference in the visual profile (or create another profile assigned on the kart Visual). No race/AI/item/camera/circuit/menu controller changes are required. Catalog registration alone does not change the active profile.
4. Validate with RosterContract and `tests/validate_roster.gd`; inspect the asset workshop, then run gameplay integration tests and a multi-racer native profile. Bad skeletons, absent animations/attachments and wrongly parented axle spins produce actionable errors. Reversed/missing profile asset kinds are rejected. Material names and proportion/seat compatibility still require inspection.
5. Retarget clips and correct seating in Blender for changed proportions; there is no automatic runtime retargeter or IK guarantee. Never compensate by changing kart physics or circuit scenes.

Current menus contain no 3D selection preview. The isolated workshop reuses the same wrappers and standing idle; no new selection UI was added. Current modes remain Quick Race and Time Trial: an actual Grand Prix race-sequencing UI does not exist. Consecutive race reconfiguration/restart is covered, but no actual Grand Prix completion is claimed.

## Known limits and manual acceptance

Prototype art remains as accepted. Driving poses blend smoothly but hand grips are only exact at idle: there is no steering-wheel hand IK, and extreme steering may visibly separate hands. Feet/pelvis/seat and sleeves/frame may still show local clipping; inspect before artistic acceptance. No new gameplay stats, characters or collision geometry were added. Real controller input, all lighting conditions, prolonged sessions, exported-device performance and visual-stability acceptance remain manual. Cumulative checks 283-291 extend earlier baselines. Performance cost above is outstanding rather than silently labelled regression-free.

## Changed files and commands

Product files: `scenes/kart.tscn`, `scripts/kart/kart_visuals.gd`, `scripts/race/race_manager.gd`; new `scripts/roster/racer_presentation.gd`, `scripts/roster/racer_visual_profile.gd`, `resources/roster/default_racer.tres`; extended `scripts/roster/roster_asset.gd`, `scripts/roster/roster_contract.gd`, `resources/roster/rivet.tres`, `resources/roster/vandal.tres`; optimised `assets/characters/rivet/rivet.glb`, `assets/karts/vandal/vandal.glb`. Blender masters remain untouched.

Tools/tests: `tools/export_roster_runtime.py`, `tools/prepare_legacy_roster_benchmark.py`, `tests/benchmark_roster_integration.gd`, `tests/roster_integration_tests.gd`, `tests/roster_scope.gd`, `tests/fixtures/roster_integration.json`; updated `tests/run_tests.gd`, `tests/music_tests.gd`, `tests/music_scope.gd`, `tests/validate_roster.gd`, both City audit scripts. Original freeze JSONs remain unchanged; only the three reviewed visual integration paths override their historical hashes. New scripts have Godot-generated UIDs.

Documentation: this guide, Phase 1 contract addendum, CHANGELOG, validation index and acceptance checklist. New evidence uses `roster_integration_` prefixes, preserving earlier reports.

```powershell
python tools/prepare_legacy_roster_benchmark.py
Godot --path . --script tests/benchmark_roster_integration.gd -- --phase=before_matched --legacy
Godot --path . --script tests/benchmark_roster_integration.gd -- --phase=after_batched
Godot --headless --path . --fixed-fps 60 --script tests/run_tests.gd
Godot --headless --path . --script tests/validate_roster.gd
```

No version bump, staging, commits, pushes, tags, branches, releases or GitHub actions. Stop at integration/validation; no additional roster production is implied.
