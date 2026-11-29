# v0.7.1 — Character Selection & AI Roster System: six-kart production

**Current preview update:** the collection now contains eight karts; keys 7/8 inspect Alleycat/Sovereign. See [additional sources, counts and validation](additional-karts.md). The original six-asset production record below remains preserved.

2026-11-28. Five new kart assets are produced and validated in isolation. **Unreleased; developer art/fit acceptance pending.** Vandal, Rivet, the current production visual profile, physics, AI, circuits, music, race progression and production menus retain their pre-task contents. This work builds on the existing uncommitted Phase 2 integration; it does not publish or replace that work. No new character models, character statistics or Capsule asset.

## Open and inspect

Open **`scenes/roster/kart_collection.tscn` and press F6**. It uses the existing visual adapter and an independent development catalog, `resources/roster/kart_collection.tres`. This catalog contains the existing Rivet preview driver and six independent kart resources; the production catalog and `default_racer.tres` are unchanged.

- **0:** all six in a common scale/lighting comparison; **1-6:** Vandal, Stardust, Grand Prix, Deep Sea, Spark, Wildfire.
- **Left/right:** cycle individual karts; left mouse drag orbits; wheel zooms.
- **F1/F2/F3/F4:** front, rear, side, three-quarter.
- **W:** tyre rotation and Deep Sea's optional propeller; **Space:** idle/left/right steering poses, front-wheel steering and steering-wheel movement.
- **D:** show/hide the same prototype driver; **M:** attachment-marker spheres, visible through bodywork for inspection.

The scene creates its collection when run. Use Godot's Remote tree while running to inspect those instances. For ordinary editor inspection, open any wrapper scene below; editable geometry remains in its Blender source. Development controls add no production menu features. The optional propeller is animated only in this workshop, not added as a gameplay dependency.

[All six together](../artifacts/kart_collection_all.png). Every kart also has `artifacts/kart_collection_<id>_front.png`, `_rear.png`, `_side.png`, `_seated.png` and `_empty.png`. Views use the same camera distance/elevation and neutral environment for individual comparisons. The all-six view uses a wider framing. Canonical colours are used; the existing purple driver is reused without remodelling.

## Files and actual geometry

For each ID below:

- Editable source: **`assets/karts/<id>/sources/<id>.blend`**.
- Imported asset: **`assets/karts/<id>/<id>.glb`**.
- Kart metadata: **`resources/roster/<id>.tres`**.
- Compatible preview pairing: **`resources/roster/<id>_preview.tres`** (prototype driver plus independent kart).

| Character / kart | ID | Wrapper scene | Triangles | Materials | Render meshes / material surfaces |
| --- | --- | --- | ---: | ---: | ---: |
| Comet / Stardust | stardust | scenes/roster/Stardust.tscn | 3,586 | 3 | 6 / 13 |
| Dash / Grand Prix | grand_prix | scenes/roster/GrandPrix.tscn | 3,626 | 3 | 6 / 13 |
| Echo / Deep Sea | deep_sea | scenes/roster/DeepSea.tscn | 7,020 | 4 | 7 / 15 |
| Volt / Spark | spark | scenes/roster/Spark.tscn | 4,676 | 4 | 6 / 14 |
| Blaze / Wildfire | wildfire | scenes/roster/Wildfire.tscn | 2,624 | 3 | 6 / 13 |
| Rivet / Vandal, existing and unchanged | vandal | scenes/roster/Vandal.tscn | 2,456 | 2 | 6 / 12 |

Wildfire is below the approximate 3k guideline because its angular panels need fewer triangles; geometry was not inflated to hit an arbitrary minimum. Material counts are unique imported materials, not draw calls. Neutral swatches are vertex colours; primary BodyPaint stays separately tintable, and emissive/window surfaces retain their own materials. All parts of each asset share materials where compatible; four wheel-spin parents and the steering parent retain independence. Static components are consolidated during export. Identical front/rear wheel pairs also share mesh data: four unique meshes per new kart, five for Deep Sea, while all four axle pivots stay independent. Triangle counts above describe the assembled vehicle, including repeated wheel instances. No textures, dynamic lights, decorative physics or expensive custom shaders are added. Shared template mechanics and material-authoring functions are reused; each GLB is self-contained, so neutral materials embedded in separate GLBs are not guaranteed to be the same runtime resource across different models.

