# Turbo Riot - Development and Release History

I started Turbo Riot as a Godot 4 driving prototype and progressively added race rules, computer-controlled opponents, power-ups, authored circuits, original karts and a player-facing interface. This history records the implementations, technical challenges and bug fixes that shaped the game.

**Current development: v0.7.5 - Race Day (`0.7.5-dev`), with its initial menu/credits work implemented and remaining patch work/acceptance pending.**

## Version index

| Development phase | Versions covered |
| --- | --- |
| First Drive | v0.1.0 |
| Race Foundations | v0.2.0, v0.2.1 |
| Arcade Handling | v0.3.0-dev, v0.3.1, v0.3.2 |
| Racing Competitors | v0.4.0 |
| Power-Up Mayhem | v0.5.0, v0.5.1 |
| Playable Alpha and Testing Grounds | v0.6.0, the extended v0.6.1 circuit-development period, and the v0.6.2 Classic validation milestone |
| Game Identity | v0.7.0, v0.7.1, v0.7.2, v0.7.3, v0.7.4, v0.7.5 |

## v0.1 - First Drive

### v0.1.0 - First Drive

I began with a playable Godot 4 driving prototype. My first goal was a kart that felt controllable on a recognizable circuit, with clear visual feedback, before introducing race rules or opponents.

- I established the project structure, reusable kart scene, handling configuration, input provider, chase camera, HUD, tests and documentation.
- I implemented CharacterBody3D movement: forward acceleration, braking, reverse, coasting, steering, lateral grip, gravity and static collision response.
- I separated normalized keyboard/gamepad commands from the kart controller so computer-controlled opponents could later use the same movement system.
- I added a third-person camera that followed the kart and snapped back correctly after a reset.
- I built the initial reference circuit **Desert Run** with an editable closed centreline, generated asphalt, kerbs, coloured barrier blocks, starting markings and collision geometry.
- I added sandy ground, grass, seeded low-poly trees, distant hills, sky and lighting. I used reference images to guide the layout and visual vocabulary, keeping them outside the runtime assets.
- I added the first driving interface with speed, direction, controls and optional diagnostics.

I kept the first prototype focused on driving. The reusable input/controller split and editable circuit gave me a foundation for the competitive field, items and circuit selection added later.

## v0.2 - Race Foundations

### v0.2.0 - Race Foundations

I transformed the driving prototype into a complete single-player timed race. I focused on valid progression around the circuit and a reliable race lifecycle while preserving the driving model.

- I introduced **RaceSession** for deterministic rules/timing and **RaceManager** for scene orchestration.
- I established READY, COUNTDOWN, RACING and FINISHED states, including a shared three-second countdown and driving locks before GO and after finishing.
- I added twelve directed checkpoint planes, swept crossing detection, ordered checkpoint progression and default three-lap races.
- I rejected reverse crossings, out-of-order gates and repeated/invalid finish crossings, preventing shortcuts from manufacturing valid laps.
- I added total, current-lap, last-lap, best-lap and final times, per-lap results and completion actions.
- I added checkpoint-based recovery with a safe pose, fall threshold, cooldown, conservative sustained-wall-jam detection and camera synchronization. Recovery preserved race time and progress; restart reset the complete race.
- I added Enter/Space/Pad A to start, R/Pad Y to recover and F5/Pad X to restart, alongside mouse/keyboard/controller result controls.
- I refined the reference environment, starting-grid placement and visible race feedback while preserving the recognizable circuit.

### v0.2.1 - Bug fixes

I corrected checkpoint and lap-validation errors that caused unintended race behaviour. This follow-up focused on making race progression reliable.

## v0.3 - Arcade Handling

### v0.3.0-dev - Arcade Handling

I expanded the handling with accessible off-road areas, drifting, mini-turbo rewards, boosts and legitimate jumps. I corrected the circuit geometry first: surface-dependent driving would have little value if an impassable fence blocked the sand or grass immediately beyond every kerb.

**Road boundaries and runoff.** I separated road edges from physical containment. Independent left/right clearance profiles, segment-specific barrier settings, authored outer boundaries and optional openings allowed selected straights to have wide runoff while narrow bends retained containment. Sloped shoulders joined the asphalt to the lower sand, allowing the kart to leave and re-enter the road. Trees respected the new accessible areas. The geometry prerequisite passed **203 checks before the new surface/handling physics was introduced**.

**Surfaces and drift.** I added asphalt, sand, grass and pad surface resources to supply acceleration, speed and grip multipliers. Detection, debounce and smoothing kept surface transitions gradual. Holding Shift/LB while steering at sufficient grounded speed enabled a controlled drift, with countersteering and lateral slip. Valid drift activity charged three mini-turbo tiers; releasing a valid drift rewarded a boost. Air, low speed, recovery and severe impacts cancelled invalid charges rather than granting free turbos.

**Boosts and airborne movement.** I added a shared BoostController supporting temporary effects, strongest-wins/replace policies and gradual restoration of normal caps. Reusable directional pads provided boosts with per-kart entry/cooldown protection. An optional ramp in the outside sand tested incline contact, takeoff momentum, reduced airborne steering, gravity and landing. Airborne throttle did not manufacture horizontal speed.

**Presentation and configuration.** I used separate visual children for chassis pitch/lean, wheel steering/spin, tyre dust/smoke, charge colours and boost exhaust. KartConfig exposed the new tuning. Recovery, restart, finishing and pre-GO locks cleared temporary effects. The acceptance checklist expanded without replacing the v0.2 baseline.

### v0.3.1 - Corrective Patch

I refined the reference circuit's geometry, boundaries and driving corridors after testing the new handling mechanics.

