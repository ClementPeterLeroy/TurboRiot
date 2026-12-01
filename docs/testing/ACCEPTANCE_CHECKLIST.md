# Turbo Riot cumulative acceptance checklist

## History and status

- **v0.3.2:** Latest released baseline as reported by the developer in the v0.4.0 brief; local commit `96934a4`, no local tags, old runtime metadata `0.3.0-dev`. Earlier checkbox wording/status remains historical; detailed manual results are not reconstructed from a release label.
- **v0.4.0-dev:** Unreleased, pending developer testing of all retained regressions plus new checks 50–65. High-speed visible stability remains required.

- **v0.2.0:** All ten original checks were manually accepted by the developer (confirmed 2026-11-08). Their exact wording below was supplied in the v0.3.0 brief on 2026-11-09.
- **v0.3.0-dev - Arcade Handling:** Checks 11–26 and baseline regressions remain pending manual acceptance.
- **v0.3.1 - Corrective Patch:** Checks 27–36 plus all earlier regressions remain pending. No checkbox is marked passed merely because automation or rendering succeeded. No current gameplay/feel/hardware acceptance is claimed by Codex. Record the actual runtime build identity alongside the patch label; see [versioning](../../VERSIONING.md).
- **v0.3.0 vertical-contact correction:** Checks 37–45 and all prior regressions remain pending; runtime version is unchanged.
- Preserve checks and append new ones for later patches. Record build, date, tester, controls/hardware, resolution, result and issue links. Historical acceptance does not automatically accept changed behavior.
- The earlier [runoff checklist](../acceptance.md) remains preserved with stable V02/V03-R IDs. Its access, re-entry, collision and race-integrity checks remain regressions. The correction-only expectation of unchanged surface behavior is superseded by checks 14–15 in this full handling patch. No earlier pending correction check is silently marked accepted.

## v0.2.0 regressions - previously manually accepted; current v0.3.1 regression run pending

- [ ] **1. Track layout follows the overhead reference.** Check the overhead, corner order/proportions and normal chase view.
- [ ] **2. Coloured faceted barriers render correctly.** Inspect red/blue/yellow/green faces and collision placement, including the outer perimeter/open section.
- [ ] **3. Countdown prevents early movement.** Try gas/steer/drift during READY and 3/2/1; movement starts at GO.
- [ ] **4. Checkpoints validate the correct route.** Skip a gate, then test a finish. Progress requires every numbered gate in order.
- [ ] **5. Reverse finish-line crossing does not count.** Test after a valid checkpoint sequence as well as near the initial spawn.
- [ ] **6. Three completed laps finish the race.** Exactly three valid forward finishes produce results.
- [ ] **7. Lap and total timers behave correctly.** Check active-only timing and current/last/best/per-lap/final data.
- [ ] **8. Recovery works without granting extra progress.** Recover from road/runoff near a gate and the finish. Preserve valid progress and keep active timing running.
- [ ] **9. Restart clears the entire race state.** Try during countdown, racing and results; verify one fresh countdown, grid spawn, empty laps/zero clocks.
- [ ] **10. Camera, driving and collisions remain functional.** Test keyboard and available gamepad, reverse/brake, walls and reset snapping. Record devices actually used.

## v0.3.0-dev - Arcade Handling checks - manual verification pending

- [ ] **11. Kart can leave asphalt and drive onto sand.** Cross the kerb on both sides of the early straight; drive back via the sloped shoulder without R.
- [ ] **12. Kart can drive onto grass where intended.** Cross the sand strip into the infield from the early right straight or long left straight.
- [ ] **13. Barriers correctly define outer boundaries.** Compare narrow/wide profiles and the outside opening on the upper diagonal (82–88% of lap length, left side). The opening has no invisible collider; the perimeter at X ±170/Z ±150 contains the wider environment.
- [ ] **14. Sand and grass apply different handling penalties.** Watch F3 surface/speed and feel reduced acceleration/grip/sustainable speed, with sand stronger than grass. Entry must decelerate smoothly, without an instant speed clamp.
- [ ] **15. Returning to asphalt restores normal handling.** Cross the same boundaries repeatedly; multipliers restore smoothly without unstable flickering.
- [ ] **16. Drift activates only under valid conditions.** Hold Left Shift/LB with steering at forward speed above the configured minimum. Test stationary, low-speed, straight and airborne rejection.
- [ ] **17. Kart can counter-steer during a drift.** Change steering direction while held; no fixed-curve steering or orientation snap.
- [ ] **18. Drift charge increases under valid conditions.** Check lateral movement, steering engagement and tiers 1/2/3. Holding the button without valid activity must not charge.
- [ ] **19. Releasing a charged drift activates a mini-turbo.** Release while still grounded/engaged/sliding. Check charge clears and temporary boost/exhaust/HUD feedback appears, with stronger tiers lasting longer.
- [ ] **20. Invalid or interrupted drifts do not grant boosts.** Test low speed, severe wall impact, takeoff, recovery, and release without valid lateral/steering activity.
- [ ] **21. Boosts expire correctly.** Watch source/time in F3. Top speed returns smoothly; base resource values remain unchanged. Check configured strongest-wins or replacement overlap behavior.
- [ ] **22. Boost pads activate reliably.** Drive through the cyan arrows on the long left straight and upper diagonal. Remaining on one pad cannot repeatedly trigger it; exit/re-entry after cooldown can. Reset/restart must not immediately reaward an occupied pad.
- [ ] **23. Kart can launch from a ramp and land safely.** Use the amber ramp in the outside sand of the long left straight (56% lap fraction). Approach along its length at speed. Check one coherent takeoff, momentum, gravity and stable landing without repeated impulses or falling through terrain.
- [ ] **24. Camera behaves correctly during jumps.** Check ascent/landing smoothing, ramp obstruction handling and reset snapping.
- [ ] **25. Recovery and restart clear temporary movement states.** Clear drift/charge/boost on R, automatic fall/upright/bounds recovery, restart and race finish. No leftover acceleration, charge or orientation from the previous run.
- [ ] **26. Existing race progression remains functional.** Complete three laps with surfaces/drifts/pads mixed in. Optional ramp/runoff exploration must not bypass required checkpoints. Results/restart/Return to Ready still work.

## v0.3.1 - Corrective Patch checks - manual verification pending

Checks 1–26 above are retained verbatim as history/regressions. For the corrected source circuit, check 13’s former profile/opening/perimeter coordinates are superseded by the stepped outer fence and two infield openings described in [track-reference.md](../track-reference.md). Legal runoff now counts at checkpoints; any older road-only expectation is superseded by check 31. No checkbox below is pre-accepted.

- [ ] **27. Circuit geometry closely matches the overhead reference.**
- [ ] **28. Barrier locations match the intended circuit layout.**
- [ ] **29. Barrier colours repeat in groups of five.**
- [ ] **30. Kart can access intended sand and grass runoff.**
- [ ] **31. Checkpoints register valid off-road racing lines.**
- [ ] **32. Invalid shortcuts still fail lap validation.**
- [ ] **33. Reverse entry onto boost pads produces forward propulsion.**
- [ ] **34. Normal forward entry onto boost pads still works.**
- [ ] **35. Kart collides with tree trunks.**
- [ ] **36. Kart can pass beneath or beside foliage without oversized invisible collisions.**

For 27–30 compare the overhead and chase views, inspect both grass openings, and try colour group size three then restore five. For 31–32 test both sides of corners, grass at finish, reverse/order violations and large infield cuts. For 33–34 enter each pad forward, backward and facing away; check smooth acceleration/yaw, cooldown and expiry, plus drift mini-turbos. For 35–36 drive into a trunk and through adjacent crown space. Rerun earlier race, drift, recovery and camera checks and record actual hardware.

## v0.3.0 development patch - vertical-contact correction, manual verification pending

This is an additional correction within the existing v0.3.0 patch, with no project version advance. Earlier v0.3.0-dev handling and v0.3.1 corrective history/checks remain preserved. Rerun all prior regressions with these new checks; no automated result marks a manual checkbox accepted.

- [ ] **37. Kart remains vertically stable on flat asphalt.**
- [ ] **38. Kart remains stable while accelerating and braking.**
- [ ] **39. Kart remains stable during normal steering.**
- [ ] **40. Kart remains stable during drifting.**
- [ ] **41. Kart transitions smoothly between asphalt and sand.**
- [ ] **42. Kart can still jump and land normally.**
- [ ] **43. Camera remains stable without artificial bobbing.**
- [ ] **44. Grounded state does not flicker on flat terrain.**
- [ ] **45. Recovery and restart work correctly.**

Test the right and left straights in both directions, coast/stop/brake, countersteer and drift, then cross each sloping shoulder out and back repeatedly. In F3, inspect floor contact while comparing the body and chase view. Use the optional ramp for a genuine takeoff and landing; it must not be pulled down by snapping. Exercise R and F5 before and after a jump. Record real keyboard/gamepad hardware, frame rate and any reproducible remaining bounce. See [diagnosis](../vertical-stability.md).

## v0.3.0 - high-speed visual presentation, manual verification pending

The developer reports the original visual symptom remained after the contact correction. Retain the shoulder fix and all earlier checklist wording/history. The following checks verify visible presentation, including camera angle and rendered screen position; stable body Y or `Ground true` alone cannot pass them.

- [ ] **46. Normal mode remains visually stable at about 80 km/h on a straight.** In A, inspect chassis, helmet, wheels and the road/camera relationship continuously while accelerating, coasting and holding speed. Confirm no periodic apparent pitching or vertical screen movement.
- [ ] **47. A/B modes isolate presentation without changing driving.** F4 cycles A/B/C/D; active mode is visible in F3. Compare the same straight and inputs. B removes cosmetic motion, C freezes orientation, and D uses direct shared-pose follow. Return to A afterward and record which modes still show any symptom.
- [ ] **48. Presentation stays stable across rendering rates.** Use F7 for 60/120/uncapped where supported, with and without F6 recording. Record actual render/physics rates, VSync/device details and relative angle/screen behavior. Capture a short CSV if the symptom remains.
- [ ] **49. Full presentation and existing mechanics survive the fix.** In A, confirm drift lean/wheel animation, a real ramp jump/landing, smooth chase/obstruction behavior, R recovery and F5 restart with immediate camera reset and no old pose trail.

See [diagnosis, capture instructions and measured evidence](../presentation-investigation.md). These remain developer acceptance checks, not automated checkboxes.

## v0.4.0 - Racing Competitors, manual verification pending

- [ ] **50. Seven karts appear on the starting grid.**
- [ ] **51. All racers respect the countdown.**
- [ ] **52. AI completes full laps without skipping checkpoints.**
- [ ] **53. AI brakes appropriately before corners.**
- [ ] **54. AI follows smooth racing lines.**
- [ ] **55. AI can recover from collisions or getting stuck.**
- [ ] **56. AI can overtake slower competitors.**
- [ ] **57. AI does not repeatedly oscillate between passing targets.**
- [ ] **58. Difficulty profiles produce observable differences.**
- [ ] **59. Live positions update correctly.**
- [ ] **60. Race rankings remain valid during off-road driving.**
- [ ] **61. AI and human competitors share physical handling rules.**
- [ ] **62. Finishing order and results are correct.**
- [ ] **63. Restart resets every competitor correctly.**
- [ ] **64. Player kart remains visually stable at high speed.**
- [ ] **65. Existing drifting, boosts, jumps and recovery still work.**