Sources contain individually named body/feature components, named empties, reference collision guide and embedded authoring notes. `sources/.gdignore` prevents accidental second Blender-to-Godot import. The authoring seed is `tools/roster/build_kart_collection.py`; it reads the shared template and helpers, builds **only these five assets**, saves new sources and exports consolidated GLBs. It never rebuilds Vandal, Rivet or the templates.

**The seed overwrites the five generated sources and exports if rerun.** Do not run it over manual Blender edits. Save manual masters separately or keep these masters and export them manually using the existing [asset contract](asset-contract.md). Selection must include only render meshes and named empties, excluding every `REFERENCE_` guide. Export GLB, Selected Objects, +Y Up, Extras enabled, no cameras/lights, no automatic collision. Preserve pivots, material names and metres. The source meshes are editable, with Boolean cutouts and bevels applied; they are not an unbaked Geometry Nodes system.

## Design and compatibility

**Stardust:** light-blue teardrop hull, real recessed cockpit, broad sweeping secondary-blue panels, two tapered comet fins, white integrated lights and compact twin rear propulsion recesses. The supplied angular simplified reference is interpreted as a faceted rounded hull rather than copied literally. Broad curved panels keep it distinct from Wildfire's jagged bodywork.

**Grand Prix:** shortened torpedo coachwork, oval radiator with separate slats, cream bonnet stripe following the hood crown, open cockpit, low tinted windscreen, side exhausts, wishbones and rounded rear tail. It is an original compact arcade adaptation; no real manufacturer insignia/livery. The original reference's long vehicle proportions are shortened to the established wheelbase. Common low-poly wheel hubs are retained rather than detailed vintage wire spokes.

**Deep Sea:** actual elongated egg-shaped submarine hull with a Boolean-cut open-top driver well; two thick-rimmed cyan portholes per side, horizontal seam/rivets, partial curved observation window, angler stalk/lamp, compact stabilizers, front circular details and an independent three-blade brass propeller. The dark-green palette distinguishes it from Stardust. The source reference has no wheels: compact supports and standard wheels are deliberately added. The observation canopy is partial to keep the character visible; it is not a full enclosure. Windows are stylized/recessed, with one lightly tinted observation surface; no refraction shader. The stalk is offset to the side/front to reduce head obstruction; maximum kart height is about 1.075 m relative to the gameplay body origin. The tail hub is decorative and extends a few centimetres beyond the nominal body-box length, without modifying collisions. Porthole mounts, seam and rivets are simplified rather than film-quality fittings.

**Spark:** revised broad chamfered nose, substantial rectangular bumper, rectangular lights, compact cockpit, cylindrical side power modules, rear battery pack/clamps, cables and cyan emissive status strips. It has no long lightning nose, flame fins or large sweeping wing. Lighting is emissive geometry only; small connectors and housing details remain simplified.

**Wildfire:** arrowhead bonnet, angular light housings, low splitter, jagged side panels, actual rising flame fins with orange inlays and angular rear exhaust housing. Splitter corners are locally narrowed for full steering clearance. Fins are shorter and less elaborate than the multi-view reference so they do not dominate the common driver/camera envelope. No permanent fire particles or kart-specific effects.

All assets use metres, Blender +Y forward/+Z up, exported to Godot -Z forward/+Y up. Wheel centres remain X +/-0.76, Y -0.12, Z +/-0.65 m; tyre radius 0.30 m. DriverAnchor remains (0, 0.22, 0.14) in Godot; pelvis-origin driving actions attach without scaling or an extra root offset. Hand/foot/exhaust markers and wheel/steering names follow the existing contract exactly. New lowered footwell floors/pedals accommodate the unchanged driver's feet; curved hulls have explicit torso and low footwell cutouts. These are visual construction changes, not changes to the physics collision envelope or gameplay ground clearance. The lowest visible point remains the common tyres at Y -0.42 m.