- I re-proportioned the saved reference road to the overhead, using a 14.4 m asphalt ribbon and 0.18 m per reference pixel, with corrected tangents and valid road/shoulder triangles.
- I authored a stepped outer fence and T-shaped infield fence independently from the road, with two intentional grass-access openings.
- I added editable BarrierRun resources and continuous groups of five red, five blue, five yellow and five green blocks around corners and seams. Visible blocks and physical collision used matching endpoints.
- I repositioned twelve checkpoints and widened legal corridors to include connected sand/grass routes, while retaining order, direction, minimum travel and route ownership validation.
- I corrected directional pad entry, including reverse/wrong-heading approaches. This historical redirect behaviour was subsequently revised in v0.5 so pads preserved immediate steering authority.
- I added shared lightweight tree-trunk collision while leaving foliage non-solid, moved the optional ramp to clear the wider road, and refined sustained-wall-jam verification.

### v0.3.2 - Persistent Visual Oscillation fix

I carried out **two separate investigations** to identify and fix the persistent visual oscillation that had appeared during driving.

**First investigation: real false takeoffs.** I instrumented the controller to record body Y, vertical velocity, grounded state/normal/distance, visual offset and camera Y. Flat asphalt was stable, but a 6,000-tick circuit trace reproduced **56 airborne frames at road/shoulder joins**. Ordinary floor-tangent motion could request upward world velocity, disabling automatic snapping; cached incline motion then amplified the false takeoff. I corrected grounded movement to use horizontal motion plus world-down contact speed. Only genuine contact with a marked launch ramp retained incline takeoff momentum. The corrected trace recorded zero airborne frames, while real ramp jumping remained supported.

During further driving tests, I still observed high-speed porpoising on ordinary straights near 80 km/h with `Ground true`. I retained the shoulder fix and investigated the visible motion separately; stable physics-body height did not establish a stable camera view.

**Second investigation: render/camera timing.** I found that the camera was reading discrete physics poses while smoothing every rendered frame. At different physics/render rates, apparent camera-to-kart distance, pitch and screen position oscillated. I enabled physics render interpolation, sampled one shared interpolated target pose per camera update, prevented double interpolation on the render-updated camera/visual child, and integrated follow smoothing for a moving target instead of repeatedly treating its endpoint as stationary. Driving equations and normal smoothing rates were preserved.

I kept diagnostic modes available: F4 selected Normal, Static visuals, Fixed camera orientation or Minimal rendering; F6 recorded transform/screen-space CSV; F7 tested 60/120/uncapped rendering; F3 displayed the measurements. In the recorded straight probe, Normal-mode screen-Y range fell **3.332 → 0.211 px at 120 FPS** and **6.465 → 0.218 px uncapped**. Rendered marker-centroid variation fell from three pixels to zero in the sampled frames.

## v0.4 - Racing Competitors

### v0.4.0 - Racing Competitors

I expanded Turbo Riot into a competitive race with **one human and six configurable AI opponents**. I made the AI drive through the same commands and kart physics as the player, rather than moving opponents along a path by teleporting or rewriting transforms.

- I added AIInput providers producing throttle, brake, steering and drift commands for the existing controller.
- I cached a racing line from the actual circuit, with local pursuit, curvature-based speed planning and braking.
- I added Casual, Standard and Challenging decision profiles, traffic awareness, passing targets and recovery. Difficulty changed decisions, not the physical capabilities of a character or kart; no rubber-banding was introduced.
- I added independent CompetitorState/RaceSession records for checkpoint cursors, travel, safe recovery, timers, ranking, finish order and DNF.
- I created a staggered grid, live positions, per-racer results and a policy for remaining racers to finish or time out.
- I added AI telemetry, path/target visualization, F8 selection, AI-only validation and one/seven-kart performance tools.

I kept drifting, boosts, terrain penalties, ramps and recovery shared between drivers. RaceManager's session interface continued to represent the local player so I could retain the existing HUD and tests without a second race model.

## v0.5 - Power-Up Mayhem

### v0.5.0 - Power-Up Mayhem

I added direct interactions between competitors through a shared item system, while retaining the existing race rules, AI architecture and driving mechanics.

- I added mass-based kart-to-kart momentum exchange, resolving each contact pair once and preserving tangential motion instead of treating every kart as a static wall.
- I changed speed pads to apply one initial arrow-aligned impulse plus temporary boost benefits, retaining immediate steering, braking and drift control.
- I added shared one-slot inventories, weighted ItemDefinition/catalog resources and press-once activation through existing player/AI commands.
- I added **Mushroom (5A)** speed boosts, bounded-turn **Red Shell (5B)** homing with forward fallback, **Green Shell (5C)** swept/ricocheting projectiles and **Banana (5D)** ground traps. **5E remained reserved.**
- I added original reusable item models, SVG icons, floating question-mark loot boxes, pickup feedback, respawning and bounded active projectile/effect counts.
- I placed exactly three rows of four loot boxes on the reference circuit through reusable row resources, with AI collection/use going through the same inventory system.
- I added owner grace, hit protection, lifetimes and reset cleanup so items did not create infinite actors, duplicate rewards or stale effects across restarts.

### v0.5.1 - Power-Up Balancing & Feedback

I refined item reactions, boost feedback and mushroom behaviour off-road.

- Mushroom boosts temporarily neutralized sand/grass acceleration, speed-cap and reduced-grip penalties through the shared boost/surface systems. Surface detection/name remained live, and terrain behaviour returned smoothly at expiry. Pads and mini-turbos did not inherit mushroom immunity.
- I replaced minor hit penalties with a reusable physical spin/recovery state shared by human and AI. Shells performed one 360-degree spin over about **1.35 seconds**; the initial banana reaction used 540 degrees over about **1.65 seconds**. Momentum dropped substantially without being arbitrarily zeroed, and control returned gradually.
- I added configurable duration/rotation/penalties, whole-reaction overlap protection and cleanup on recovery, restart and finishing.
- I added lightweight radial screen-edge streaks for mushroom/pad activation, with a burst, subtle sustained feedback and fade-out, without camera shake or vertical bobbing.