For 50–57 inspect grid clearance, hold controls before GO, drive/block slowly on a straight, force one AI off-road and compare F3/F8 commands and held passing side. For 58 rerun the same field with Casual/Standard/Challenging; compare braking/drift/traffic competence without changing KartConfig. For 59–62 try legal runoff, missed/reversed gates, AI-first and human-first finishes, plus an idle driver/DNF deadline; compare the live table against actual crossings. For 63 restart during countdown/racing/results and after recovery; verify every competitor. For 64 rerun retained presentation checks 46–49 at 60/120/uncapped where possible in A Normal; stable body Y alone is not acceptance. For 65 exercise drift/mini-turbos, pads, the optional ramp, R and F5 with opponents present. Record real device/feel issues and results separately from automation. See [play and debugging procedures](../racing-competitors.md).

## v0.5.0 - Power-Up Mayhem, manual verification pending

- [ ] **66. Kart-to-kart collisions no longer cause unjustified full stops.**
- [ ] **67. Rear-end impacts produce controlled momentum exchange.**
- [ ] **68. Side impacts preserve reasonable forward movement.**
- [ ] **69. Karts do not become stuck inside one another.**
- [ ] **70. Speed pads boost without locking steering.**
- [ ] **71. Braking and drifting remain available during boosts.**
- [ ] **72. Reverse entry onto speed pads works correctly.**
- [ ] **73. Mushroom visual matches the reference.**
- [ ] **74. Red shell visual matches the reference.**
- [ ] **75. Green shell visual matches the reference.**
- [ ] **76. Banana visual matches the reference.**
- [ ] **77. Loot boxes match the supplied reference.**
- [ ] **78. Exactly three loot-box rows appear at the blue map markers.**
- [ ] **79. Each row contains four evenly spaced loot boxes.**
- [ ] **80. All twelve loot boxes are reachable.**
- [ ] **81. Loot boxes disappear and respawn correctly.**
- [ ] **82. Mushroom boosts correctly.**
- [ ] **83. Red shell homes toward opponents.**
- [ ] **84. Green shell travels straight and ricochets.**
- [ ] **85. Banana causes a temporary handling disturbance.**
- [ ] **86. AI collects and uses items.**
- [ ] **87. Item effects do not break race progression.**
- [ ] **88. Restart clears temporary items and projectiles.**
- [ ] **89. High-speed kart visual stability remains correct.**
- [ ] **90. Existing AI racing, drifting, jumping and recovery still work.**

Checks 1-65 and their history remain verbatim. Historical pad-direction lock/full-stop expectations are superseded by the v0.5 requirements for immediate controls and controlled momentum exchange; all other baseline checks remain required. Use [item procedures](../power-up-mayhem.md) for controls, models, placement, tuning and diagnostic comparisons. Automated success does not mark any manual check passed.

## v0.5.0 development correction - Power-Up Balancing & Feedback

Unreleased, pending developer acceptance; no v0.5.1 release is introduced. All prior checks remain unchanged.

- [ ] **91. Mushroom ignores sand speed penalties.**
- [ ] **92. Mushroom ignores grass speed penalties.**
- [ ] **93. Normal off-road penalties return after mushroom expiration.**
- [ ] **94. Red shell causes a visible 360-degree spin.**
- [ ] **95. Green shell causes a visible 360-degree spin.**
- [ ] **96. Banana causes a longer spin-out.**
- [ ] **97. Spin-outs meaningfully reduce racing speed.**
- [ ] **98. Karts recover control smoothly.**
- [ ] **99. AI and human racers receive identical effects.**
- [ ] **100. Mushroom activates radial speed lines.**
- [ ] **101. Speed pads activate radial speed lines.**
- [ ] **102. Speed lines fade correctly and do not obscure gameplay.**
- [ ] **103. High-speed visual stability remains intact.**
- [ ] **104. Existing races, checkpoints, drifting, collisions and items still work.**

Use [the balancing procedures](../power-up-balancing.md) for both terrains, actual body spins, control recovery, speed-line intensity/fade and retained high-speed presentation diagnostics. Automated success does not mark these checks manually passed.

## v0.6.0 - Playable Alpha, manual verification pending

The application now starts at Main Menu; apply prior READY/startup/controls criteria inside a launched session. The raw race scene remains available for exact legacy fixtures. Managed Escape/Start pauses and results return to Main Menu; the new milestone intentionally replaces those raw-scene navigation controls without deleting their historical wording. No old check is marked accepted by this patch.

- [ ] **105. Main menu navigation with keyboard and mouse.**
- [ ] **106. Main menu navigation with a controller.**
- [ ] **107. Quick Race configuration and launch.**
- [ ] **108. Time Trial configuration and launch.**
- [ ] **109. Correct READY/countdown/race progression.**
- [ ] **110. Full race completion and results.**
- [ ] **111. Pause/resume without timer or physics progression.**
- [ ] **112. Restart without stale race state.**
- [ ] **113. Return to main menu from gameplay and results.**
- [ ] **114. Audio feedback and independent volume settings.**
- [ ] **115. Settings persistence after relaunch.**
- [ ] **116. Windowed/fullscreen and resolution behavior.**
- [ ] **117. Gamepad driving and UI interaction.**
- [ ] **118. No critical regressions in AI, drifting, boosts or items.**
- [ ] **119. Repeated races without crashes, duplicated entities or stale signals.**

Record real keyboard/controller, audio/display/DPI and repeated-session results using [Playable Alpha procedures](../playable-alpha.md). Injected events and automated captures are not physical-device or developer acceptance.

## v0.6.1-dev - Circuit Selection & First Testing Grounds

**Pending developer acceptance.** Rerun baseline checks 1–119, then check both new circuits below. Automated evidence and private-source comparison procedures: [Testing Grounds](../testing-grounds.md). No physical-device or human-play result is inferred.

- [ ] **120. All three implemented circuits appear with correct names and availability.**
- [ ] **121. Each circuit card shows the matching geometry-derived preview, category and description.**
- [ ] **122. Mouse selects circuits and launches the chosen race.**
- [ ] **123. Keyboard focus/navigation selects circuits and reaches Start Race and Back.**
- [ ] **124. Controller D-pad/A/B navigation works on real hardware.**
- [ ] **125. Back preserves race configuration and selected circuit.**
- [ ] **126. Each selected circuit loads the correct world and minimap.**
- [ ] **127. Restart preserves circuit selection.**
- [ ] **128. Quick Race and Time Trial both work on Figure-8 and Yoshi DS.**
- [ ] **129. Both new circuits form continuous closed loops.**
- [ ] **130. Road meshes have no gaps or inverted normals.**
- [ ] **131. Road/shoulder joins and crossing approaches have no critical collision seams.**
- [ ] **132. No unintended at-grade intersections; Figure-8 crossing decks remain separate.**
- [ ] **133. No disconnected road segments.**
- [ ] **134. No unplanned shortcuts, especially near Yoshi close sections.**
- [ ] **135. All seven grid spawns are on road and clear of barriers/other racers.**
- [ ] **136. Road width remains usable without severe distortion at tight corners.**
- [ ] **137. Compare both native top views with private annotated sources; no major silhouette, start or width discrepancy.**
- [ ] **138. Three-lap races count and complete correctly on both circuits.**
- [ ] **139. Directional checkpoints accept only the intended route and direction.**
- [ ] **140. Reverse finish-line crossing does not award a lap.**
- [ ] **141. Skipping a checkpoint does not award a lap.**
- [ ] **142. AI can complete both circuits; review Casual, Standard and Challenging.**
- [ ] **143. Recovery returns to a valid checkpoint pose without advancing progress.**
- [ ] **144. Restart clears temporary boosts, spins, inventory, projectiles and race state.**
- [ ] **145. Items, drifting, mini-turbos, collisions, pause and results retain prior behavior.**
- [ ] **146. Repeated circuit changes leave no old race state or timers.**
- [ ] **147. No duplicated racers after switch/restart/menu cycles.**
- [ ] **148. AI uses the newly selected route, without stale path data.**
- [ ] **149. No orphaned projectiles after leaving or restarting a race.**
- [ ] **150. No duplicated audio loops or stale race bindings.**
- [ ] **151. No critical runtime errors; high-speed visual stability remains intact.**

## v0.6.1-dev - Figure-8 false-wall correction

Preserve checks 1–151. The [crossing diagnosis and physical regression evidence](../figure-8-crossing-fix.md) records automated results separately; developer acceptance remains pending.

- [ ] **152. Upper crossing stays clear across the driving lanes.** Traverse the upper Figure-8 road at about 80 km/h in the center and both passing lanes; no invisible collision or sudden stop.
- [ ] **153. Boosted and opposite-direction crossing traversal stays supported.** Repeat with a mushroom and in the opposite direction; no phantom walls, contact flicker or unexpected launch.
- [ ] **154. Lower road remains clear beneath the crossing.** Drive under the upper road across all three lanes; no collisions with geometry above or unrelated barrier blocks.
- [ ] **155. Rounded lower contacts preserve existing behavior.** Check genuine walls/kart collisions, drifting, shell/banana spins, stable presentation and the original runoff ramp/jump on the reference circuit; repeat ordinary driving on Yoshi.
- [ ] **156. Recovery and restart remain correct on the crossing.** Recover before/on/after the grade and restart during the race; retain the selected circuit, legal checkpoint progress and clean temporary state.

## v0.6.1-dev - circuit racing performance correction

Preserve checks 1–156. Automated timing and geometry results are recorded in the [performance investigation](../circuit-performance.md); these manual checks remain pending.

- [ ] **157. Yoshi racing performance improves with normal gameplay enabled.** Compare reference and Yoshi using the same opponent count, resolution and VSync, with debug overlays/collision shapes off; record FPS during a full race rather than only READY.
- [ ] **158. Cached minimaps retain the route and live markers.** Confirm start position, recognizable circuit shape, player marker and moving AI markers on every circuit, in both race modes and selection cards.
- [ ] **159. Map projection remains correct after display changes.** Resize/change resolution and UI scale, including 4:3; route and markers remain aligned without stretching or clipping.
- [ ] **160. Optimized road support preserves handling.** Drive Yoshi/reference straights and tight corners, cross asphalt/runoff boundaries, drift, boost and receive spin-outs; retain stable contact and presentation. Recheck the reference ramp and both Figure-8 decks.
- [ ] **161. Repeated sessions retain performance and clean state.** Switch circuits, restart and return to menu repeatedly; no stale minimap, duplicated markers, runtime errors or progressive slowdown.

## v0.6.1-dev - Bikini Bottom sandbox recovery correction

Preserve checks 1–161. The new scene-specific recovery envelope is described in [validation](../validation.md); this is a sandbox fix, not completed imported-circuit race integration.

- [ ] **162. Valid Bikini Bottom road does not cause boundary/fall resets.** Stop/relaunch `scenes/tracks/Bikini_bottom_test.tscn` with F6; drive a complete loop, including the deepest descent and far left/right sections, without unexpected teleportation.
- [ ] **163. Genuine escape/fall still recovers safely.** Leave the configured safety envelope or fall below the road's fall threshold; return to the authored supported spawn without repeated resets. Shared circuits retain their previous recovery behavior.
- [ ] **164. Fresh scene starts recalculate imported-road limits.** After owner-authored model changes and reimport, relaunch the scene; check the root's road/kart references still resolve, new road extents are covered and the collision/spawn still match the model. No Blender geometry is automatically modified.

## v0.6.1-dev - Bikini Bottom test_v2 recovery wiring

Preserve checks 1–164. The same road-derived recovery setup now covers the separate v2 scene.

- [ ] **165. V2 covers the full road without false boundary/fall resets.** Stop/relaunch `Bikini_bottom_test_v2.tscn` with F6; drive the lowest descent and outermost road sections, then a full loop. Confirm no unexpected teleportation. Repeat after a reimport and fresh scene start.
- [ ] **166. V2 retains genuine recovery and its authored spawn.** Exit the safety envelope or fall below its configured threshold; recover to a supported spawn with cooldown intact. Recheck the original Bikini Bottom sandbox.

