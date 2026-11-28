# Turbo Riot visual asset contract v1

**Phase 2 addendum (2026-11-28):** [Gameplay integration](roster-integration.md) is now implemented after explicit acceptance of prototype appearance. The Phase 1 production-art limitations below remain historical context. Current compatible karts also require each named wheel's `Spin` child (e.g. `FrontLeftSpin`) directly under that pivot. `RosterAsset.tint_materials` designates recolourable slots. Runtime GLBs now use mesh consolidation and neutral vertex-colour materials; editable Blender masters remain unchanged. Configure new assets through wrapper/resources and `RacerVisualProfile`; catalog registration alone does not select the active pairing. See Phase 2 for actual runtime surface counts, performance cost and replacement instructions.

2026-11-28. Isolated v0.7 Phase 1 authoring work; **not a release, production-art acceptance or gameplay integration**. Existing runtime version, music, physics, AI, circuits, menus and race rules are unchanged. Only Rivet and Vandal are registered.

## Open the workshop

Open `scenes/roster/asset_preview.tscn` and press F6. Left is standing Rivet, right is empty Vandal, back is the seated pairing. Drag left mouse to orbit, wheel to zoom, 1/2/3/4 for front/rear/side/three-quarter views, Space for driving idle/left/right, W for wheel/steering pivot exercise. Neutral environment lighting is independent of circuit scenes. Captures are `artifacts/roster_front.png`, `roster_rear.png`, `roster_side.png`, `roster_seated.png`.

Editable sources:

- `assets/characters/shared/sources/character_template.blend`
- `assets/karts/shared/sources/kart_template.blend`
- `assets/characters/rivet/sources/rivet.blend`
- `assets/karts/vandal/sources/vandal.blend`

Each contains an embedded README Text block. Source folders contain `.gdignore`: Godot imports the adjacent explicit GLB, not a second automatic Blender conversion. Templates are independent neutral assets with no Rivet appearance requirement. `tools/roster/build_assets.py` is an explicit authoring seed, **not a runtime generator**. Do not rerun it over manual modelling: it overwrites these four generated sources/exports. Duplicate templates into your own asset directory first; then edit and export manually. No dependencies were installed.

## Scale and origin

One Blender unit is one metre; object scale must be applied to meshes before rigging, with positive identity armature/root scale. Blender +Z is up and **+Y is forward**. GLB +Y Up conversion produces Godot +Y up, **-Z forward**, +X right. Never compensate with an extra 90-degree wrapper rotation. Character standing root is ground-level at the centreline, feet near zero. In driving clips, the pelvis is at the asset origin, so parenting the wrapper at DriverAnchor places the seated pelvis consistently. Do not offset the model again in the pairing code.

Existing gameplay measurements: wheel centres Godot X +/-0.76 m, Y -0.12 m, Z +/-0.65 m; wheelbase 1.30 m, radius 0.30 m. The current body collision box is 1.25 x 0.375 x 2.1 m centred Y +0.1875, with two radius-0.375 road-contact spheres at Z +/-0.675. The kart template includes a non-exporting reference box; it is **not** a replacement collider. Tyres and a driver visually extend outside that envelope, as in the current kart. No new physics bodies or decorative collision are exported.

## Required humanoid bones

Case and punctuation are significant. Use this hierarchy and a neutral A-pose, palms approximately inward, knees forward:

```text
Root
  Pelvis
    Spine
      Chest
        Neck
          Head
        Shoulder.L / Shoulder.R
          UpperArm.L / UpperArm.R
            Forearm.L / Forearm.R
              Hand.L / Hand.R
    Thigh.L / Thigh.R
      Shin.L / Shin.R
        Foot.L / Foot.R
```

Each slash represents two corresponding chains, not literal bone names. `.L` is character left (negative X), `.R` positive X. There are 20 bones. Keep Root as the only root and retain parent relationships. Additional deform bones may extend this hierarchy; do not rename required bones. Mesh names use `Mesh_` prefixes to prevent imported node/bone naming collisions (Head and Neck initially exposed this problem).

Use an Armature modifier, normalized weights, and no unweighted vertices. Template limb ends blend to adjacent bones; hard-surface clothing/accessories are rigid-weighted. These initial weights need manual deformation polish. The character is not a welded production topology exemplar.

Required exported actions, exact names: `Standing_Idle`, `Driving_Idle`, `Driving_Left`, `Driving_Right`. Each initial clip is one second at 30 FPS with matching endpoints. Character wrapper script enables looping. No root-motion gameplay is supported. Driving clips use a pelvis-origin seated pose. Steering clips currently add chest lean, not procedural hand IK.

Proportion changes are supported by retaining the naming/hierarchy and adjusting bone rest lengths, skinning and pose in Blender. **Do not assume copying baked translations onto a different skeleton retargets correctly.** Retarget the shared initial clips to the new rest skeleton in Blender, then correct hands/feet to the chosen kart's targets and export all four actions. Very short/tall, wide-shouldered or long-haired characters require explicit seated clearance review; there is no automatic fit or advertised universal proportion range.

## Required kart pivots and attachments

Imported named empties are equivalent to Marker3D attachment transforms. Their axes and positions must survive export:

| Node | Contract |
| --- | --- |
| FrontLeft, FrontRight, RearLeft, RearRight | Axle centres at the measured positions; front pivot steers about local Godot Y |
| Each wheel name + Spin | Child axle rotates about local Godot X; tyre and hub move together |
| SteeringWheel | At the physical steering-wheel centre; rotates about local Z |
| DriverAnchor | Seated animated pelvis; current Godot (0, 0.22, 0.14) |
| LeftHandTarget / RightHandTarget | Actual grips; current Godot (+/-0.17, 0.51, -0.34) with left negative X |
| LeftFootTarget / RightFootTarget | Foot/pedal fitting references, not an automatic IK solver |
| ExhaustLeft / ExhaustRight | Rear-facing outlets for future effects; no effect implementation yet |