## v0.6 - Playable Alpha and Testing Grounds

### v0.6.0 - Playable Alpha

I brought the driving, race, AI and item systems together into a cohesive application that I could launch and navigate without entering a raw authoring scene.

- I made `scenes/app.tscn` the application entry, with Main Menu, Quick Race, Time Trial, Settings, Credits and Exit. The original main race scene remained available for authoring/tests.
- I added validated race setup: 0-6 AI opponents, three difficulties, 1-20 laps, keyboard/any-controller/assigned-controller selection and independent Quick Race/Time Trial preferences.
- I integrated loading, READY/countdown, race completion, results, fresh-scene restart and return-to-menu cleanup. Time Trial excluded competitive items while preserving driving boosts/pads.
- I added a pause menu freezing kart/AI physics, race/countdown, items, respawns, boosts and spin timers while keeping UI responsive. Focus loss or selected-controller disconnect paused safely. Resume guarded against accidental use of a held item button.
- I added persistent display/audio settings through one ConfigFile system: fullscreen/window size, VSync, UI scale, independent Master/Music/Effects volume and mute, live preview and cancel/apply behaviour.
- I added an AudioDirector, bounded UI/race voice pools, engine/drift loops and synthesized menu/race/item/lap/finish feedback. Dedicated music assets and centralized playback followed in v0.7.0.
- I added responsive focus/navigation and results scrolling across keyboard, mouse and controller input.

### v0.6.1 - Circuit Selection & First Testing Grounds

I expanded circuit development from shared selection/loading and two greybox layouts into a broader authoring workflow. This period included collision and performance fixes, Blender integration, environmental reconstruction and successive City Square corrections.

#### Initial circuit selection and two beta circuits

I added reusable circuit definitions and registration, selection, circuit-aware loading, checkpoints, AI routes, item placement, recovery and minimaps. I retained the reference circuit and introduced **Figure-8 and Yoshi DS as two beta test circuits without finished environments**. I used a grade-separated Figure-8 crossing with conservative approach slopes.

I derived the circuits from coordinate/elevation data and saved centreline resources. I kept road geometry, visual kerbs and physical barriers separate, and retained internal identifiers as the display names evolved.

#### Figure-8 upper-road collision correction

While testing Figure-8, I found that driving across the upper road could stop the kart as though a barrier lay underneath. I reproduced the problem: the sharp box underside caught internal edges of inclined asphalt triangles, producing an opposing wall contact alongside floor contact. I retained the road and handling and replaced the underside with a compound native hull: an upper box plus two rounded road-contact spheres. I checked ground contact, jumps, spins and momentum contacts against the change.

#### Racing FPS-drop correction

During racing tests, I measured roughly **7-15 FPS on Yoshi**, compared with 40-55 on the reference circuit, with debug overlays off. Profiling identified expensive concave flat-road motion queries and a minimap that redrew the full **8,927-point** baked route every rendered frame.

I replaced flat, unbanked road collision with matching shallow convex sections while retaining triangle collision for elevated or banked roads. I sampled the minimap at about two-metre intervals (**596 Yoshi points**), cached its static projection/drawing and separated live markers. I preserved the layout, scenery, driving constants and AI difficulty. A controlled native 720p sample improved Yoshi from **10.5 to 77.4 FPS** and the reference circuit from **48.4 to 116.9 FPS**. These results were specific to the measured hardware and conditions.

#### Blender authoring and imported-track debugging

I chose to build **complete tracks and scenery in Blender, with gameplay markers and routes in Godot**. I planned for bridges, tunnels and jumps, targeting 60 FPS at 1080p on my PC. I worked on source/export separation, reusable native wrappers, collision/surface binding and circuit-specific safety, so each new circuit would not require changes to core gameplay.

While building Bikini Bottom, I encountered unexpected imported geometry and curve-generated roads that appeared only as empty nodes because their GLB exports contained no mesh primitive. I worked through editable centrelines and derived road ribbons, Geometry Nodes width changes, face orientation, and the distinction between material slots and physical collision. I exported a corrected evaluated-road GLB without overwriting the editable Blender master.

I traced unexplained underwater resets to valid road sections extending beyond the kart's inherited recovery bounds and below its old fall threshold. I configured circuit-specific bounds and safe positions, including the later test_v2 wiring. I kept this driving sandbox separate from the remaining work on a complete race-ready circuit package.

#### Circuit 8: first environment, reconstruction and stadium

I first assembled bridge structure, stands, verges and flags around Circuit 8. During review, I found that the road and architecture needed structural work rather than more props. I archived the earlier assembly before reconstructing the road and building the stadium.

- I reconstructed spline continuity and crossing approaches while preserving the recognizable horizontal figure-eight and 35 unique horizontal stations. The new upper crossing reached approximately **Y=8.04 m**, over the lower road at **Y=0.04 m**, with longer, gentler approaches. A separate road-study scene was preserved.
- I added a continuous structural bridge deck, blue girders, concrete piers/footings, abutments, grass banks and retaining elements. Sampled driving headroom was **6.738 m**.
- I built **15 curved grandstand module instances**, each with nine rising terraces, seats, stairs, supporting structure, partial canopy and signage. Reused garage/control/gantry modules and six floodlight masts established the pit and stadium setting.
- I added rails, catch fencing, perimeter architecture, service details, planted areas and a small batched crowd treatment. Models and placement assemblies remained editable Blender/GLB/native assets, not runtime-generated scenery scattered from gameplay code.
- Once I was satisfied with the reconstructed environment and artistic direction, I limited the final pass to adding the official logo to both gantry faces with correct aspect/alpha and two functional speed pads. Road, handling and race systems remained preserved.

#### Yoshi / Serpent Coast environmental completion