## v0.6.1-dev - Circuit 8 environment completion

Preserve checks 1–166. Automated and native results are documented separately; environment assembly remains pending developer/artistic acceptance.

- [ ] **167. Complete an uninterrupted Circuit 8 lap.** Drive the full Figure-8 in Time Trial with the new environment, without unexpected collisions, jumps or resets.
- [ ] **168. Bridge approaches and upper deck stay clear.** Test center and passing lanes, normal/mushroom speeds and an opposite-direction inspection; no snagging or new contact flicker.
- [ ] **169. Underpass clears kart and chase camera.** Traverse the lower road across its usable width; no pier, deck or camera intersection. Existing colored barriers retain their intended behavior.
- [ ] **170. AI still completes the circuit.** Review the seven-racer field over multiple laps with items and all difficulty profiles; inspect any recovery rather than assuming it is harmless.
- [ ] **171. Scenery respects the driving corridor.** Grandstands, flags, bridge fascia and approach verges do not block racing/recovery space; reachable structures have sensible simple collision.
- [ ] **172. New objects remain artist-editable.** Select, reposition, hide and restore each grandstand/flag in Godot; reopen/rebuild the procedural circuit and confirm authored additions survive. Inspect the separate bridge, terrain and collision helpers.
- [ ] **173. Assets load without missing meshes/materials.** Reopen the scene and test a fresh import/exported build; no duplicate environment, missing assets or unexpected import of Blender source files.
- [ ] **174. Review native 1080p performance.** Compare identical GPU/settings/full-field runs before/after; record frame-time percentiles, CPU/GPU/physics time, draw calls, primitives, memory and load time. Target stable 60 FPS; 120 FPS remains a stretch rather than an acceptance claim from average FPS alone.
- [ ] **175. Race integration and regressions remain intact.** Quick Race, Time Trial, checkpoints, items, drifting, recovery, restart and menu returns work; the other circuit environments retain prior behavior.
- [ ] **176. Artistic review against supplied references.** Review overall/bridge/underpass/grandstand captures and in-game views. Accept or adjust original gold bridge treatment, canopy proportions, restrained decoration and two straight stand placements; these intentionally approximate the reference's more extensive stadium.

## v0.6.1-dev - Yoshi coastal environment

Preserve checks 1–176; artistic/developer acceptance remains pending.

- [ ] **177. Full Yoshi lap and race remain valid.** Complete Time Trial and item-enabled Quick Race; checkpoints, laps, finish, drift, items, restart and recovery retain previous behavior.
- [ ] **178. Coastline supports the whole racing corridor.** Road edges and runoff meet grass without missing floors; sea outside the island has no hidden support. Falling off the coast still recovers correctly.
- [ ] **179. Both tunnels clear all lanes.** Drive normal/boosted speeds through each passage, including both sides; no snagging, artificial jumps or camera clipping.
- [ ] **180. Start-area architecture stays outside gameplay.** Houses, tower, stands, trees and flowers do not obstruct racing or safe recovery; inspect the pedestrian square and stand orientation.
- [ ] **181. Assets remain editable and reusable.** Move/hide a tree, bed, tunnel, house and each stand independently; inspect their separate Blender sources and collision wrappers. Road rebuild preserves placements.
- [ ] **182. Review the coastal garden art direction.** Check trees, flower visibility, shoreline, tunnel proportions, start-area composition and subtle water animation in motion; no missing materials or visual seams.
- [ ] **183. Verify 1080p performance on the intended GPU.** Compare warmed-up full-field laps with the same settings, overlays off; target 60 FPS and review frame-time spikes, memory and long-session behavior.
- [ ] **184. Import, session changes and exported builds stay clean.** Reimport changed model copies, switch circuits/restart/menu repeatedly and verify no stale colliders, missing models, duplicate instances or lost placements.

## v0.6.1-dev - banana spin direction correction

Preserve checks 1–184; the new banana behavior supersedes its original half-turn finish.

- [ ] **185. Banana ends facing the incoming direction.** Take a banana on a straight while holding throttle: one visible full turn, temporary slowdown, then forward driving without needing to turn around. Repeat with AI victims.
- [ ] **186. Legitimate steering and other hit reactions remain intact.** Steer during/after a banana; inspect drifting, walls, jumps, shell spins and camera stability. The correction must not teleport heading or force a route direction.
- [ ] **187. Banana cleanup and repeat-hit protection remain correct.** Recover/restart/finish during the effect and test overlapping hits; regain control normally without a stuck or repeatedly extended spin.

## v0.6.1-dev - Circuit 8 reconstruction, Milestone A

Preserve checks 1–187. Previous Figure-8 architecture checks 167–176 retain their history against the archived scene; they are not evidence that the reconstructed stadium exists. Final environment acceptance requires them to pass again when B–D are implemented.

- [ ] **188. Approve the reconstructed road silhouette.** Compare top, perspective and actual chase-camera views; inspect both loops, seam, consistent width and gradual approaches, without visible road cracks, inverted faces or abrupt heading/height changes.
- [ ] **189. Both crossing decks drive cleanly.** Drive center and side lanes on both decks, normal and boosted; inspect approach/crest camera clearance, contact stability and absence of false wall impacts. Temporary floating approaches and missing structure remain documented B work.
- [ ] **190. Complete a full Time Trial and Quick Race.** Verify all checkpoints/laps, AI progress, items, drift, normal jump/contact behavior and results without unexpected resets or geometry snags.
- [ ] **191. Recovery, restart and circuit switching remain valid.** Recover on each raised approach and lower road; restart and switch to/from other circuits. Confirm safe road placement and no duplicated/archived scenery in the active study.
- [ ] **192. Accept A before starting B.** Review temporary materials, saved editable curve, preserved old assembly and documented defects. Check 1080p performance in motion on the developer's PC; approve the road before terrain, bridge structure and stadium work.

## v0.6.1-dev - Circuit 8 stadium environment

Preserve checks 1–192. The developer approved proceeding from the road study via the stadium brief; this does not reconstruct individual historical check results or accept a release. Earlier architecture checks retain their archived evidence; verify the replacement environment below.

- [ ] **193. Grandstands read as a stadium from the kart.** Inspect both sweeping corners and finish stands; distinguish curved seating tiers, stairs, concrete support, closed backs, roofs, columns and restrained crowd colors. Review joins and intentional aisle breaks.
- [ ] **194. Pit complex is complete and grounded.** Inspect eight framed/numbered garages, service doors/equipment, upper glazing/balconies, parapets and control tower; no floating or road-intruding structures. The apron remains non-drivable.
- [ ] **195. Bridge and approaches are structurally coherent.** Inspect continuous deck, girders, caps, four piers, footings, abutments, grass banks and retaining toes from upper, lower and side views; no floating raised road or supports in driving lanes.
- [ ] **196. Both decks preserve gameplay and camera clearance.** Drive boosted and normally in every lane, drift through approaches, inspect the underpass and crest, and recover on both levels without false hits or camera clipping.
- [ ] **197. Rails, catch fences and enclosure are continuous.** Inspect corners, elevations and closure; no major gaps, overlapping road obstructions or empty ground horizon in the six documented chase views. Review fence aliasing on the intended display.
- [ ] **198. Original materials and signage remain readable.** Check garage numbers, gantry, lamps, signs, tower, concrete, seating, glass treatment, metal and turf under normal lighting. Decorative timing/lamps do not replace HUD information.
- [ ] **199. Complete Time Trial and item-enabled Quick Race.** Full laps retain gates, lap timing, AI, items, collisions, boosts, drift and results without scenery-related recovery or jams; restart/menu/circuit switching remain clean.
- [ ] **200. Reusable authoring survives iteration.** Edit/move one stand, garage, sign and mast, then reimport a model copy. Rebuild the road; stadium instances, materials and placement survive without duplicate visuals. Preserve manual edits before running authoring tools.
- [ ] **201. Verify sustained target-PC performance.** Run warmed-up seven-racer laps at 1080p, overlays off; target 60 FPS and review frame spikes, memory, fence/crowd detail and longer sessions using identical comparison settings.
- [ ] **202. Approve the stadium presentation.** Review all six kart-camera sites, top/overview and bridge side; report remaining art/visibility issues. Inspect an exported build and broader devices before release acceptance. All architectural systems are implemented, but automated checks alone do not grant artistic acceptance.

## v0.6.1-dev - Circuit 8 final polish

Preserve checks 1–202. The developer approved the stadium/environment reconstruction and artistic direction in the final-polish brief; no individual gameplay/device results or release acceptance are inferred.

- [ ] **203. Official artwork replaces arch branding on both sides.** Inspect normal and reverse approaches: supplied colors/transparency/proportions, centered logo, no old text, stretching, mirroring or clipping; pillars, header, lights and approved surroundings remain unchanged.
- [ ] **204. Exactly two pads fit their road sections.** Inspect centered bridge-approach and corner-exit pads: readable forward chevrons, flush elevation/orientation, no gaps, bumps, edge placement or checkpoint obstruction.
- [ ] **205. Human and AI boost behavior remains controlled.** Drive both pads; observe a brief acceleration/feedback with steering and drift available. Test standing occupancy, re-entry, overlapping stronger boosts, restart/recovery and expiry without repeated stacking or unintended launches. Observe AI activation too.
- [ ] **206. Full racing and approved environment remain intact.** Complete Time Trial and item-enabled Quick Race, crossing both decks and all gates; check AI, collisions, laps/results, camera stability and zero scenery changes beyond the logo/pads.
- [ ] **207. Final performance and build review.** Run sustained seven-racer 1080p laps on the target PC, compare identical settings, inspect texture/fence aliasing and test an exported build. Approve final pad feel and logo visibility before release acceptance.

## v0.6.1-dev - visual circuit gallery

Preserve checks 1–207 and their recorded history. Circuit display names are metadata; existing IDs and geometry remain unchanged.

- [ ] **208. Names and player-facing information.** Verify Desert Run, Circuit 8 and Serpent Coast in the playable gallery, with no internal/reference/implementation labels. Deferred Legend Park, Riot Arena and Sunhaven Square remain metadata-only until race-ready; no fake preview or launch card appears.
- [ ] **209. Accurate recognizable previews.** Compare outlines to the actual three circuits: correct proportions, centered scale, consistent stroke, start markers and clear upper crossing on Circuit 8. Reopen selection and inspect resize without stutter or stale previews.
- [ ] **210. Mouse and keyboard selection are predictable.** Click/confirm cards without starting a race. Inspect distinct selected/focused states, arrows, Tab, Down to Start, Enter to launch and Escape/Back to return. Rapidly open/close the gallery without focus loss.
- [ ] **211. Controller navigation is complete.** Verify D-pad, both stick axes, deadzone, held-direction repeat and release on real hardware; A selects/starts only the focused action, B returns, and focus remains visible. Avoid accidental selection from stick drift.
- [ ] **212. Layout adapts to the intended displays.** Inspect 1080p, 720p, 960×540 and 4:3/125% UI: all three cards and footer visible, readable names/description, no overlap/clipping or vertical scroll. Verify more cards scroll horizontally to follow focus when added.
- [ ] **213. Existing races and remembered choices work.** Launch every playable circuit through Quick Race and Time Trial; confirm the correct unchanged scene, items/opponents and race flow. Return/reopen/restart and check per-mode selection/configuration persistence. Review an exported build before acceptance.

## v0.6.1-dev - City Square initial construction

Preserve checks 1–213 and their history. City Square now supersedes the deferred Sunhaven Square catalog status in check 208; the gallery contains four circuits and scrolls horizontally as already covered by 212. Automated results do not mark these checks accepted. [Authoring/evidence and known limits](../city-square.md).

