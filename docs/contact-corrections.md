# v0.7.5 - City Square and item-box contacts

**0.7.5-dev / Windows 0.7.5.0 / Race Day**, Unreleased pending developer acceptance.

## City Square diagnosis

The original garden/avenue collider reproduced abrupt speed collapses, including zero forward speed, on asphalt with zero brake input. Traces identified downward, ceiling-like normals from `PavedStreetsCollision` while the kart simultaneously reported an upward floor normal. Contacts occurred at the road surface beneath the kart, not on a house or barrier. This identifies a false collision response from the old irregular road tessellation; it does not establish a general engine defect affecting every triangle mesh.

The investigation inspected the road's top/bottom faces, local elevations, surface identity and contact positions. Back-face changes, removal of small triangles, removal of internal/underside faces, retriangulation and recentering alone did not reliably remove the symptom. Those experiments remained under ignored `.godot/v075_contacts/` and were not applied to the production circuit. A simple solid-floor control preserved momentum, and a regular local contact grid eliminated the reproduced false contacts without handling changes.

The correction replaces only the local collision representation in bounds **X -146 to -75, Z 80 to 144**. It uses **0.5 m grid cells** sampled from the original native road support. Only eligible pavement cells whose sampled center matches within **5 mm** are accepted; discontinuous, missing-support and border cells retain their original collision. The maximum accepted center difference is **0.0049944 m**. This is a sampled-center bound, not an exhaustive continuous-surface error bound.

Disjoint rectangles cover the accepted cells. The bake clips their exact complement from the original collision, preserving the remaining footprint and avoiding coincident old/new floor faces. Tiny clipping fragments that collapse at native float precision are removed. The regular patch and complement remain on the original asphalt StaticBody, preserving surface metadata and collision layers.

The visible road mesh, Blender/GLB assets, route/checkpoints, buildings, scenery, kart collider, gravity, acceleration, friction, speed caps and active AI difficulty are unchanged. This fixes the physical contact surface rather than applying a camera filter or a compensating speed boost.

## Item-box diagnosis

LootBox already polls its existing overlap list in physics updates and has no movement-speed requirement. Initial stationary collection with an empty slot already worked. The reproduced failure was its `_inside` latch being set **before** checking whether inventory pickup could succeed. A full inventory could reject the award, then remain latched forever while stationary even after becoming empty.

The latch is now written only after successful pickup. A rejected overlap can retry when eligible without requiring movement. A successful overlap still awards once until exit/reentry, even if the box's five-second respawn completes while that kart remains in contact. Simultaneous contenders cannot both win one activation because `available` changes synchronously after the first accepted pickup.

Inventory rules, random selection, pre-race/finished-ghost restrictions, use cooldowns and respawn duration are preserved. The same hide/destruction feedback, `box_collected` signal and sound route execute after success. No new per-frame scan, signal loop or movement threshold is introduced.

## Bake and maintenance

- `scenes/environment/city_square/environment.tscn` references `paved_contact_outside.tres` and adds the regular `GardenAvenueContact` shape using `garden_avenue_contact.tres`.
- `tools/sample_city_contact_patch.gd` samples the original embedded native authoring collider, not the repaired patch. It disables the patch in its temporary world and produces ignored intermediate data.
- `tools/build_city_contact_patch.py` builds the two native collision resources and writes the bake report. It performs exact footprint clipping, not a runtime geometry rebuild.

```powershell
godot --headless --path . --script tools/sample_city_contact_patch.gd
python tools/build_city_contact_patch.py
godot --headless --path . --fixed-fps 60 --script tests/validate_contact_corrections.gd
```

The sampler checks for the original embedded collision resource. If an editor save removes that unused authoring baseline, first regenerate the original native collider from the authored road before rebaking; do not recursively sample the repaired resources. Revalidate the patch after future road/elevation changes. Normal gameplay never runs either bake tool.

## Verification - 2026-12-01

| Check | Actual result |
| --- | --- |
| Complete headless regression suite | **7,262 checks, zero failures** |
| Targeted contact regressions | **22/0**, included above |
| City roof/source architecture audit | **114/0** |
| City source/locality audit | **115/0** |

City regressions cover human-command starts at **4, 12 and 22 m/s** and nine fixed-lane AI runs: lanes **-6, 0, +6 m**, each with low/medium/high target fractions. All complete their tested spans without downward ceiling contacts or near-stops. Human minimum speeds were **4.0, 12.0 and 18.10 m/s**; AI minima across the bend were **6.73-7.92 m/s**, including legitimate curvature braking. No test increases production acceleration or relaxes normal braking.

The original-collision counterfactual still reproduces near-stop samples with the previous contact surface. Item regressions reproduce **two failures before the latch fix**, one for the human and one for AI, and pass afterward. They use real stationary physics overlap lists, full-slot rejection followed by empty-slot retry, persistent-contact respawn, exit/reentry and simultaneous human/AI contact. Existing moving pickup, audio/feedback, inventory and other-circuit tests remain in the full suite.

Evidence: [bake](../artifacts/v075_city_contact_bake.json), [before/after comparison](../artifacts/v075_city_contact_comparison.json), [City cases](../artifacts/v075_city_contact_tests.json), [item cases](../artifacts/v075_contacts_items.json), [task validation](../artifacts/v075_contacts_validation.json), [complete file list](../artifacts/v075_contacts_files.json).

Headless editor import reports the existing unsupported reserved WAV and Windows certificate-store diagnostics; no new script errors are attributed to this correction. Target-PC frame pacing, sustained seven-racer traffic, full-width/manual transition feel and the developer's exact original visible case remain pending acceptance. Rejected grid cells intentionally preserve original collision, so this is not a claim that every possible off-line contact across the entire city was exhaustively repaired.

An external editor write reordered `project.godot`'s version-title key during the work. Its setting values were verified unchanged and the file was left untouched; preservation fixtures record this separately from the two intentional production integrations. History and previous acceptance wording remain preserved. Manual checks **446-454** append to unchanged 1-445. No version advance, release acceptance or Git/GitHub operation. Proposed title: **v0.7.5 - Race Day**.