I placed the existing long circuit on an authored coastal island with a sand rim, cliff sides and animated sea. I added **21 broadleaf trees, 12 flowerbed instances, two short arched garden tunnels, two paddock houses, a race-control tower, two start-area stands and a pedestrian square/walkway**. The 14 m tunnels had broad openings with at least **9.768 m** sampled headroom. I used warm plaster, teal roofs and original coastal signage to establish its identity while preserving the racing geometry.

#### Banana direction correction

I found the banana penalty too severe because it could leave the kart facing the wrong way. I changed the reaction from 540 to **360 degrees**, retaining the 1.65-second disruption and meaningful slowdown while returning the kart to its original heading after a full turn. I made this correction within v0.6.1.

#### Visual circuit gallery and naming

I replaced the text-heavy circuit selector with reusable visual cards, normalized/cached outlines generated from actual centrelines, clear selection and separate launch actions. I retained mouse, keyboard and controller navigation, focus and return-from-race selection. I introduced **Desert Run**, **Circuit 8**, **Legend Park**, **Serpent Coast**, **Riot Arena** and provisional **Sunhaven Square**, later renamed **City Square**, without changing internal IDs, geometry or scene references.

#### City Square: initial construction

I built City Square as a roughly **1.16 km** coastal urban circuit through **Avenue → Fountain → City Streets → Docks → Gardens**. I reused the reserved `delfino_square_ds` identifier and made it the fourth playable gallery circuit.

I laid out a broad avenue climbing to a fountain plaza. I made both stair streets drivable, with shared entry/exit stations and the same **5.4 m height change**: a larger left flight and three smaller right flights, intended to take comparable time. I continued the route over open timber docks above water and through accessible garden grass. I integrated both streets and fountain approaches through branch-aware progression, checkpoints, AI route choice and recovery.

I created six reusable house masters, including a corner module, for townhouses, narrow/wide houses, merchant and harbour variants. I used **206 instances** in the first construction and adjusted the layout and instance count during the following correction passes.

#### City Square: feedback, structural and architectural corrections

- **Access and width:** I removed obstructing avenue-end placements/curbs, widened city streets/stairs **10 → 20 m**, retained 22 m avenue/plaza approaches, and joined house fronts into continuous terraces. The first feedback pass left 135 instances while preserving the six approved house models.
- **Start-line teleport:** I removed coincident road-cap collision that reproduced approximately **4.4 m lateral displacement**. I corrected the paving joins rather than hiding the solver movement with camera smoothing.
- **Checkpoints/runoff:** I moved the final avenue gate before the fork and broadened legal corridor/checkpoint coverage, including connected garden grass, without dropping order/direction validation.
- **Editor crash:** I hardened deferred/idempotent tool initialization and rebuild scheduling. Native opening checks passed after these changes, although I did not conclusively identify the cause of the original intermittent signal-11 crash.
- **Race/camera launch glitch:** I corrected a saved **+67.18084 m X translation** on the Ground environment instance. The moved environment/collision had left the unchanged route/grid unsupported and obstructed the camera. Only the misplaced transform needed correction.
- **Annotated structure pass:** I widened docks **13 → 19.5 m**, removed the harbour island/marked rear houses, extended continuous architecture and straightened stair footprints over continuous inclined support. All original horizontal route points/handles remained unchanged. Open dock edges retained genuine water/fall hazards.
- **Roof/volume pass:** I corrected the six shared house roofs and twelve connector groups with closed shells, gables and seated eaves; preserved facade geometry/UVs. Local setbacks widened the garden/avenue entrance, avoiding a redesign of the whole town.
- **Final local transitions:** I closed avenue/fountain frontage gaps, replaced malformed garden infills and created an **18 m paved entrance apron**. Eleven reused house instances brought the final count to **128**; 115 prior placements were retained and two existing houses were relocated. Approved masters and the rest of the circuit stayed preserved.

After the last transition fixes, I obtained **1,683 passing checks**, completed the locality and roof checks, and ran a native lap without recovery or camera obstruction. All seven racers completed a three-lap item race without DNF. I kept traffic consistency, final balancing and broader device testing as separate validation work.

#### Legend Park, Anemone Rift and circuit-development direction

I developed Legend Park as a compact Blender/imported circuit prototype with a carnival and amusement-park direction, including attractions, castles and colourful scenery. I also developed the underwater prototype stored under the Bikini Bottom paths, giving it the working title **Anemone Rift**. I worked on five environmental sectors, road geometry and elevations, seabed/blockout, Godot integration and full-lap driving tests, with coral and colourful underwater architecture defining its direction.

I kept these tracks as authoring and driving prototypes outside the selectable gallery while I worked on their integration. Collision/recovery tests helped validate the sandboxes, but I still needed to complete their race packages. I retained the existing internal paths so the working-title change did not break Blender sources or Godot references.

I moved towards editable, reusable authored assets and scene assembly, separating environmental art from racing logic. I then paused major circuit expansion to focus on completing the overall game and cup experience.

### v0.6.2 - Classic Grand Prix Validation

I revised the roadmap to **validate the four Classic circuits and a complete Classic Grand Prix before introducing four additional circuits**. I prioritized reliable championship progression, race results, points/standings, AI, checkpoints, items and transitions, postponing the Deluxe expansion to v0.8.

I had not yet completed the championship controller or end-to-end Classic cup validation. Quick Race and Time Trial remained the available modes; the event-lineup system described under v0.7.2 provided groundwork for the championship. I still needed to confirm the final Classic lineup. On **2026-11-30**, I prioritized **Grand Prix development and moved multiplayer after it**.

## v0.7 - Game Identity

I focused this phase on giving Turbo Riot a coherent identity through music, menu presentation, an editable asset pipeline, recognizable kart silhouettes, centralized racer identities and a player-facing race interface.

### v0.7.0 - Menu and Music System Update

I replaced application-owned placeholder music with a persistent **MusicManager Autoload** using the existing menu, ordinary-race and final-lap WAV assets. I kept menu navigation from restarting the theme and removed the need for scene-specific music players.