- [ ] **214. Reference topology and elevations.** Drive Avenue → Fountain → City Streets → Docks → Gardens → Avenue for consecutive laps. Compare the overhead: avenue climbs toward the highest plaza, streets descend toward the low harbour and gardens. No misplaced junctions or broken seams.
- [ ] **215. Both stair streets are usable and fair.** Drive the left long staircase and right three short flights, including fork/merge at racing speed. Confirm the same height/drop, near-equal lengths, visible treads, continuous support and comparable manual traversal times. The current AI fixture still differs by approximately 1.35 s; this remains tuning work.
- [ ] **216. Architectural assets are coherent and editable.** Inspect six reusable house types, street-border placement without sidewalks/barriers, facade variation, roof/window/shutter/door/balcony details, foundation seams and reimport of a source copy. Native instances remain individually editable.
- [ ] **217. Supported docks have genuinely exposed edges.** Inspect timber thickness, beams/piles and water from above/side. Drive across deck joins and both edges; no invisible floor or rail prevents a genuine fall.
- [ ] **218. Water recovery preserves the race.** Fall at several dock locations on both stair-route choices, then recover/restart. Respawn upright on safe validated road without checkpoint/lap shortcuts, repeated resets, wrong branch heading or retained item/hit state.
- [ ] **219. Branches preserve human/AI progression.** Mix stair and fountain approaches across multiple laps, then race seven item-enabled competitors on all difficulties. Shared gates, lap timing, live places and results remain correct. Review traffic jams/recoveries and DNF behavior; earlier automated runs included a DNF.
- [ ] **220. Terrain and existing mechanics remain correct.** Garden grass applies existing off-road handling; stone and wood are drivable. Check drift, items, mushroom, landing, collisions and high-speed presentation. Recheck the other three circuits, all modes, gallery focus/outline/selection persistence and restart/menu navigation.
- [ ] **221. Performance and construction acceptance.** Compare warmed 1080p seven-racer item laps with Circuit 8 at identical settings; target sustained 60 FPS and inspect spikes, memory and longer sessions. Inspect every sector, both stairs, an exported build and controller hardware. Excluded decorative scenery stays deferred; approve this construction separately from release acceptance.

## v0.6.1-dev - City Square feedback corrections

Preserve 1–221. The developer approved the house designs; this does not accept the whole circuit or these corrections. The initial timing difference recorded in 215 is superseded by the current 224 fixture; manual balance approval remains pending. [Diagnosis and procedures](../city-square-feedback.md).

- [ ] **222. Edit the City scene normally.** Open `scenes/tracks/city_square.tscn`, expand/select road and house nodes, toggle checkpoint helpers, edit a curve copy and rebuild repeatedly. Close/reopen in the normal editor session; no crash, frozen queue or increasing material overrides. Native automated openings passed, but the original intermittent crash still needs developer confirmation.
- [ ] **223. Avenue entrance is unobstructed across its width.** Drive center, both edges and the right-side fountain approach at low/high speed. The former end house is absent from the portal; no curb, hole, raised lip or collidable decoration blocks the plaza.
- [ ] **224. Wider city streets retain joined architecture.** Both stair streets are at least 20 m wide. Inspect consecutive terrace houses touching along party walls, sensible open junctions, corner-house reuse, foundations/roof seams and original approved styles. Compare both routes manually; the current isolated AI times are approximately 9.37/9.40 s.
- [ ] **225. Finish line never ejects the kart.** Cross all lanes during race start and repeated completed laps, with steering, drifting and boost. No sideways teleport, invisible seam, lost contact or reset into a wall. Recovery/restart still place the kart safely.
- [ ] **226. Avenue checkpoints cover the whole road.** With checkpoint debug visibility enabled, drive both road edges through the last two avenue gates. The last gate lies before the fountain fork; either plaza approach can then be used without a missed checkpoint.
- [ ] **227. Garden grass remains a valid route.** Cross both garden checkpoint planes on connected grass to either side where available, rejoin the road and finish a lap. Retain normal grass handling, ordered gates, lap timing and live ranking; jumping into water or skipping checkpoint order must not award progress.
- [ ] **228. Rerun circuit and application regressions.** Complete multi-lap item races and Time Trials, including both stair routes; inspect camera, collisions, drift, water recovery, menu/restart and the other circuits. Confirm sustained target-PC performance and approve the corrected assembly separately from release status.

## v0.6.1-dev - City Square race/camera launch correction

Preserve 1–228. A saved environment-only translation was removed; use F5 and the application menus to play, F6 on the track scene only for environment authoring.

- [ ] **229. Launch and drive both City Square race modes.** From the normal application, select Time Trial and Quick Race separately, start the countdown and accelerate/steer. The kart starts on the paved avenue, stays grounded and remains clearly framed by its active chase camera. No falling/reset loop or view compressed into scenery. Recheck after restart and returning from another circuit.
- [ ] **230. Keep authored geometry aligned with gameplay data.** Open the City track scene and inspect Ground's local transform: identity relative to Track. Its road, grid, checkpoint helpers, item rows and outline align. If relocating the circuit, move the complete assembly and update any world-space safety bounds; do not independently shift only the environment. Other local authoring metadata remains intact.

## v0.6.1-dev - City Square annotated structural refinements

Preserve 1–230 and all history. Use [the structural guide](../city-square-structure.md) and the supplied black/red/purple/orange annotations. Automatic results do not accept architectural appearance or release status.

- [ ] **231. Preserve the original circuit footprint.** Compare overhead views: avenue, fountain, two city streets, corners, docks and garden paths retain their XZ layout. Checkpoints/minimap/grid still align after elevation station remapping; both alternatives remain usable.
- [ ] **232. Wider docks are structurally complete.** Inspect approximately 19.5 m decks, consistent timber, outward beams/piles, matching collision and seamless land connections at low/high speed. No missing supports, exposed end-cap obstacle or material mismatch.
- [ ] **233. Harbour interior is water with exposed edges.** The grass island and its three houses/colliders are absent. Fall from inner and outer sides of several deck sections; no railing, invisible wall or hidden floor prevents falling. Recovery preserves validated progress without shortcuts.
- [ ] **234. All red boundaries read as continuous urban architecture.** Inspect the fountain perimeter, street entrance, outer streets, interior blocks, harbour descent, coastline, town/garden edge and avenue entrance. Keep intended streets/intersections open; inspect preserved coast/garden corner insets rather than blindly closing a road opening.
- [ ] **235. Architecture retains the approved style.** Original modular house designs remain recognizable, with varied models/facades/roof tones/orientations. New corner links read as roofed buildings with openings and foundations; no sidewalk, curb, grass strip or artificial racing fence separates street facades from pavement. Review roof/window/foundation joins at driving height.
- [ ] **236. Purple rear buildings are removed selectively.** All marked redundant rear houses and collision are absent; the front avenue row and underlying terrain remain. No replacement background assets or stray colliders occupy the cleared area.
- [ ] **237. Every staircase is straight and clear of junctions.** Inspect one long left flight and three short right flights. No curved treads or stairs inside corners/intersections; landings are smooth and the steps span the intended 20 m street.
- [ ] **238. Drive every staircase uphill and downhill.** Use low/high speed and both street sides; transitions must not catch the collider. The kart can climb normally without boost, global handling changes or forced snapping during legitimate jumps elsewhere.
- [ ] **239. Stop, restart and reverse on each flight.** Brake to a standstill halfway, hold, accelerate again and reverse direction/uphill. No permanent stall, creeping into an edge or recovery loop.
- [ ] **240. Ground contact remains reliable.** Monitor F3 during flights, flat landings and the left merge. No flat-road flicker, false takeoff or vertical ejection. Ramp/jump and high-speed presentation regressions remain intact on other circuits.
- [ ] **241. Garden road edges are accessible.** At normal open points on both sides, leave pavement, cross grass and rejoin without a vertical lip or trapping step. Inspect visual/collision agreement, including the graded avenue approach. Deliberate building fronts are architectural boundaries, not grass crossings.
- [ ] **242. Off-road handling and checkpoint integrity remain.** Grass still slows/reduces grip; asphalt behavior returns on re-entry. Crossing a garden gate on grass works, but missing/reversing gates, teleporting, water jumps or illegitimate sector skipping do not award laps.
- [ ] **243. Complete races and application regressions.** Drive multiple consecutive laps and seven-racer item races using both city routes. Verify AI, ranking, camera, timing, items, restart/recovery/menu/circuit switching and the other three circuits. Reopen/edit the City scene normally.
- [ ] **244. Review sustained performance and construction acceptance.** Compare warmed 1080p conditions with the preceding assembly; record frame spikes and scene complexity, not just average FPS. Target 60 FPS, inspect longer sessions/controller hardware and an exported build. Approve structures separately from the later decoration pass and release acceptance.

## v0.6.1-dev - City Square final architectural corrections

Preserve checks 1-244 and their history. Use [the architecture guide](../city-square-architecture.md), the saved source modules and actual chase camera. Automated closure/clearance results do not accept visual quality or release status.

- [ ] **245. Review all six source roofs.** Inspect townhouse, narrow, wide, merchant, corner and harbour modules from front/rear/sides/above, including low angles beneath eaves. Roofs have slopes, ridges, thickness and appropriate gabled/hipped ends; no missing faces or floating sheets.
- [ ] **246. Verify complete exterior volumes.** All four wall sides and foundation bottoms are closed. Gable wall caps meet the seated roofs without daylight holes. Preserve facades, shutters, doors, colours and original detail; no inaccessible interiors are required.
- [ ] **247. Check terrace roof seams.** Inspect touching modules and mixed-height rows, including corner houses. Shared-side roofs meet without interpenetrating overhangs; short front/rear eaves remain believable. No new cracks or flicker at party walls.
- [ ] **248. Review all twelve connecting buildings.** Inspect roof undersides, perimeter returns, exposed sides, corners and graded foundations throughout the existing assembly. No visible paper roofs, exposed backfaces or open gable ends.
- [ ] **249. Inspect the garden entrance while racing.** Approach the garden-to-avenue bend at low and high speed, through centre/left/right lanes. The widened architectural gap is readable, facades clear the driving area and the camera keeps the kart visible.
- [ ] **250. Review entrance continuity.** Inspect the two moved connector groups and eight moved houses from ground and elevated views. Existing corner modules, setbacks and adjacent rows form coherent boundaries without accidental roof/wall intersections or blocked passages.
- [ ] **251. Confirm the structural freeze.** Compare route, widths, elevations, both city streets, four stair flights, fountain, docks and garden paving to the accepted pre-pass structure. Drive stairs uphill/downhill and cross grass edges; none is redesigned by this pass.
- [ ] **252. Complete races with traffic.** Drive consecutive laps with human control and six opponents, using both alternatives. Confirm AI, collision, ranking, items, checkpoints, recovery, restart and results; falls from both dock sides still recover correctly.
- [ ] **253. Recheck presentation and editor stability.** Reopen City Square in the editor, test race launches/return-to-menu/circuit switching, camera turning and high-speed stability on supported controls and an exported build.
- [ ] **254. Review performance and accept architecture separately.** Compare warmed 1080p runs on the same machine, including frame spikes, not only average FPS. Approve roofs and entrance appearance explicitly; this does not release the patch or authorize a decoration pass.

## v0.6.1-dev - City Square local transitions

Preserve checks 1-254 and their history. Use [the local-transition report](../city-square-transitions.md) and the three developer screenshots. This later brief authorizes paving changes only around the garden entrance; the preceding roof work and other sectors remain preserved.

For historical checks 248 and 250, assess the ten retained infills and the two local replacements through checks 257-258. The original wording remains as history; the later brief explicitly replaces those two meshes. All other locations and regression requirements still apply.

