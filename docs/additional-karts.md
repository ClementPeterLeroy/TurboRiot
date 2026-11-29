# Additional kart production: Alleycat and Sovereign

2026-11-29. **Kart assets only; Unreleased pending developer art/fit acceptance.** Runtime at that asset delivery was 0.7.2-dev; current metadata is recorded in [VERSIONING.md](../VERSIONING.md). Kat and The Baron are existing logical identities: this work supplies their missing vehicles, not character models. Character modelling is explicitly deferred to v0.8. No new skeletons, animations, handling stats, AI logic, selection/menu logic, music or circuit geometry.

## Sources, exports and registration

| Kart | Editable source | GLB | Wrapper |
| --- | --- | --- | --- |
| Alleycat | assets/karts/alleycat/sources/alleycat.blend | assets/karts/alleycat/alleycat.glb | scenes/roster/Alleycat.tscn |
| Sovereign | assets/karts/sovereign/sources/sovereign.blend | assets/karts/sovereign/sovereign.glb | scenes/roster/Sovereign.tscn |

Each source has named editable components, reference guides and embedded notes. Source directories have `.gdignore`, so Godot imports the explicit GLB rather than a second automatic Blender conversion. `tools/roster/build_additional_karts.py` rebuilds only these two generated sets using the common template/helpers. **Rebuilding overwrites these source/GLB files; do not run over manual edits.** Original six karts, the template and existing character files are unchanged.

Resources are `resources/roster/alleycat.tres`, `sovereign.tres`, and corresponding `_preview.tres` pairing configurations. Existing `resources/racers/kat.tres` and `baron.tres` now reference these real RosterAssets instead of null. Their IDs, names, intended kart IDs and colours are unchanged. This is data registration only: normal selection/AI code automatically consumes the new scenes and no longer needs the temporary visual for those entries. Existing temporary fallback remains available for genuinely unavailable future assets. Only Kat/Baron thumbnails were regenerated; other preview images are preserved.

## Geometry and materials

| Kart | Assembled triangles | Materials | Render objects | Unique mesh resources | Material surfaces |
| --- | ---: | ---: | ---: | ---: | ---: |
| Alleycat | 4,348 | 3 | 8 | 5 | 15 |
| Sovereign | 6,264 | 4 | 8 | 6 | 18 |

Counts are measured from assembled imported geometry, including repeated wheel instances. Static bodywork/rear fenders are consolidated; identical wheel pairs share geometry. Front arch meshes sit under front steering pivots, beside the axle-spin children: arches steer but do not spin with the tyres. This deliberately retains two extra moving render objects relative to the simpler six-object karts. Material surfaces are not a full-frame draw-call measurement. No textures, decorative collision, custom shaders or dynamic lights are introduced.

**Alleycat:** narrow compact pink body, small tapered nose/bumper, rounded arches, swept magenta rear quarters, recessed black seat, eye-shaped lights, rear axle cover/outlets and three actual Boolean-cut diagonal grooves per side with dark inset floors. Small original bonnet slashes replace any real marque. There are no literal ears/paws or flame fins. Palette is #F28ACB / #C34C96 / light pink with neutral tyres and mechanics. Under the common bright preview lighting, pastel highlights can approach white; review appearance under circuit lighting before art acceptance.

**Sovereign:** broad symmetric black coachwork, substantial fenders, shortened bonnet, rectangular/chamfered art-deco gold grille, original diamond crest, bonnet/running-board trim, restrained headlamps, rear mechanical housing/vents and gold exhaust components. The satin body uses roughness 0.27; brushed gold is retained as a separate PBR material with metallic 0.78 / roughness 0.34, rather than flattened into the neutral material. The shared exporter now preserves genuinely metallic materials. Existing nonmetallic assets were not regenerated. Palette is #25252A / deep black / #C6A34A gold; most of the vehicle remains black. No Cadillac or other manufacturer badge/hood ornament is reproduced.

Both designs adapt the supplied references to the common 1.3 m wheelbase and existing driver rather than copying full-sized car proportions. Sovereign is compact and broader/fendered compared with Grand Prix's torpedo/open-wheel layout. Common cockpit/seat/steering hardware is intentionally reused and still simplified; this is not final cinematic artwork.

## Preview controls and captures

Open **`scenes/roster/kart_collection.tscn` and press F6**. It now includes all eight on the same neutral floor/lighting:

- 0: all eight; 1-8: individual selection (7 Alleycat, 8 Sovereign); left/right cycle.
- Drag: orbit; wheel: zoom; F1/F2/F3/F4: front/rear/side/three-quarter.
- W: axle rotation; Space: steering poses, front-wheel and steering-wheel movement.
- D: existing temporary driver visible/hidden; M: attachment markers.

[Eight-kart comparison](../artifacts/eight_kart_all.png), [Alleycat empty](../artifacts/eight_kart_alleycat_empty.png), [Alleycat seated](../artifacts/eight_kart_alleycat_seated.png), [Sovereign empty](../artifacts/eight_kart_sovereign_empty.png), [Sovereign seated](../artifacts/eight_kart_sovereign_seated.png). Front/rear/side shots use `artifacts/eight_kart_<id>_<view>.png`; 41 captures cover all eight with the same individual camera settings. Capture code disables interactive preview input so incidental mouse movement cannot change framing. Normal selection previews use actual regenerated `assets/ui/racers/kat.png` and `baron.png`.