- Menu/configuration/READY used the menu theme; GO selected ordinary racing music; validated local final-lap progression selected final-lap music once. A one-lap race selected the final theme at GO.
- Pause suspended the actual race decoder, played menu music and resumed the same decoder/position. Finishing, restart and returning to the main menu reset or retained the appropriate transport state.
- Existing Master/Music/Effects settings remained authoritative. The AudioDirector retained engine, drift and event cues; no second save/audio-settings system was added.
- Optional circuit music metadata used global fallbacks. Race and lap logic stayed authoritative; AI progression could not change the local player's theme.

I used the official Turbo Riot logo and an energetic colour palette to make the circuit and menu presentation more consistent.

#### Initial identity asset pipeline: Rivet and Vandal

I established reusable asset-production and integration foundations for Rivet and Vandal, keeping driver identity separate from gameplay code:

- I created editable `character_template.blend` and `kart_template.blend`, plus separate Rivet/Vandal masters and explicit GLB exports.
- I standardized a 20-bone humanoid A-pose rig, metre scale/orientation, seating and attachment conventions, and the four initial clips **Standing_Idle, Driving_Idle, Driving_Left, Driving_Right**.
- I standardized wheel locations/steering and spin pivots, driver/hand/foot/exhaust targets and collision-envelope references. Documented export/import validation and replacement procedures.
- I added RosterAsset/RacerVisualProfile resources, compatibility diagnostics and a preview workshop with orbit/views, seated/standing inspection and pivot exercise.
- I integrated imported character/kart geometry through a generic RacerPresentation adapter for human and AI. Existing lean, dust, exhaust and interpolated chase presentation remained separate from physics.
- I consolidated runtime meshes: Rivet **48 objects → one**, Vandal **28 → six**, while retaining editable masters and independent moving parts. A matched seven-racer sample measured **200.88 → 170.57 FPS**, recording the integration cost rather than claiming no performance change.

I used Rivet's stylized prototype for the initial integration while leaving final character artwork for later. Steering used shared animated poses rather than universal hand IK. I designed the integration so that I could replace or add compatible characters and karts through imports and data/configuration without changing core controllers.

### v0.7.1 - Character Selection & AI Roster System

I produced the initial six-kart set, establishing the vehicle designs and shared interfaces used by the later selection and AI identity system.

| Racer identity | Signature kart | Design established |
| --- | --- | --- |
| Rivet | Vandal | Purple tubular/aggressive chassis, exposed wheels and compact cockpit. |
| Comet | Stardust | Light-blue teardrop/comet design, swept fins and futuristic lights. |
| Dash | Grand Prix | Dark-blue vintage torpedo/open-wheel design, cream stripe, oval grille and side exhaust. |
| Echo | Deep Sea | Dark-green submarine hull, framed portholes, observation cockpit, anglerfish lamp, fins and rear propeller. |
| Volt | Spark | Yellow electric design with squared/chamfered bodywork, visible power cells and cyan indicators. |
| Blaze | Wildfire | Red angular arrowhead/flame design with fins/inlays and aggressive exhaust. |

I gave every kart an editable Blender source, explicit GLB export, reusable wrapper/configuration and shared chassis/driver interfaces. I used neutral vertex colours and separate tint/emissive/window surfaces to reduce batching cost without tying identity to gameplay. I kept front-wheel steering, tyre spin and attachment markers independently inspectable.

I built a collection workshop to compare the six karts under consistent lighting, with individual views, seated/empty inspection, steering/pivot exercise and Deep Sea's optional propeller. The five additional models used roughly **2,624-7,020 triangles**, with three/four materials and six/seven render objects. My full suite reached **2,765 passing checks**, including **384 collection checks**, and the wheel/body-clearance audit covered 40 cases.

I kept the karts mechanically equivalent: no character-specific statistics, free character/kart combinations or identity-based AI difficulty. I left final character models for later. **Deep Sea was the kart I produced for Echo, rather than the former Capsule concept.**

### v0.7.2 - Character selection and AI identity implementation

I turned the visual roster into a centralized cast of eight competitors and added player selection, persistent choices and unique AI lineups.

| Character ID | Display name | Fixed kart | Primary colour |
| --- | --- | --- | --- |
| `rivet` | Rivet | Vandal | Purple `#7836B7` |
| `comet` | Comet | Stardust | Light blue `#6ADCF2` |
| `dash` | Dash | Grand Prix | Dark blue `#193D85` |
| `echo` | Echo | Deep Sea | Dark green `#174C35` |
| `volt` | Volt | Spark | Yellow `#FFCF00` |
| `blaze` | Blaze | Wildfire | Red `#D91F32` |
| `kat` | Kat | Alleycat | Pink `#F28ACB` |
| `baron` | The Baron | Sovereign | Black `#25252A` |

- I added **Choose Racer** with all eight cards on one 4×2 page: kart preview, name/kart, colour strip, clear focus/selection and distinct Confirm/Back actions.
- I persisted the confirmed character through existing `settings.cfg`, safely defaulting missing/invalid IDs to Rivet. Selection survived app restart, menu returns and display-setting changes without a second save system.
- I registered centralized identity resources and assigned the same identity/visual profile fields to human and AI participants. HUD, world labels, results and minimap colours used those identities.
- I drew AI identities randomly **without replacement**, excluded the player, retained the six-AI maximum and removed legacy fixed slot names/colours. A seven-racer event used seven different identities from the eight-character pool.
- I added copied **RacerEvent** lineup snapshots: new standalone events drew a field, restart kept it, and a future championship could reuse it across circuits. Actual cup sequencing/points/standings remained separate work.
- I kept one shared kart controller and AI implementation; no identity-specific handling or performance was added.

I initially integrated six finished kart assets and a consistent temporary fallback for the two remaining vehicles. My suite passed **3,165 checks**, including **592 selection assertions**, and all seven racers completed three-lap item races on each of the four playable circuits without DNF.