- [ ] **255. Avenue/fountain continuity.** Drive toward and away from the fountain on both sides. The four inserted modules close the major gaps, meet the existing terraces and fountain frame, preserve roof quality, and leave the full avenue and sightline open.
- [ ] **256. Wider, finished garden entrance.** Inspect and drive the 18 m paved bend and flared forecourt from centre/left/right lanes. Paving reaches the framing houses without exposed slab ends, grass slits, clipping or malformed geometry; the route stays recognizable.
- [ ] **257. Correct local building replacements.** The two irregular entrance infills and their colliders are absent. The two relocated houses and seven added garden modules form coherent corners/rows, with seated bases, complete facades and no roof intersections or invisible walls.
- [ ] **258. Garden land enclosure and waterfront.** Review the northern connection to the coast frontage and western terrace. Land-facing sides read as town boundaries; the intended route openings, grass play area and waterfront remain open, without new fences or barriers.
- [ ] **259. Contact and camera stability.** Enter/leave real grass beside the apron, accelerate, brake, steer and drift through the bend at racing speeds. No snag, step, false takeoff or camera collapse; surface names and off-road penalties change correctly after their normal debounce/blend.
- [ ] **260. Complete races and traffic.** Test both alternatives, human input and six opponents, with and without items, over consecutive laps. Check AI, passing, checkpoint order, ranking, items, recovery, restart and results. Record recovery causes rather than assuming every item race has none.
- [ ] **261. Preserve the rest.** Compare the other 115 original house placements, six source house models/roofs, ten retained infills, other streets, four stair flights, fountain, docks, water recovery and other circuits to the previous baseline. No unrelated housing or layout changes.
- [ ] **262. Editor, performance and local acceptance.** Reopen/edit City Square, inspect low/elevated racing views and test an exported build/controller. Record warmed 1080p frame times and longer-session behaviour. Accept these local changes explicitly; no next milestone or release is implied.

## Menu and music update - v0.6.1-dev (manual acceptance pending)

Retain checks 1-262 unchanged. Run these with speakers/headphones and the exported build as well as the editor; automation does not establish listening acceptance.

- [ ] **263. Menu continuity.** Navigate Home, race configuration, circuit gallery, settings and credits; the menu theme loops without restarting. No additional selection menus are implied.
- [ ] **264. Standard race.** Complete three laps; general music begins at GO, final music begins on entering the last lap and loops until completion, then menu music plays with results.
- [ ] **265. Configurable laps.** Test one, two and five laps. A one-lap race starts with the final theme; all others switch exactly once at the correct lap.
- [ ] **266. Local authority.** Let an AI enter its final lap first; music stays with the local player's progression. Reverse/duplicate finish crossings do not switch themes.
- [ ] **267. Normal-lap pause.** Pause, wait and resume; menu music plays during pause and racing resumes at the same audible musical position without restarting.
- [ ] **268. Final-lap pause.** Repeat on the final lap; resume the final theme at the retained position.
- [ ] **269. Repeated pause.** Rapidly pause/resume, including during fades; no overlapping music, wrong themes, stuck silence or lost playback position.
- [ ] **270. Pause settings.** Open/close settings while paused; menu playback remains continuous and race playback stays suspended.
- [ ] **271. Restart.** Restart during normal/final laps and pause; the next countdown/GO resets music state and selects the proper initial theme.
- [ ] **272. Abandonment.** Quit a paused race to Home; menu playback continues without restarting. Start another race and verify independent progression.
- [ ] **273. Audio settings.** Adjust/mute Music independently of Effects/Master, apply and relaunch. Preview/cancel restores settings; saved levels apply in menus and races.
- [ ] **274. Loop/fade quality.** Listen across all three loop boundaries and state transitions. Fades are brief; final-lap feedback is urgent, with no unintended layering or clicks. Record any discontinuity in the supplied audio.
- [ ] **275. Missing assets and overrides.** In a disposable test setup, verify missing final falls back to general, missing required music produces safe silence/diagnostics, and optional circuit themes fall back to globals. Restore assets afterward.
- [ ] **276. Regression/device acceptance.** Verify SFX, physics, camera, race/checkpoint rules, scene transitions and longer play remain correct on the target PC/controller. Consecutive ordinary races reset independently; actual Grand Prix testing is deferred until that mode exists.

## v0.7 Phase 1 asset foundations - pending human review

Retain checks 1-276. These checks do not mark the generated prototypes production-ready.

- [ ] **277. Editable neutral templates.** Open both template sources, inspect A-pose, named rig, four actions, scale/orientation and reference geometry; edit/export a duplicate without running the generator over manual work.
- [ ] **278. Manual asset registration.** Import a compatible duplicate through a wrapper and roster resource, without editing core gameplay. Confirm invalid bones/animations/attachments produce actionable errors.
- [ ] **279. Rig deformation and fit.** Scrub every clip; inspect shoulders/elbows/knees/hips, normalized weights, hand grip, pedals, pelvis/seat, hair and frame clearance. Correct remaining clipping and deformation before approval.
- [ ] **280. Art review.** Compare front/rear/side silhouettes, hair, face, mechanic clothing and tubular chassis with the brief. Generated prototypes currently require substantial refinement; record discrepancies explicitly.
- [ ] **281. Pivots and performance.** Exercise steering/axle motion, confirm separate wheel/steering pivots and exhaust alignment, then profile repeated instances. Consolidate compatible meshes before full-grid integration.
- [ ] **282. Approval boundary.** Verify existing game assets and behaviour remain intact. Obtain explicit art/technical approval before gameplay replacement; no additional racers, release or automatic integration.

## v0.7 Phase 2 gameplay integration - manual acceptance pending

Retain checks 1-282. Rivet's prototype appearance is accepted for integration, not final art approval.

- [ ] **283. Complete field.** Inspect local and six AI racers across all four circuits in Quick Race and Time Trial. All use the configured character/kart; palette assignments remain recognizable.
- [ ] **284. Seat and camera.** Confirm facing, pelvis/seat contact, feet inside cockpit, visible head/shoulders, ground clearance and no significant frame clipping. Check 80 km/h straight-line visual stability and genuine jumps/landings.
- [ ] **285. Moving parts.** Accelerate/reverse, steer both ways and drift; wheel direction, front steering, steering wheel, pose transitions and chassis lean work independently per racer. Inspect hand separation at steering extremes (no IK implemented).
- [ ] **286. Colour isolation.** Compare all racer colours; skin, tyres and metal stay neutral, other racers do not change, and canonical purple remains available in the workshop.
- [ ] **287. Effects and gameplay.** Exercise pads, mushroom, mini-turbos, item use/impacts, spin-outs, collisions, falls/recovery and finish/results. Confirm twin exhaust feedback timing and unchanged handling.
- [ ] **288. Lifecycle/music.** Pause/resume in normal/final laps, restart, abandon and start consecutive races. Music position/state remains correct and new drivers reset correctly. Actual Grand Prix sequencing awaits implementation.
- [ ] **289. Replacement workflow.** Reimport a compatible manually authored character/kart through wrappers/profile resources without changing race/physics/AI/items/circuits/camera/menu code. Invalid rig/animation/pivot configuration produces useful diagnostics.
- [ ] **290. Performance.** Profile a full grid on the target PC across all circuits and exported builds. Record the measured reference-sample cost (~15% FPS reduction); no blanket no-regression claim or all-device 60 FPS guarantee.
- [ ] **291. Device/integration acceptance.** Test actual controller input, prolonged racing and exported-device visual stability; record remaining clipping/animation issues and explicitly accept this integration separately from final artwork.

## v0.7.1 Character Selection & AI Roster System - six-kart production (Phase 3) - manual art/fit acceptance pending

Retain checks 1-291; the production racing lineup is not changed by this asset-only phase.

- [ ] **292. Collection and sources.** Open the six-kart collection with F6, cycle all/individual views and inspect each new editable Blender source/GLB/wrapper/profile. Existing Vandal and Rivet remain unchanged.
- [ ] **293. Stardust and Grand Prix identity.** Inspect teardrop body, sweeping comet fins and lights versus the compact vintage torpedo, oval grille, cream stripe, side pipes and windscreen. Confirm distinct silhouettes and the common chassis scale.
- [ ] **294. Deep Sea identity.** Inspect the actual green submarine hull, four framed portholes, seam/rivets, partial observation glass, curved lamp, side fins and three-blade propeller. Confirm driver visibility and rear recognition; no third-party insignia or new physics.
- [ ] **295. Spark and Wildfire identity.** Confirm Spark's squared/chamfered nose, bumper, side power cells, battery and cyan indicators; contrast Wildfire's arrowhead, flame fins/inlays and angular exhaust. Review artistic differences from supplied references.
- [ ] **296. Seated fit.** Toggle the unchanged prototype driver in every kart. Inspect pelvis/seat, glove grips, knees/boots/pedals, head, hair and shoulders from all views and extreme steering poses. Idle joint alignment is automated; full surface clipping and steering IK are not certified.
- [ ] **297. Moving parts and markers.** Exercise forward tyre spin, both steering directions, steering wheel and optional propeller; inspect all markers. Confirm clearance at full steering and no unintended body/wheel intersection, ground clipping or driver concealment.
- [ ] **298. Materials and performance readiness.** Inspect canonical palettes, glass sorting and emissive surfaces under varied lighting/exported builds. Review geometry/material counts and shared wheel meshes; profile a future mixed racing grid before adopting the new assets.
- [ ] **299. Scope and acceptance.** Verify current production visuals/physics/AI/items/camera/music/circuits remain intact. Record art/fit acceptance and remaining compromises separately; do not automatically replace the lineup or declare a release.

## v0.7.2 Character selection and AI identity implementation - manual acceptance pending

Retain checks 1-299 and their history. Automated results do not mark this patch released.

- [ ] **300. Eight visible choices.** Open Choose Racer from Home. All eight names, signature kart names and canonical colour strips fit on one four-column/two-row page at 1080p, 960x540 and supported UI scales, with readable previews and no scrolling/details pages.
- [ ] **301. Draft and confirmation.** Use mouse, keyboard, D-pad and stick. Selection highlight is clear; activating a card neither saves nor launches. Confirm saves and returns Home; Back/Escape/B cancels.
- [ ] **302. Saved identity.** First launch defaults to Rivet; choose another racer, restart the application and change display/audio settings. The choice persists. Invalid/deleted saved IDs safely select Rivet.
- [ ] **303. Unique opponents.** Test six AI and smaller fields including zero. Player is excluded, no identity repeats, names are exact and one of eight is unused in a seven-racer field. The cap remains six AI.
- [ ] **304. Correct visuals and colours.** Inspect all eight identities as player and AI. Six existing signature models match their entries; Kat/Alleycat and The Baron/Sovereign explicitly use temporary visuals. Skin/tyres/metal stay neutral and one racer's tint never changes another.
- [ ] **305. Consistent presentation.** World labels, local HUD, minimap and results use the same assigned identity, with player/AI designation separate. No earlier fixed AI names or generic AI-number aliases appear where character names belong.
- [ ] **306. Event lifetime.** New standalone races draw fresh lineups; restart preserves exact player/opponent order and assigned models throughout the race.
- [ ] **307. Cross-circuit event snapshot.** Inspect/test the event API with one snapshot across circuits and a new snapshot for a new event. Actual Grand Prix UI/points/standings sequence is not implemented and cannot be certified as a completed championship here.
- [ ] **308. Selection changes.** Change saved racer before a new event; its AI pool excludes the new choice. Existing event/restart identities remain fixed; external snapshot edits do not rewrite active participants.
- [ ] **309. Missing optional artwork.** Verify placeholder cards remain selectable when optional previews are unavailable. Final Alleycat/Sovereign and seven new character models are not claimed produced; restore any disposable test assets afterward.
- [ ] **310. Racing regressions.** Drive all four circuits: acceleration/braking, drifting, pads/boosts/items, impacts, jumps/landing, checkpoint progression, fall/recovery, camera stability at speed and finish/results remain correct.
- [ ] **311. Music and menus.** Selection navigation stays on continuous menu music. Normal/final-lap pause/resume retains playback; race launch/restart and return Home maintain expected music. Confirming a racer alone never starts race music.
- [ ] **312. Device/release review.** Test real controller hardware, exported builds, long sessions, UI scaling, fallback visibility, prototype clipping and full-grid frame times. Record developer acceptance separately; retain the dev suffix until release approval.