## Technical validation

- Shared contract: metres, Blender +Y forward/+Z up to Godot -Z forward/+Y up; standard wheel centres X +/-0.76, Y -0.12, Z +/-0.65, tyre radius 0.30. DriverAnchor, four hand/foot targets, exhaust markers and named steering/spin pivots are unchanged conventions. Physics envelope and controller are untouched.
- Eight-kart contract/geometry run: **480 checks, zero failures**. Includes finite/nondegenerate imported triangles, source/import triangle counts, standard pivots, idle driver joint-target alignment, open torso space, ground clearance, independent steering/spin/reset, no decorative physics and collection controls.
- Additional preservation/material run: **262 checks, zero failures**. Protects **252 pre-existing runtime/source/data files**, checks the three reviewed registration edits, correct intended IDs, reuse of the prototype driver, front arch hierarchy and actual imported metallic-gold/satin-black properties. Text content was first compared with Git HEAD allowing only checkout CRLF differences; binary baselines are exact. Current worktree byte hashes then enforce preservation.
- Source wheel/body audit: **56 steering cases, zero failures**, covering the five previous new karts plus these two. Both front wheels test -28/0/+28 degrees; rear wheels test zero. Intentional axle/wishbone-to-hub joints are excluded explicitly. Body geometry is reevaluated after steering so moving arches are tested in the correct pose. Vandal remains protected unchanged rather than re-audited here.
- Full cumulative Godot suite: **3,523 checks, zero failures**. Results are recorded in [validation.md](validation.md). Headless import and actual native rendering pass. No exported-build/hardware performance or manual art approval is inferred.

Evidence: [metrics](../artifacts/additional_karts_metrics.json), [eight-kart tests](../artifacts/eight_kart_validation.json), [preservation/material tests](../artifacts/additional_karts_validation.json), [steering audit](../artifacts/eight_kart_clearance.json).

During investigation, six tiny query triangles on Sovereign's tightly bevelled grille recess became degenerate in Godot's welded triangle-query representation even though GLB/render arrays were valid. Disabling compression did not cure it and was reverted. The local recess bevel was reduced to 6 mm, resolving the queries without weakening tests or changing physics. Initial preservation failures were checkout line-ending differences; normalized HEAD comparisons confirmed content unchanged before recording worktree hashes. No generated failure report is presented as passing evidence.

## Remaining review and performance limits

The existing purple Rivet prototype serves as the temporary fit mannequin. Its appearance, skeleton and animation library are unchanged. Idle joint-target alignment is tested, but no new steering IK is added: extreme steering can still separate hands, and detailed seat/sleeve/boot surface contact needs manual inspection. Check all views and camera angles, fender gaps and shading in exported builds. The pale pink and dark satin/gold finishes need developer art review under varied track lighting.

Front fenders follow steering rather than using a full-sized car's fixed-body arch layout; this is a deliberate compatibility adaptation. Rear fenders are static bodywork. No different wheelbase, suspension, handling or character-specific performance is introduced. Triangle/material/resource counts are within the existing guidelines; a mixed racing grid's FPS was not re-certified by an isolated asset preview. Optional real driver replacements in v0.8 must follow the same rig/seat contract.

## Changed files and reproduction

New files: `assets/karts/{alleycat,sovereign}/` (source Blends, .gdignore, GLBs/import metadata), `scenes/roster/{Alleycat,Sovereign}.tscn`, `resources/roster/{alleycat,sovereign}.tres` and their `_preview.tres` profiles, `assets/ui/racers/{kat,baron}.png` with import metadata; `tools/roster/build_additional_karts.py`, `tests/additional_karts_tests.gd`, `tests/fixtures/additional_karts_scope.json`; additional/eight-kart-prefixed reports/captures and this guide.

Modified: two racer resource references; development collection catalog/script; shared exporter metallic preservation; thumbnail tool's optional ID filter; collection capture and audit tools; collection/availability assertions and test runner. README, CHANGELOG, ROADMAP, current availability notes and cumulative validation/checklist document the change. No production selection, AI, physics, race, camera or music code changes. Historical reports/version entries remain intact. No Git mutations/GitHub actions.

```powershell
blender --factory-startup --disable-autoexec --background --python-exit-code 1 --python tools/roster/build_additional_karts.py
Godot --headless --editor --path . --import
Godot --headless --path . --script tests/validate_kart_collection.gd
blender --factory-startup --disable-autoexec --background --python-exit-code 1 --python tests/audit_kart_collection.py
Godot --path . --script tests/capture_kart_collection.gd
Godot --path . --script tools/render_racer_thumbnails.gd -- --ids=kat,baron
Godot --headless --path . --fixed-fps 60 --script tests/run_tests.gd
```

Stop after these assets and validation. No new release or character-production phase is implied.