#### Completing the two remaining karts: Alleycat and Sovereign

I then produced **Alleycat for Kat** and **Sovereign for The Baron** through the existing data-driven interfaces:

- Alleycat: compact pink/magenta body, rounded arches, swept rear quarters, eye lights and actual recessed claw grooves; **4,348 triangles / three materials**.
- Sovereign: broad black satin coachwork, gold grille/trim/exhaust and original diamond crest; **6,264 triangles / four materials**, with distinct metallic gold and satin-black finishes.
- Front arches followed steering without spinning with the tyre axle; the original six kart assets and character rig were preserved.
- I replaced only the existing Kat/Baron asset references, updated their previews and expanded the workshop to all eight karts. No selection/AI/gameplay rewrite was needed.

I now had **all eight kart models**. I deferred further character modelling to v0.8, keeping the Rivet prototype driver across the eight identities. My suite reached **3,523 checks**, with **480 eight-kart contract checks**, **262 preservation/material checks** and a **56-case steering-clearance audit**.

### v0.7.3 - Race Interface

I redesigned the testing-oriented racing interface into a player-facing arcade HUD while retaining the development tools and existing gameplay-state interfaces.

**Player HUD.** I placed a square item inventory in the top left. I placed a large position number with a smaller ordinal suffix in the bottom left, using a green-to-red 1st-8th palette without increasing the racer count. The top right displayed monospaced **mm:ss.XXX** official race time and actual configured lap progress, freezing at the official finish time. The minimap remained bottom right; the centre stayed clear apart from the existing countdown/results flow.

**Inventory roulette.** I kept reward selection in the existing inventory system. Successful local pickup still chose and owned one reward through the existing system. A reusable ItemSlot showed about **1.2 s rapid cycling + 0.7 s deceleration + 0.1 s reveal**, followed by a short flash. The inventory's two-second reveal gate blocked premature use without rerolling or duplicating ownership. Pause froze it; loss, recovery, restart, finishing and race disposal cancelled obsolete presentation. Holding the item button through the reveal required release and a fresh press. AI item-use delay remained zero.

**Minimap and overlays.** I cached and projected actual circuit/branch snapshots with preserved proportions. Markers used interpolated world positions and centralized roster colours, not lap percentage or AI slot colours. The player marker was about **1.67×** the AI radius, strongly outlined and drawn last, including for dark colours. Circuit 8's upper road used a clearance band; exact overlapping marker heights remained ambiguous in top-down projection. **F2** toggled testing telemetry; **F3** independently retained the existing debug overlay, checkpoints and F4/F6/F7/F8 diagnostics. Player HUD was the default, with both development layers off.

**Main menu.** I kept the official logo at the top left, arranged the six existing entries as a left-aligned list and used one shared 3D viewport to show an actual driver-free kart on the right. Cached resources, one visible vehicle, consistent framing/lighting and short transitions avoided six permanent preview worlds. Decorative selection never changed the saved racer or restarted music.

| Existing menu action | Decorative showcase |
| --- | --- |
| Quick Race | Vandal |
| Time Trial | Stardust |
| Choose Racer | Grand Prix |
| Settings | Deep Sea |
| Credits | Spark |
| Exit Game | Wildfire |

I derived the bottom-right **v0.7.3 - Race Interface** label from project configuration. Development metadata remained `0.7.3-dev`, with Windows `0.7.3.0`. I checked layouts at 1080p, 960×540, 4:3 and the existing UI scales. Physical-controller, fullscreen and exported-device testing remained to be completed.

My cumulative suite passed **3,985 checks**, including **462 interface checks**, alongside **2,140 real-time music/mixer checks** and Blender preservation audits of **114/0 and 115/0**. I captured fifteen native views of the menu, HUD layers, roulette and four circuits. Sequential seven-racer 1080p samples averaged **171.1 FPS with the player HUD**, **150.9 with testing telemetry** and **138.3 with testing and debug enabled** on my test laptop. These measurements did not establish performance across other hardware.

### v0.7.4 - Sound of Speed

I replaced the local kart's placeholder engine and drift feedback with the seven recordings already prepared for the game. I kept the existing music, item cues and driving mechanics intact.

- I looped **Engine 5** continuously while the kart was active. I combined actual horizontal speed, throttle and measured acceleration with conservative pitch changes and smooth gain transitions. Accepted boosts briefly accented the engine, then returned it to cruising playback without restarting the recording.
- I used the authoritative drift state to trigger **drift ignition once**, start one sliding loop and fade friction after an unsuccessful drift. Small steering fluctuations could not repeatedly trigger the entry sound.
- I used all **three Spark recordings**, avoiding immediate repeats and varying pitch/gain slightly. Cadence progressed through **400, 250, 180 and 140 ms** using the existing charge thresholds. A fixed two-voice pool bounded overlap, and drifting ending cancelled spark playback immediately.
- I tied the exit burst to an **accepted mini-turbo activation**, including repeated accepted activations of the same boost source. Aborted, airborne and interrupted drifts did not receive a successful-release sound. The sound system never granted or balanced boosts.
- I separated presentation into a reusable KartAudio component and recording/tuning profile, owned by the existing AudioDirector. This kept kart identity and movement independent of sound selection and reused the Effects volume settings.

The continuous recordings needed loop boundaries inside their original samples. I selected matching stereo sample boundaries and applied them to local playback-resource copies; the WAV files and their imported PCM stayed unchanged. I also preserved each loop's decoder position through pause/resume instead of restarting it. Recovery cleared transient feedback, and race finish, restart and returning to the menu cleaned up obsolete playback.

My cumulative suite passed **4,455 checks**, including **470 audio and preservation checks**. Real kart simulations exercised charged releases, interrupted and airborne drifts, rapid entries and recovery. A real-time mixer probe passed **59 checks** covering decoded PCM, loop crossings, decoder continuity, pause, volume controls and sampled mix headroom alongside racing music. Final headphone/speaker balance, perceived loop quality and exported-device listening remain pending. This is an unreleased development patch, not a release acceptance.