## Additional karts: Alleycat and Sovereign - manual art/fit acceptance pending

Preserve checks 1-312. The historical v0.7.2 temporary-kart criteria record the previous delivery; these new checks cover their replacement with actual assets.

- [ ] **313. Source/export availability.** Open both editable Blend masters, GLBs, wrappers and preview profiles. Inspect named components/guides and ensure manual re-export preserves the standard attachment contract.
- [ ] **314. Eight-kart comparison.** F6 the collection, use 0/all and 1-8/individual, all four views, driver toggle and marker display. Confirm consistent scale/lighting with the original six unchanged karts.
- [ ] **315. Moving arches and wheels.** Exercise both steering locks, axle rotation and steering wheel. Front arches steer without spinning; rear arches remain static. Check gaps, bodywork and ground clearance; no decorative collisions or new handling.
- [ ] **316. Alleycat identity.** Inspect dominant pink/magenta, compact nose/bumper, rounded arches, swept rear and three real recessed grooves per side. Review pastel highlights under track lighting and distinguish it from comet/flame/tubular/electric designs.
- [ ] **317. Sovereign identity.** Inspect broad symmetric black coachwork, gold grille/original crest/trim, rear housing and exhaust. Confirm satin body versus controlled metallic gold; no manufacturer marks or an excessively long nose.
- [ ] **318. Driver/camera fit.** Inspect the unchanged temporary driver, pelvis/seat, glove/steering and boot/pedal contact at all poses, plus rear-camera head visibility. Record remaining local clipping; no new character rig or steering IK is claimed.
- [ ] **319. Data registration.** Existing Kat/Alleycat and The Baron/Sovereign entries resolve actual geometry and new thumbnails without changed IDs, selection logic, AI assignment or colours. Verify independent paint and neutral components.
- [ ] **320. Acceptance/performance boundary.** Test exported-device appearance, varied lighting and future mixed-grid frame times. Record art/fit approval separately from release acceptance. Character modelling remains deferred to v0.8; no new stats, music or gameplay systems.

## Review record

| Build | Date/tester | Controls/hardware/resolution | Checks/results | Acceptance |
| --- | --- | --- | --- | --- |
| v0.2.0 | Developer, confirmed 2026-11-08 | Original device details not recorded | Original 1–10 reported passed | Accepted baseline |
| v0.3.0-dev - Arcade Handling | Pending | Pending | Handling 1–26, retained corrections/regressions and vertical checks 37–45 and presentation checks 46–49 pending | Not accepted/released |
| v0.3.1 - Corrective Patch | Pending | Pending | 1–36 plus retained runoff regressions pending; runtime identity currently 0.3.0-dev | Not accepted/released |
| v0.3.2 | Developer-reported released baseline | Historical device details not supplied | Prior detailed checkbox results not reconstructed | Released baseline per developer |
| v0.4.0-dev | Pending | Pending | Retained 1–49 plus new 50–65 pending | Unreleased / not accepted |
| v0.5.0-dev | Pending | Pending | Retained 1-65 plus new 66-90 pending | Unreleased / not accepted |
| v0.5.0-dev balancing correction | Pending | Pending | Retained 1-90 plus new 91-104 pending | Unreleased / not accepted |
| v0.6.0-dev | Pending | Pending | Retained 1-104 plus alpha 105-119 pending | Unreleased / not accepted |
| v0.6.1-dev | Pending | Pending | Retained 1–119 plus circuits 120–151 pending | Unreleased / not accepted |
| v0.6.1-dev crossing correction | Pending | Pending | Retained 1–151 plus crossing 152–156 pending | Unreleased / not accepted |
| v0.6.1-dev performance correction | Pending | Pending | Retained 1–156 plus performance 157–161 pending | Unreleased / not accepted |
| v0.6.1-dev Bikini Bottom recovery correction | Pending | Pending | Retained 1–161 plus sandbox 162–164 pending | Unreleased / not accepted |
| v0.6.1-dev Bikini Bottom v2 recovery wiring | Pending | Pending | Retained 1–164 plus v2 165–166 pending | Unreleased / not accepted |
| v0.6.1-dev Circuit 8 environment | Pending | Pending | Retained 1–166 plus environment 167–176 pending | Unreleased / not accepted |
| v0.6.1-dev Yoshi environment | Pending | Pending | Retained 1–176 plus coastal environment 177–184 pending | Unreleased / not accepted |
| v0.6.1-dev banana heading correction | Pending | Pending | Retained 1–184 plus banana 185–187 pending | Unreleased / not accepted |
| v0.6.1-dev Circuit 8 reconstruction A | Pending | Pending | Retained regressions plus road 188–192 pending; earlier architecture retained in archive | Unreleased / not accepted |
| v0.6.1-dev Circuit 8 stadium | Developer approval, 2026-11-26 final-polish brief | Individual device details not provided | Environment reconstruction/artistic direction approved; granular 193–202 gameplay/device results not supplied | Art direction approved; not released |
| v0.6.1-dev Circuit 8 final polish | Pending | Pending | Retained regressions plus polish 203–207 pending | Unreleased / not accepted |

| v0.6.1-dev circuit gallery | Pending | Pending | Retained regressions plus gallery 208–213 pending | Unreleased / not accepted |

| v0.6.1-dev City Square construction | Pending | Pending | Retained regressions plus City Square 214–221 pending; timing/traffic limits outstanding | Unreleased / not accepted |

| v0.6.1-dev City Square feedback | Pending | Pending | Checks 222–228 and all retained regressions pending; house designs approved separately | Unreleased / not accepted |

| v0.6.1-dev City Square structures | Pending | Pending | Checks 231–244 plus retained regressions pending; no decoration/release acceptance | Unreleased / not accepted |

| v0.6.1-dev City Square architecture | Pending | Pending | Checks 245-254 plus all retained regressions pending | Unreleased / not accepted |

| v0.6.1-dev City Square local transitions | Pending | Pending | Checks 255-262 and retained regressions pending | Unreleased / not accepted |

| v0.6.1-dev menu/music | Pending | Pending | Checks 263-276 plus retained regressions pending; actual Grand Prix mode unavailable | Unreleased / not accepted |

Automation is documented separately in [validation](../validation.md). A checkbox is a human verification result, not a unit-test result. Codex must never stage, commit, push, tag, publish a release or perform GitHub actions.

Phase 2 integration acceptance remains pending; prototype art acceptance alone does not mark a release.

## v0.7.3 - Race Interface - manual acceptance pending

Preserve checks 1-320 and their recorded history. Automated checks do not imply developer acceptance or release.

- [ ] **321. Default corner HUD.** Enter Quick Race and Time Trial: square inventory top left, official timer/laps top right, position bottom left and minimap bottom right; the centre is clear and testing/debug information starts hidden.
- [ ] **322. Positions.** Verify live authoritative positions, the larger numeric component/smaller ordinal suffix and exact supplied 1st-8th palette with readable outlines. Eight display values must not increase the six-AI limit.
- [ ] **323. Timer.** Verify mm:ss.XXX padding, stable digit positions, zero during countdown, pause/resume, official finish freeze and new-race/restart reset.
- [ ] **324. Laps.** Verify validated local progression for one and multiple configured laps, including final-lap accent; no HUD-created progress.
- [ ] **325. Inventory artwork.** Inspect a neutral empty square and all four actual item icons at an identical size. Consumption/loss clears the icon; Time Trial cannot acquire competitive items.
- [ ] **326. Predetermined roulette.** Collect a real box; inspect rapid cycling, deceleration, approximately two-second reveal and short flash ending on exactly the granted item without rerolls or duplicate grants.
- [ ] **327. Use gate.** Attempts during roulette cannot consume/spawn an item, including direct activation paths. A held button cannot fire automatically at reveal completion; a fresh valid press uses the original item system.
- [ ] **328. Roulette pause.** Pause in each animation phase, wait and resume; reveal timing and reward remain unchanged while paused.
- [ ] **329. Roulette cleanup.** Test second boxes while rolling/held, losing an item, recovery, restart, leaving the race and finishing mid-roll. No obsolete animation grants an item or contaminates the next race.
- [ ] **330. Route outlines.** Verify actual proportions and positions on all four playable circuits, City Square branches and Circuit 8 upper-road clearance band. Exact top-down overlaps retain their documented height ambiguity.
- [ ] **331. Racer markers.** Check all roster colours, especially black/dark blue/dark green, thin AI outlines and the player's stronger outline/approximately 1.67x radius, drawn above opponents. Recovery updates world positions immediately.
- [ ] **332. Independent overlays.** F2 toggles testing telemetry and F3 independently retains existing checkpoint/AI/presentation diagnostics. Test all four combinations and F4/F6/F7/F8; neither key affects driving.
- [ ] **333. Six main-menu actions.** Inspect the original logo and left-aligned Quick Race, Time Trial, Choose Racer, Settings, Credits and Exit Game; verify every original destination with mouse, keyboard and controller.
- [ ] **334. Showcase mapping.** Verify Vandal, Stardust, Grand Prix, Deep Sea, Spark and Wildfire in that menu order. Only one driver-free kart renders in one shared viewport, transitions smoothly and never changes saved player identity.
- [ ] **335. Exact version identity.** Main menu displays v0.7.3 - Race Interface from authoritative project settings. Development/export metadata and the four agreed historical titles match VERSIONING.md and CHANGELOG.md; no release is implied.
- [ ] **336. Responsive layout.** Review windowed/fullscreen, 960x540, 1024x768, 1080p and UI scales 0.85-1.25. No clipping, corner overlaps, blocked focus or panel collisions; debug content remains scrollable.
- [ ] **337. Music continuity.** Menu focus/showcase changes do not restart menu music. Preserve race/final-lap/pause/resume/restart/results behaviour and existing volume settings.
- [ ] **338. Gameplay regression.** Verify races, all six AI, roster assignments, checkpoints/results, drifting, items and collisions. Reuse event lineups across circuits through the existing API; no playable Grand Prix mode is claimed.
- [ ] **339. Device performance.** Profile a full active grid on each circuit at 1080p on the target PC, including exported builds, and compare player/testing/debug layers. Confirm no significant HUD/minimap cost; native development samples are not a universal 60 FPS guarantee.
- [ ] **340. Developer acceptance.** Review final framing, typography, roulette rhythm, input-device behaviour and all previous regressions; record explicit acceptance and outstanding limitations before release.


## v0.7.4 - Sound of Speed - manual acceptance pending

Preserve checks 1-340 and their original version/history. Inherited check 335 describes the v0.7.3 milestone; check 355 verifies the current development identity. Audio automation does not establish listening or release acceptance.