Chassis/body lean must occur on a visual parent; never animate a CharacterBody3D transform. Wheel rotation is independent of chassis, front steering independent of axle spin. Exhaust openings have recessed dark bores; the generated housing construction is still coarse. Seat, floor, bumper, side/rear tubes, dashboard, engine and wheel components remain separately editable logical mesh objects. Larger rear tyre width is visual only. Keep geometry mechanically plausible without altering the reference wheel positions.

## Materials and mesh recommendations

Use opaque shared Standard/PBR materials, restrained roughness and no expensive custom shaders. Generator colour swatches convert sRGB to linear shader values. Use solid hair, no simulated strands. Avoid textures unless necessary; use modest atlas sizes if added. Production targets remain character roughly 3k-6k triangles, kart 3k-8k, about 20-35 bones. Current Rivet is 6,100 triangles / 5 materials / 20 bones; Vandal 2,456 triangles / 4 materials. Templates are 3,136 triangles / 3 materials / 20 bones and 2,456 triangles / 4 materials. Counts exclude reference guides.

**Material count is not draw-call count.** The generated models retain numerous separate objects for editing; render batching/mesh consolidation by compatible material and skin is still required before a full grid. Preserve wheel/steering pivots when combining. Inspect multi-instance draw calls and frame times before integration; a low triangle count alone does not establish performance.

## Manual export and registration

1. Duplicate the appropriate template into a new asset-specific `sources` directory with `.gdignore`. Keep the working `.blend` as master.
2. Model/rig in the rest A-pose. Check metres, forward axis, applied positive scale, normalized weights and actual seated clearance. Do not apply the Armature modifier.
3. Select only render meshes, armature, and required attachment/pivot empties. Exclude every `REFERENCE_` guide. Export **glTF 2.0 / GLB**, Selected Objects, +Y Up, skinning on, animations on, **Actions** mode, sample animations, named actions retained; cameras/lights off, extras on. No Draco/extensions are required. Save the adjacent `.glb`; retain export settings in Blender.
4. In Godot allow GLB reimport. Keep the imported scene unedited. Create a wrapper scene under `scenes/roster/` instancing that GLB. Character wrappers use `scripts/roster/character_visual.gd` for the required loops.
5. Create a `RosterAsset` `.tres` with stable unique ID, display name, kind (`character` or `kart`), wrapper PackedScene and contract_version 1. Add it to `resources/roster/catalog.tres`. No special ID checks belong in gameplay. The current workshop displays the first compatible character and kart; reorder or use a separate catalog to inspect another pair.
6. Run `RosterContract.validate(resource)` before using an asset. It reports missing scenes, version, bone hierarchy, animations and attachments with the asset ID. `tests/validate_roster.gd` additionally exercises animations, hand reach, pivots and invalid assets. It does not certify artistic quality, mesh intersections, every vertex weight or all proportion combinations.
7. Inspect all four views, scrub all animations, toggle wheels, and check front steering, elbow/knee/shoulder deformation, seat and pedal contact, hair/frame clearance, materials in varied lighting and multiple simultaneous instances. Fix export/scene/resource configuration rather than adding per-character code.

Core race integration is intentionally deferred pending approval; the roster is a visual asset registry, not a new playable selection system. Future integration should consume these resources through a generic visual adapter. Existing KartVisuals is unchanged and still uses its historical node structure; dropping a GLB directly into that scene is not yet supported.

## Evidence and remaining work

Godot import and isolated native captures pass. `artifacts/roster_validation.json`: **114 assertions, zero failures**, covering required bones/parents, four nonempty looping actions and finite animated transforms, independent wheel children, missing-asset diagnostics, and hand-head-to-grip distance below 0.04 m (measured about 0.00000026 m at Driving_Idle). All 1,985 existing regressions pass. These checks do not establish collision-free meshes or a finished art asset. See actual metrics in `artifacts/roster_asset_metrics.json`.

The user selected the brief's stylized direction over the single realistic front-view reference available. Back/side details are interpretations. **Rivet and Vandal remain modelling prototypes, not production-ready artwork:** Rivet's faceted face, hair sweep, clothing construction, simplified hands and segmented joint topology need substantial artist refinement. Vandal's tubes/seat/dashboard are coarse, tyres have no tread detail, and exhaust recesses need refinement. No sculpted turnaround match or final full-grid performance is claimed. The seated pose demonstrates alignment but is not a complete clipping certification: pelvis/seat, boots/pedals and shoulders during steering require manual inspection and adjustment. No gameplay replacement, additional racers or kart statistics were added.

Rebuild only disposable/generated sources with Blender background `--python tools/roster/build_assets.py`. Validate with Godot `--headless --path . --script tests/validate_roster.gd`; capture with native Godot `--path . --script tests/capture_roster.gd`. Headless import uses `--headless --editor --path . --import`; existing regressions use `--headless --path . --fixed-fps 60 --script tests/run_tests.gd`. Blender may warn about unavailable Windows thumbnail cache; generated files/exports succeed. Godot's existing Windows certificate-store warning is unrelated.

Created files are confined to `assets/characters/`, `assets/karts/`, `resources/roster/`, `scenes/roster/`, `scripts/roster/`, `tools/roster/`, the two roster test scripts and their UIDs, roster-prefixed validation/capture artifacts, and this documentation. Changelog/checklist/validation index record the work separately. No staging, commits, pushes, tags, branches or GitHub operations were performed.