#### Item box collection and roulette feedback

I continued v0.7.4 by integrating the three prepared item recordings. A successful local collection played a crystalline break at the box's world position. I added the collecting kart's identity to the pickup notification so the six computer-controlled opponents could not trigger my local reward sequence.

I synchronized scrolling audio with the actual item icons displayed by the existing ItemSlot. I tuned only the visual scrolling phases to **90, 150 and 300 ms**; I kept reward selection, the two-second use gate and the final image at 1.9 seconds unchanged. Each displayed scrolling change played one subtly varied tick through a single reusable voice. Skipped rendering frames did not produce a backlog of sounds.

The existing final reveal displayed the predetermined item before playing one musical confirmation. I distinguished cancellation from a naturally completed reveal so recovery, race completion or clearing an inventory could not create a false success sound. Pause preserved playback and reveal timing; restart and menu return stopped obsolete audio. I reused the Effects settings and preserved the engine, drift and music implementation.

My full suite passed **4,906 checks**, including **451 item-audio and preservation checks**, and a native mixer/visual probe passed **14 checks** with the full seven-racer field. I captured the pickup, scrolling and final reward states. Subjective mix quality and exported-device listening remain pending; the patch remains in development.

I then adjusted the box break and drift ignition after finding both too faint and slightly late in play. I raised each by **3 dB** and started playback about **15 ms into the break** and **9 ms into ignition**, skipping the quiet lead-ins near low-amplitude stereo crossings. I kept the original recordings and successful-action triggers intact, with no predictive pickup/drift sounds. Final listening balance remained pending within v0.7.4.

#### Consolidated racing and power-up audio

I completed the remaining current-game audio integration while preserving the validated engine, drift, item-box and music work. I added adaptive kart and wall impacts using actual closing/approach speeds, short normal contacts, heavier lower-pitched wall contacts and cooldowns that prevented resting contacts from repeatedly playing at full volume.

I connected one complete supplied cartoon vocal to genuine human spin entry, keeping opponent spins silent on that channel. Recovery played after the kart actually reappeared; falling, initial grid placement and restarting could not trigger it. Recovery cleared obsolete local reactions and drifting without restarting the engine or valid shell loops.

I added spatial red/green shell launches, a subtle continuous flying loop and dedicated accepted racer impacts. I limited flight to three nearby shells and retained each selected shell's transport until it ended, left range or lost a voice to a more relevant shell. Expiration and removal stopped its sound immediately. I used separate banana deployment/slip recordings and played mushroom audio only after successful consumption. Rejected uses and immune/spent hits remained silent.

I kept the sound mix bounded: four protected local voices, four spatial event voices and three flight voices, with quieter nearby opponent sounds and no seven-engine stack. I added only observer notifications to the existing item, contact and recovery paths; their rules, calculations and timing stayed intact. I kept the extra Super Mushroom recording reserved for a future item and preserved the existing speed-pad cue.

My full suite passed **5,376 checks**, including **470 consolidated audio and preservation checks**. A native mixer probe passed **42 checks** while the existing item-box, engine/drift and music probes also passed. I audited all **27 recordings**, with 19 current SFX and three music tracks in use; the remaining files stayed reserved or unused. Subjective mix/vocal quality, exported-device listening and target-PC full-grid testing remain pending before acceptance of v0.7.4.

#### Wall impact timing and incoming red shells

During manual testing I found wall impacts audibly late and shell flight too faint, especially when a red shell was hunting the player. I reproduced an audio-priority path that could suppress a wall contact behind an existing shell or banana impact tail. I gave collisions a separate protected voice so both could begin at the right moment, while keeping cooldowns and quieter contact gain during item impacts. I skipped a short quiet lead-in in collision playback without changing the original recording or predicting contact.

I raised general shell flight and gave a red shell targeting the player priority over closer non-threatening shells. Its warning used stronger gain, gentler spatial attenuation, a longer audible range and a slight pitch distinction. I kept the three-flight-voice limit and each retained decoder; gameplay targeting, homing and item behaviour stayed unchanged.

My full suite passed **5,835 checks**. A real wall contact and its sound request shared the same physics frame; a native probe measured about **55 ms** to decoded collision audio and a much stronger pursuing-red signal at the controlled listening position. These checks did not certify physical-device latency or subjective warning balance, which remained pending within v0.7.4.

### v0.7.5 - Race Day

I began Race Day with a focused visual update to the home menu and credits. I integrated the two supplied backgrounds, keeping each artwork's appearance and proportions through centered cover cropping. The existing six menu actions, official logo, kart showcase and navigation stayed intact.

I connected the existing credit.txt content to the game, replacing the older placeholder page. Creation and Third-Party Software appeared simultaneously in two balanced, top-aligned columns. I preserved all supplied wording, including the complete software disclaimer, copyright and Blender acknowledgement. The longer software section received more width; controlled paragraph spacing kept the page readable without shrinking every entry or adding scrolling.

I verified all five supported window sizes and the three existing UI scales, including 4:3 and native fullscreen. I checked the actual rendered paragraph bounds and captured the menu at 1080p and credits at 1080p/720p. I also explicitly included the plain-text credits in export and verified the credits and artwork inside a packaged data file.

My full suite passed **6,775 checks**, with **943 native menu/layout checks**. This completed the scoped menu/credits implementation, not the entire Race Day patch. Broader patch work, artistic review and exported-device acceptance remained pending; I kept the development version at **0.7.5-dev**.

During further Race Day testing I still found the collision thump late. I moved the recording's playback start from 35.3 ms to **105 ms**, bringing its stronger impact body forward by another **69.7 ms**. I preserved the original recording, actual-contact trigger and collision handling. Automated playback checks passed; the perceived timing on the target audio device remained pending confirmation.