- [ ] **341. Continuous engine.** With music playing, listen at idle, acceleration, braking, reverse, cruise and maximum speed. Pitch/gain change smoothly and remain playful; the engine does not restart with speed changes.
- [ ] **342. Loop quality.** Listen through several engine and sliding loops with music muted and enabled; no audible click, silence or disruptive repeating seam. Compare headphones and speakers.
- [ ] **343. Drift entry.** A real valid drift plays one ignition and one friction loop. Small steering changes and sustained drift never replay entry or stack sliding loops.
- [ ] **344. Charge progression.** Listen across all four charge stages: about 400/250/180/140 ms cadence, three sparkle variations, no immediate repetition and subtle pitch/gain changes. Maximum charge remains readable rather than an overpowering alarm.
- [ ] **345. Successful release.** Release a valid charged drift at each tier: one existing exit burst and brief engine accent, friction/sparks stop, normal engine returns smoothly and the original boost strength/duration is preserved.
- [ ] **346. Aborted drift.** Uncharged/low-speed release, falling, severe impact and item hits cancel feedback without a success burst; sparks stop immediately and friction fades away.
- [ ] **347. Consecutive events.** Rapid consecutive drifts and accepted same-source mini-turbos each produce one appropriate cue. Weaker rejected boost requests do not sound successful; no accumulated sliding or spark voices remain.
- [ ] **348. Boost accents.** Mushroom and track pads retain existing feedback and briefly accent the engine, then settle without perpetual rising pitch or changed driving behaviour.
- [ ] **349. Recovery/reset.** Recover during drifting, charge, release and boosting; transient sounds clear, engine remains continuous and no obsolete cue follows the reset.
- [ ] **350. Pause/resume.** Pause during engine, friction, sparks and release; loops and cadence freeze, then resume without engine restart or duplicated ignition/reward. Pause/settings navigation remains functional.
- [ ] **351. Race cleanup.** Finish, restart from driving and pause, return to menu and start another race repeatedly. Old loops/sparks stop, one new engine starts, and no stale signal/cue follows an old kart.
- [ ] **352. Existing audio settings.** Effects and Master volume/mute affect all recorded kart sounds; Music remains independent. Changes persist through the existing Apply/settings system.
- [ ] **353. Music balance.** Engine, ignition, sliding, maximum spark charge and release remain audible without overwhelming normal/final-lap music. Menu music, final-lap switching and decoder-preserving pause/resume remain correct.
- [ ] **354. Standalone and local ownership.** Test F5 application and F6 on main.tscn. Both have local kart audio without duplicated item/drift cues; six AI opponents do not produce an excessive non-spatial engine stack.
- [ ] **355. Current identity and regressions.** Menu shows v0.7.4 - Sound of Speed; development/Windows metadata match. Confirm checkpoints/races/results, items, AI identities, drifting/jumps, collisions and stable high-speed presentation remain intact on all playable circuits.
- [ ] **356. Device/listening acceptance.** Test a 1080p full grid and an exported build with real headphones/speakers and controller. Record subjective loop/mix/latency issues and all inherited regressions before explicitly accepting this unreleased patch.


## v0.7.4 - Item Box Audio Integration - manual acceptance pending

Preserve checks 1-356 and their original history. Current version remains v0.7.4 - Sound of Speed; automated PCM and visual checks do not establish listening or release acceptance.

- [ ] **357. Successful collection only.** Drive through a real box: one crystalline burst at its position and one roulette. Nearby passes, repeated overlap with the hidden box and attempts while holding/rolling an item produce no additional collection audio or reward.
- [ ] **358. Visual tick synchronization.** Observe scrolling at normal and low rendered FPS: exactly one tick for each different scrolling icon actually displayed, with no independent ticking or catch-up burst. Intermediate/final phases become less frequent.
- [ ] **359. Tick mix.** Listen for subtle pitch variation, restrained volume and one tick voice without stacked tails. Review whether stopping the 404 ms source on fast icon changes causes audible cut-off artifacts.
- [ ] **360. Predetermined reveal.** Final actual-item image and musical confirmation coincide once. The tick stops, inventory retains the same reward and the existing two-second use gate/held-button release rule remains unchanged. A matching icon during scrolling is not a confirmation.
- [ ] **361. Local-only sequence.** Run with six AI, including near/simultaneous box collections. Only the human's successful pickup triggers their break/tick/confirmation; AI acquisition, item use and probabilities remain unchanged.
- [ ] **362. Pause/resume.** Pause during destruction, scrolling and confirmation. Audio/reveal timing freeze and resume without a repeated icon tick, break or confirmation; menu navigation and music retain their behaviour.
- [ ] **363. Cancellation.** Clear inventory, recover, interrupt before the first visual update or finish during roulette. Playback stops and no false final confirmation occurs. Item eligibility/ownership remain governed by existing rules.
- [ ] **364. Restart/exit and repeat.** Restart during roulette, return to menu, enter another race and acquire/use consecutive items. No old voices/callbacks survive, and each eligible new collection receives exactly one sequence. Check F5 application and F6 main.tscn.
- [ ] **365. Combined audio/regressions.** Review spatial break clarity, subtle ticks and more prominent confirmation with engine, drift, boosts, item hits and both racing themes. Effects/Master settings apply, Music is independent, and high-speed presentation/race/AI/circuit behaviour remains unchanged.
- [ ] **366. Device acceptance.** Listen on target-PC headphones/speakers and in an exported full-grid build. Record mix, latency and tick-tail issues alongside all retained regressions before explicitly accepting this unreleased v0.7.4 continuation.


## v0.7.4 - Pickup/drift-entry tuning - manual acceptance pending

Checks 1-366 and their history remain unchanged. Current development remains 0.7.4-dev - Sound of Speed.

- [ ] **367. Pickup attack and mix.** Collect a real box while racing with engine/music: the break is slightly louder and its attack more immediate, without a click, harsh transient or predicted/duplicate pickup. Review spatial clarity and existing Effects settings.
- [ ] **368. Drift ignition attack and mix.** Enter repeated valid drifts: ignition is slightly louder and more immediate, without a start click, repeated entry cue or excessive level. Sliding, sparks, release, pause and recovery retain their existing behaviour.


## v0.7.4 - Consolidated Audio - manual acceptance pending

Keep checks 1-368 and their recorded history unchanged. Current development remains 0.7.4-dev - Sound of Speed; automated playback is not developer listening/release acceptance.

- [ ] **369. Existing driving audio.** Rerun idle/acceleration/cruise/max-speed, boost accent, ignition, sustained slide, all charge tiers and successful/aborted drift release with music. Preserve accepted pickup/ignition gain and onset tuning.
- [ ] **370. Kart contacts.** Test gentle/strong kart-to-kart impacts: recording intensity follows actual closing speed, normal pitch stays consistent and continuous contact does not spam impacts.
- [ ] **371. Walls.** Test glancing, direct and heavy wall contacts: lower/heavier character and longer retained decay scale with actual normal approach speed. Resting/low-speed wall pressure stays restrained; physics is unchanged.
- [ ] **372. Player reaction.** A genuine shell/banana spin starts one complete cartoon vocal. Prolonged spins/minor bumps never replay it, and a later valid spin never stacks multiple vocals. Review the supplied non-verbal character with speakers/headphones.
- [ ] **373. AI reaction isolation.** All six AI may collide/spin without starting the human vocal. AI-only debug races likewise have no player-specific reaction.
- [ ] **374. Reappearance.** Fall/recover and manually recover: one respawn recording follows actual repositioning, clears old vocal/drift tails and retains engine transport. Falling itself, initial grid placement, cooldown-rejected recovery and race restart stay silent.
- [ ] **375. Shell launch.** Red and green shells from human/AI play spatial launch once only after successful activation. Empty inventory, roulette/use lock and actor-limit rejection stay silent; item rules are unchanged.
- [ ] **376. Shell flight.** Follow both shell types: subtle spatial loop follows active position and stops on hit, expiry, removal or leaving range. Inspect seams and paused/resumed playback without transport restarts.
- [ ] **377. Flight priorities.** Launch several nearby/distant shells: at most three relevant loops remain, closer/local threats are preferred and ordinary updates do not restart retained assignments. Whistles never overwhelm important local cues.
- [ ] **378. Shell impact.** Accepted racer hits play the dedicated shell recording and appropriate existing spin/vocal. Spent/immune/repeated contacts cannot duplicate impact, and generic collision/item tones do not double it.
- [ ] **379. Banana deployment.** Successful local/AI deployment uses banana_drop.wav once at the actual drop. Invalid use remains silent; banana placement, fall/settle and owner grace are unchanged.
- [ ] **380. Banana slip.** A real settled-banana hit plays its playful dedicated recording and valid local reaction, with no violent generic impact stack or duplicate hit. Existing spin/recovery handling stays intact.
- [ ] **381. Mushroom.** Successful consumption plays mushroom_boost.wav once, shares the existing brief engine accent and remains distinct from mini-turbo. Rejected activation is silent; boost strength/duration/off-road immunity are unchanged.
- [ ] **382. Reserved assets/pads.** super_mushroom_boost.wav stays reserved for a future item; the existing speed-pad cue is unchanged. No new item, menu theme selection or reserve recording is introduced.
- [ ] **383. Busy-grid mix.** Run a full seven-racer item race: protected local impacts/boosts remain distinct, nearby AI is quieter/spatial, distant events are culled and no stack of full-volume opponent engines or excessive voices occurs.
- [ ] **384. Lifecycle.** Pause/resume with live shells, vocal, collision and boost. Restart, finish and exit repeatedly; old voices/callbacks stop, no stale event enters the next race and still-valid shells are not restarted by a local recovery.
- [ ] **385. Item-box/music regression.** Preserve box break/visual ticks/final confirmation and existing settings. Menu/general/final music, final-lap transitions and decoder-preserving pause are unchanged; Effects/Master control all new effects.
- [ ] **386. Acceptance and device regression.** Test an exported full-grid build on target PC, prolonged play, real audio-device latency/headroom, perception/voice stealing and all retained gameplay/checkpoint/item/AI/high-speed stability regressions. Record explicit acceptance before release.


## v0.7.4 - Wall timing and incoming red audio - manual acceptance pending

Checks 1-386 and their history remain unchanged. Current development remains 0.7.4-dev - Sound of Speed.

- [ ] **387. Immediate wall response.** Hit a wall normally and while a shell/banana impact tail is playing: the collision should sound at contact, without waiting roughly half a second or cutting off the dedicated item hit. Check the original reported case on the target audio device.
- [ ] **388. Contact mix/lifecycle.** Review the new attack for clicks, heavy/soft intensity, simultaneous-contact balance, cooldown spam suppression, pause, recovery and restart. No gameplay collision behaviour changes.
- [ ] **389. Incoming red prominence.** Have AI launch a red shell that actually targets the player: its flight is obvious and spatially readable with engine/music, including from behind and at longer range. Adjust subjective loudness only after listening.
- [ ] **390. Threat selection.** With several closer green/owned/non-targeting shells, the actual pursuing red remains audible within the three-loop cap. No extra warning plays for a red targeting somebody else or an owned shell.
- [ ] **391. Threat continuity.** Approach/retarget/pause/resume and expire/hit: gain changes do not restart the loop, physical targets/steering stay unchanged and the warning stops with its actual shell.
- [ ] **392. Real-device acceptance.** Test busy-grid masking/headroom, multiple incoming reds, speakers/headphones and an exported build. Record physical-device latency and regress all retained audio/gameplay checks before accepting v0.7.4.


## v0.7.5 - Race Day: initial menu/credits - manual acceptance pending

Checks 1-392 retain their original scope/history. Initial UI work does not complete or release the whole Race Day patch.