Each kart is independent of a character. Future gameplay integration should choose the kart resource in a RacerVisualProfile after acceptance; catalog registration does not automatically select or distribute karts to racers. No default profile/production lineup changes are included here. Future actual-grid performance must be profiled before adopting a mixed lineup, particularly with Deep Sea's extra glass surface and propeller mesh. Isolated scene validation does not establish target-device race FPS.

## Validation and limits

- Godot headless editor import passes; actual native rendering produced all-six and five individual views for each kart.
- **2,765 full-suite checks, zero failures**, including **384 collection checks**. Tests cover the existing asset contract and common adapter, unique IDs, applied scale, wheel/spin positions, idle hand/foot joint-target distances, open exported torso volume, finite/nondegenerate triangles, exact imported triangle counts, ground clearance, steering/reset, collection controls/markers and optional propeller rotation.
- Idle hand/foot attachment distances are below 0.035 m (measured below one micrometre). These measure joint alignment, not complete glove/boot surface contact or steering IK. The inherited animation system still has no hand IK at steering extremes.
- Read-only Blender audit: **40 cases, zero failures** for all five sources, both front wheels at -28/0/+28 degrees and rear wheels at zero. It checks actual wheel/body triangle overlap. Intentional axle and Grand Prix wishbone-to-hub joints are explicitly excluded; they are not bodywork-clearance failures.
- A frozen manifest verifies the pre-existing runtime, production pairing, Vandal, Rivet, templates, camera, physics, items, AI, music code and circuit resources remain unchanged from the start of Phase 3. Prior uncommitted Phase 2 work is preserved, not reset to HEAD. Earlier historical reports remain intact.

Evidence: [metrics](../artifacts/kart_collection_metrics.json), [Godot contract/fit checks](../artifacts/kart_collection_validation.json), [steering clearance](../artifacts/kart_collection_clearance.json). During implementation the tests caught inward-facing Boolean cutters, a bonnet-stripe intersection, two degenerate bonnet triangles and Wildfire splitter interference; final artifacts are corrected. The initial geometry probe also incorrectly included the separately parented driver in kart-only counts; that fixture now explicitly excludes the driver subtree.

**Remaining review:** these are stylized low-poly interpretations, not exact recreations of every reference detail. Common seat/steering/wheel hardware remains visibly simplified. Extreme steering can separate prototype hands from grips; sleeve/seat and boot/pedal surface contact still need manual review with all animations. Torso-ray and wheel-intersection tests do not certify the absence of every possible mesh intersection. Lamp visibility is verified in captures, but unusual camera angles and future driver proportions may need adjustment. Transparent windshield sorting and all lighting conditions need exported-build inspection. No production race assignment, new characters, real-world vehicle logos, release acceptance or full-grid performance guarantee is implied.

## Reproduce and files changed

```powershell
# Explicit authoring rebuild; overwrites only the five generated source/export sets.
blender --factory-startup --disable-autoexec --background --python-exit-code 1 --python tools/roster/build_kart_collection.py
Godot --headless --editor --path . --import
Godot --headless --path . --script tests/validate_kart_collection.gd
blender --factory-startup --disable-autoexec --background --python-exit-code 1 --python tests/audit_kart_collection.py
Godot --path . --script tests/capture_kart_collection.gd
Godot --headless --path . --fixed-fps 60 --script tests/run_tests.gd
```

This phase adds the five `assets/karts/<id>/` folders (GLB/import metadata, source Blend and .gdignore), five wrapper scenes, five RosterAsset resources, five preview profile resources and the independent kart_collection catalog/scene. New code: `tools/roster/build_kart_collection.py`, `scripts/roster/kart_collection_preview.gd`, `tests/kart_collection_tests.gd`, `tests/validate_kart_collection.gd`, `tests/capture_kart_collection.gd`, `tests/audit_kart_collection.py`, `tests/fixtures/kart_collection_frozen.json`, plus Godot-generated script UIDs. New `kart_collection_` artifacts contain metrics, tests, steering audit and 31 PNG captures. Existing test runner gains the new regression call; README, CHANGELOG, validation index and cumulative manual checklist document this work. No existing gameplay/art source was changed in this phase.

Manual acceptance extends the retained baseline with checks 292-299. No staging, commits, pushes, tags, branches or GitHub actions were performed. Stop here before assigning the new models to the production grid.