#### Startup cinematic

I added the prepared stadium cinematic as the first screen at launch. I converted the source movie to Godot's native Theora/Vorbis format, keeping its 1280x720 resolution, 24 frames per second, all 190 frames and stereo audio. I measured the finished asset at 7.93 seconds rather than assuming eight seconds. An older encoder produced corrupted later frames despite reaching the end normally; I replaced that conversion and verified the decoded frame count and actual in-game images before integration.

I kept the official logo independent of the movie. It stays invisible initially, then fades into the exact screen center during the final two seconds, with proportional sizing across windowed and fullscreen displays. Black letterboxing preserves the movie's composition. I kept the presentation free of extra labels, buttons and skip controls.

I used the player's finished signal for a short fade to black and menu reveal. I stopped and released the cinematic audio before starting the existing menu music. The same saved display and volume settings carry into the application; held input cannot accidentally launch a menu action during the transition. A session guard prevents replay on menu returns, and missing, incompatible or stalled video safely falls back to the menu.

I verified native playback, decoded audio, logo timing, windowed/fullscreen layout and the roughly 0.6-second handoff, alongside the existing menu, music and circuit regressions. The startup remains within 0.7.5-dev - Race Day. Target-device presentation review and full exported executable acceptance remain pending; this does not complete or release the broader patch.


#### Circuit introductions, synchronized start and continuing results

I replaced the normal READY confirmation with an automatic sporting-event introduction. After initializing the loaded field on the grid, I run a five-second circuit flyover with the prepared trumpet fanfare, return to the normal chase camera for two seconds, then play the supplied countdown as one continuous recording. The same race clock releases every driver and starts official timing at the fourth horn, three seconds into the countdown. START remains for one second while the horn finishes naturally.

I measured the recordings rather than relying on their descriptions: the fanfare is 4.83 seconds and the countdown 3.80 seconds, with horn attacks close to 0, 1, 2 and 3 seconds. I preserved those source files. I prepared a standard PCM runtime copy of the selection confirmation because its original extensible WAV header was unsupported, and kept that protected voice alive through loading.

I created editable camera/look-at paths for all four playable circuits and a shared grid fallback. Their metadata configures a reusable camera scene; roads, terrain, scenery and the validated chase-camera calculations stay unchanged.

I also transferred finished karts to the existing AI pursuit system using a separate conservative cruising profile. The same kart keeps its physical state and camera, while world-only collision, retired items and traffic filtering remove it from competition. Results remain visible over the moving circuit; unfinished opponents continue under the established classification rules. Official finish times, laps and positions stay locked. Restart restores original input ownership and retains the lineup.

This work remains within 0.7.5-dev - Race Day. Grand Prix points and progression are still planned rather than implemented. Automated/native checks and source preservation are recorded separately from target-device presentation review and developer acceptance.


#### Fixed Settings page and display safety

I replaced the scrolling settings form with one balanced page: video on the left, audio on the right and Back/Apply permanently visible. I kept the existing supported resolutions, continuous UI scale and VSync options. The page uses the existing viewport scaling and adapts spacing/type without adding another scaling system or a Controls section.

I kept Master, Music and Effects on their existing buses and save schema. Each volume previews immediately, with a percentage and independent mute button. Muting changes the icon/state and dims the slider without changing its stored value. Apply saves while staying on the page; Back asks before discarding unapplied edits and restores the saved audio only after confirmation.

I found no existing display-confirmation mechanism in the current application code, so I added the requested ten-second safety transaction. Mode/resolution changes preview first; Keep saves them, while Revert or timeout restores the working display. Failed writes do not replace the saved settings object. This stays within 0.7.5-dev - Race Day, with physical-controller and target-device acceptance still pending.


#### City Square contact and stationary item pickup

I reproduced the garden-to-avenue speed loss without braking or off-road handling: the old road collision could report a downward ceiling contact while the kart was resting on its asphalt floor, collapsing its forward motion. I tested back-face settings, mesh cleanup and alternative contact representations before changing the production circuit. I replaced only the local collision tessellation with a regular sampled surface, retaining the old collision outside accepted cells and preserving the visible road, buildings, route and kart settings. Cells whose center height could not match the original within 5 mm were left on the original collision. Low, medium and high human-command and AI driving regressions passed through the corrected transition.

For item boxes I found that overlap polling already existed and had no speed requirement. The failed case was a full inventory marking the kart as handled before any award. Emptying that inventory while remaining stationary could never retry. I moved the contact latch after successful pickup, keeping one award per contact, the five-second respawn, existing feedback and item selection. Real stationary human/AI overlap tests reproduced the failure before the change and passed afterward.

These corrections remain within 0.7.5-dev - Race Day, pending manual acceptance. They do not rebalance acceleration/friction or change other circuits.


#### Shell eligibility, spin input and menu safe areas

I kept red shells locked to the originally selected eligible racing opponent. A shot with no valid target, or one whose target disappears, finishes or leaves tracking range, now permanently switches to the existing green-shell movement and ricochet rules. It does not select another opponent. I adjusted finish cleanup so losing a target does not destroy the shell, while the existing owner-finish cleanup remains intact.

I blocked red/green shell input in the human input provider during the existing spin and control-recovery state. Rejected presses do not consume the item or create a projectile. Holding that press through recovery cannot fire automatically; releasing and pressing again restores normal activation. I left AI item decisions and inventory/cooldown rules unchanged.

I also tightened the home menu button stack: reference minimum heights decreased from 48 to 43, compact heights from 34 to 31 and gaps from 10 to 8 or 5 to 4. A responsive spacer provides lower-stripe clearance without moving or shrinking the logo or changing the right-side preview. The version now aligns with the content's left margin in the dark footer. I preserved button fonts, widths, colours, focus styles and navigation, and captured both layouts at 1280x720 and 1920x1080. These refinements remain within 0.7.5-dev - Race Day, pending developer acceptance.