- [ ] **393. General menu artwork.** Home uses main_UI_Background.png with its original colours/composition and aspect-preserving cover crop. Logo, six existing options, showcase and visible focus remain readable; no stretch or unnecessary overlay.
- [ ] **394. Dedicated credits artwork.** Credits uses credit_UI_background.png, distinct from the home image, with readable text and consistent branding.
- [ ] **395. Complete content.** Compare both visible columns against resources/credit.txt: Creation on the left, Third-Party Software on the right, every contributor/content/software/copyright/disclaimer/independence entry intact and in its original category. No abbreviations or invented attribution.
- [ ] **396. Single-page typography.** Both sections appear simultaneously with comfortable type, consistent wrapping/paragraph spacing and balanced columns; no scrolling, pagination, hidden lines, overlap or clipped footer.
- [ ] **397. Resolutions and scaling.** Review 1920x1080, 1600x900, 1280x720, 960x540 and 1024x768 at UI scales 0.85/1.0/1.25, including fullscreen/window changes. Background proportions and complete credits remain correct; judge readability on the actual device.
- [ ] **398. Navigation regression.** Mouse, arrows, D-pad/analog, Enter/A, Back and Escape/B retain the existing menu/credits routes and visible focus. Repeated entries/exits never leave obsolete pages or block other menus.
- [ ] **399. Packaging and preservation.** An exported executable loads both supplied images and the complete credit.txt. Existing settings, selections, music/SFX, races/HUD/gameplay/circuits and all retained regressions remain intact.
- [ ] **400. Race Day status.** Menu displays v0.7.5 - Race Day; metadata/docs match and prior history stays intact. Record artistic/device acceptance and the remaining planned Race Day work before accepting/releasing the patch.


## v0.7.5 - Collision attack follow-up - manual acceptance pending

Checks 1-400 and their history remain unchanged.

- [ ] **401. Stronger immediate collision attack.** Recheck the reported late wall sound with the 105 ms recording start, both normally and during item reactions, on the actual audio device. The thump should feel immediate without clicks, false pre-contact cues, duplicate impacts or changed collision physics; retain existing audio/gameplay regressions.


## v0.7.5 - Startup cinematic - manual acceptance pending

Checks 1-401 and their recorded status remain unchanged. Current version stays 0.7.5-dev - Race Day; automation does not establish developer acceptance.

- [ ] **402. Automatic launch.** F5/application launch immediately plays the supplied stadium movie. No menu, HUD, debug labels, skip button or prompt is visible.
- [ ] **403. Once per session.** Settings, credits, a completed race and returning from gameplay all reach the menu without replaying the cinematic. Relaunching the application plays it again.
- [ ] **404. Native presentation.** Playback is visually smooth at its original 1280x720/24 FPS; no corruption appears in later lightning frames. Window resizing and fullscreen preserve 16:9 with black letterboxing as needed.
- [ ] **405. Logo timing.** Official transparent logo stays invisible until about 5.93 seconds, fades in over 0.5 seconds and remains through the actual end near 7.93 seconds.
- [ ] **406. Logo layout.** Independent logo remains precisely centered and proportional at supported resolutions, UI scales and fullscreen; approximately 45% viewport width in 16:9.
- [ ] **407. Transition.** Movie/logo fade to black, followed by the existing menu reveal, in roughly 0.6 seconds without flashes, loading text or duplicate menus.
- [ ] **408. Audio handoff.** Original movie audio is audible with normal settings; existing menu music starts only during the reveal, without overlap or restarting on menu returns.
- [ ] **409. Settings.** Previously saved resolution/fullscreen, Master/Music volume and mute apply from startup and persist into the menu; Effects remains independent.
- [ ] **410. Input isolation.** Keyboard, mouse and controller cannot skip or activate an underlying menu. Holding Enter/A, a mouse button or stick through the end cannot unintentionally navigate/start a race; releasing restores normal navigation.
- [ ] **411. Failure recovery.** Missing/incompatible video, stopped playback and a stalled decoder produce a diagnostic warning and safely open the menu. Failure cannot block the game indefinitely.
- [ ] **412. Windows package.** Export includes the playable OGV and duration metadata, excludes the source MP4, plays without external codecs/programs and reaches the normal menu. Test a complete executable on the target PC.
- [ ] **413. Lifecycle/regression.** Video/audio resources are released after transition. Credits, menu music, racer/circuit selection, pause, racing and all retained mechanics remain correct; close the window safely during movie/transition/menu.


## v0.7.5 - Race introduction and post-race driving - manual acceptance pending

Checks 1-413 and their status remain unchanged. Runtime stays 0.7.5-dev - Race Day.

- [ ] **414. Launch recording.** Start Race plays the supplied confirmation once; rapid repeated confirmation launches one race and does not restart/cut its audio.
- [ ] **415. Four circuit introductions.** Desert Run, Circuit 8, Serpent Coast and City Square automatically show their authored paths with the complete initialized field.
- [ ] **416. Grid lock.** All seven karts remain stationary throughout the introduction/settling/countdown; timing, checkpoints and item interactions remain inactive.
- [ ] **417. Flyover presentation.** Review the five-second movement, camera framing and environment clearance; racing HUD and debug overlays stay hidden.
- [ ] **418. Fanfare.** The supplied trumpet recording begins with the flyover, resolves naturally and never overlaps countdown audio.
- [ ] **419. Camera settling.** Chase camera and normal HUD return for two seconds with no READY card, extra prompt or input needed.
- [ ] **420. Countdown.** One unchanged continuous recording accompanies 3,2,1 at one-second intervals, then START.
- [ ] **421. Simultaneous release.** At the fourth horn, human/AI control, official timing, competition and existing race music start together.
- [ ] **422. Final horn.** The final horn continues naturally during racing; START disappears one second after release.
- [ ] **423. Pause and cleanup.** Pause/resume preserves both phase clock and audio transport. Restart/abandon cancels stale sequences without duplicate signals.
- [ ] **424. Post-race continuity.** Finishing preserves the same kart, character, velocity, transform and chase camera; safe AI takes over without stopping or teleporting.
- [ ] **425. Ghost competition.** Finished karts cannot block rivals, influence traffic, collect/use items or leave active owned projectiles.
- [ ] **426. Official records.** Additional post-race laps/recovery cannot change official time, lap records or finish position.
- [ ] **427. Live classification.** Unfinished opponents keep racing under existing grace/timeout rules; results update as they finish rather than prematurely assigning DNF.
- [ ] **428. Results input.** Keyboard/mouse/controller navigation works over moving scenery and never controls the finished kart.
- [ ] **429. Post-race recovery.** Cruising follows the racing line at safe speed and recovers if genuinely stuck; restart/menu disposes its controller.
- [ ] **430. Fallbacks.** Missing shot/audio still allows an automatic race start using the grid view; future circuits can supply metadata without controller changes.
- [ ] **431. Modes and lineup.** Quick Race, Time Trial, normal restart and fewer opponents work; restart preserves selected circuit and racer lineup.
- [ ] **432. Device regression.** Review 1080p target-PC frame pacing, high-speed camera stability, audio balance, physical input and all retained racing/item/physics checks.
- [ ] **433. Package and future events.** Validate a full Windows executable. Grand Prix progression/points remain unavailable and must be tested when that mode is implemented; no championship completion is claimed here.


## v0.7.5 - Fixed Settings page - manual acceptance pending

Checks 1-433 and their status remain unchanged. Runtime stays 0.7.5-dev - Race Day.

- [ ] **434. Fixed layout.** All supported resolutions and UI scales show equal VIDEO/AUDIO columns and BACK/APPLY on one page, without scrolling, clipping or overlap.
- [ ] **435. Actual values.** Display Mode, Resolution, continuous 85-125% UI Scale and VSync initialize from the real saved configuration; no Controls paragraph remains.
- [ ] **436. Volume preview.** Master, Music and Sound Effects independently preview slider changes immediately on existing audio buses.
- [ ] **437. Mute state.** Each channel independently toggles its icon/state, dims its slider and keeps the selected volume; unmute restores that value.
- [ ] **438. Effective output.** Master mute silences everything; Music mute affects music only; Effects mute affects SFX only. Test actual headphones/speakers.
- [ ] **439. Apply.** Apply saves values/mutes, stays on Settings and shows subtle success feedback; restarting restores them.
- [ ] **440. Display Keep.** Changing mode/resolution previews the display; Keep within ten seconds persists it.
- [ ] **441. Display rollback.** Revert, Escape or waiting ten seconds restores the working mode/resolution without saving the unsafe preview.
- [ ] **442. Dirty Back.** Back/Escape/B with unsaved changes asks to discard; cancel stays on Settings with edits; discard restores saved audio and returns.
- [ ] **443. Navigation.** Mouse, keyboard and controller operate every selector, slider, mute, footer button and confirmation dialog with visible focus.
- [ ] **444. Pause route.** Settings from Pause preserves the frozen race and returns to Pause; audio previews and rollback timers remain functional while paused.
- [ ] **445. Failure/regression.** Saving failures report failure and retain the prior saved configuration. Check existing music, startup/race presentation, selection, races and target-device display recovery before acceptance.


## v0.7.5 - City Square and item contact corrections - manual acceptance pending

Checks 1-445 and their recorded status remain unchanged.

- [ ] **446. Human transition.** Drive garden to avenue at low, medium and high speed; no false braking, impact or near-stop. Verify both sides of the full paved passage.
- [ ] **447. AI transition.** Review all AI through the same bend at each difficulty, including traffic, without stalls or forced recovery.
- [ ] **448. Road preservation.** Verify road height/clearance, grass edges, scenery and camera remain correct at the contact patch and its boundaries.
- [ ] **449. Stationary pickup.** An eligible stationary human or AI overlapping a box breaks it and receives exactly one item.
- [ ] **450. Rejected overlap retry.** Overlap with a full slot, consume/clear that item while stationary, then collect the still-available box without needing to exit/reenter.
- [ ] **451. Duplicate prevention.** Remain in contact through respawn after a successful pickup: no repeated award until exit/reentry; competing human/AI contacts receive one award per box activation.
- [ ] **452. Feedback and respawn.** Existing break effect/sound and five-second timer remain intact; movement, empty/full inventory and existing cooldown behaviour remain correct.
- [ ] **453. Lifecycle.** Recovery, restart, pre-race locks and finished ghosts retain item restrictions; no extra awards or stuck contact latches.
- [ ] **454. Circuit/device regression.** Regress other circuits, checkpoints, normal momentum/drifting, target-PC frame pacing and sustained seven-racer City play before accepting this patch.


## v0.7.5 - Red shell, player spin input and home safe areas - manual acceptance pending

Checks 1-454 and their status remain unchanged.

- [ ] **455. Valid lock.** A red shell follows only its selected eligible racing opponent; original homing rate, hit and wall rules remain intact.
- [ ] **456. No target.** An empty/ineligible field produces a forward green-style shot, including existing ricochets, lifetime and destruction limits; no arbitrary target is selected.
- [ ] **457. Target loss.** Removal, finish, invalid state or range loss permanently switches to green-style travel without reacquiring or crashing.
- [ ] **458. Spin rejection.** Human red/green shell attempts during spin/control recovery preserve inventory and create no actor.
- [ ] **459. No queued fire.** Hold a rejected press through recovery: no automatic launch. Release/repress fires immediately once control is restored.
- [ ] **460. Driving regression.** Drift/boost shell input remains responsive, AI usage is unaffected and inventory/cooldowns are preserved.
- [ ] **461. Footer.** Version is discreet, lower-left, aligned to content and clear of the right checkers and lower stripes.
- [ ] **462. Button safe area.** All six consistent buttons have breathing room above/below, without touching decorative bands.
- [ ] **463. Identity preservation.** Logo dimensions/proportions, background, button fonts/colours/focus and right-side kart/rotation remain unchanged.
- [ ] **464. Responsive navigation.** Review all supported resolutions/UI scales and mouse, keyboard and physical controller access without clipping.
- [ ] **465. Acceptance.** Compare before/after 1280x720 and 1920x1080 captures, then validate target-device presentation and retained race/menu regressions before release.
