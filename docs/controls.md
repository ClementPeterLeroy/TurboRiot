# Controls

Applies to **v0.7.3-dev - Race Interface**, Unreleased and pending developer acceptance. F5 launches the application menu; direct F6 on the raw race scene retains legacy shortcuts for authoring/tests.

Quick Race / Time Trial → configuration → Choose Circuit → select a card → Start Race. Mouse click, arrow keys/Enter or D-pad/A select cards; Esc/B or Back returns to configuration with settings/selection preserved. Restart keeps the chosen circuit. The HUD minimap uses the selected circuit's geometry. See [Testing Grounds](testing-grounds.md).

| Action | Keyboard | Gamepad |
| --- | --- | --- |
| Accelerate | W / Up | Right trigger |
| Brake, then reverse | S / Down | Left trigger |
| Steer | A/D or Left/Right | Left stick X |
| Hold drift while steering | Left Shift | Left shoulder / LB |
| Use held item during racing | Space (new press) | B / right face button |
| Start race | Automatic flyover, settling and countdown | Automatic |
| Recover at latest valid checkpoint | R | Y / top face button |
| Restart entire race | F5 (in game window) | X / left face button |
| Toggle testing telemetry over the player HUD | F2 | Keyboard F2 |
| Toggle debug HUD and AI line/targets independently | F3 | Back / Select |
| Cycle AI telemetry selection | F8 | - |
| Pause / resume in gameplay | Esc | Start |
| Menu confirm / back | Enter or Space / Esc | A / B |
| Exit application | Main menu Exit Game / window close | Select Exit Game |

Steering and triggers accept analogue values with a 0.12 action deadzone. Race configuration supports keyboard + any pad, keyboard only, or one detected controller for driving. Menus remain available to keyboard/mouse/controllers. One human and up to six AI are supported. Gamepad bindings use Godot's standard mapped controller layout. Physical gamepad testing is still required for the developer's device.

Hold S while going forward to brake; keep holding after stopping to reverse. W brakes reverse movement before accelerating forward. If both pedals are held, the brake action takes priority. Releasing both pedals coasts to a stop. Steering requires motion and reverses naturally when backing up.

Start Race runs a three-second countdown. All racers remain locked until one shared GO. Complete the whole circuit forward, visiting all ordered gates, before crossing the finish. Three valid laps display your finishing position, competitor names/order/times, your lap/best times and Restart Race and Main Menu buttons in the application. Other AI can continue while this table updates. Finished/DNF karts no longer block racing traffic. Gates are invisible normally.

R clears velocity, restores the latest validated checkpoint's safe location/orientation and immediately resets the camera. It **preserves all race timing and checkpoint/lap progress**; the clock keeps running. Until the first numbered checkpoint, recovery uses the starting grid. Falling below the configured threshold also recovers. Sustained grounded wall contact under throttle with no steering/braking attempt triggers recovery after 5 seconds by default; this is not a universal stuck detector. A one-second cooldown prevents repeated resets.

F5/Pad X **restarts the whole field**: all grid poses, empty results, zero clocks, checkpoint/AI state reset and a fresh cinematic introduction and countdown. It works during countdown, racing and results. In the editor F5 runs the project; the restart binding applies to the focused game window. No READY confirmation is required. Results buttons can be clicked with the mouse or reached by keyboard/controller focus. The application provides Restart Race and Main Menu.

F2 (`testing_hud`) toggles the testing layer over the always-visible player HUD, including speed, estimated acceleration, inputs, handling and checkpoint information. F3 (`debug_hud`, also Pad Back) independently toggles the existing debug layer. Both overlays start disabled. F3 shows checkpoint planes plus floor contact, coordinates, FPS, normalized inputs and expected checkpoint in a separate debug panel. Speed uses actual horizontal velocity in km/h; direction is FORWARD, REVERSE or STOPPED based on longitudinal movement. Esc/Pad Start pauses in the application; direct raw-scene fixtures retain their earlier exit action. No timings or records are saved between runs.

Drift requires ground contact, forward speed at least 8.5 m/s and steering magnitude at least 0.3 by default. Keep holding Shift/LB and countersteer freely. Charge accumulates only with sufficient steering and actual lateral slip (at least 0.65 m/s); holding the button on a straight does not earn a turbo. Levels arrive at 1.0/2.0/3.5 seconds of valid activity. Release while that activity remains valid to boost. Air, low speed, severe wall impact, recovery and restart cancel charge. Blue/gold/purple smoke and the charge gauge indicate tiers.

The cyan arrow pads give one arrow-aligned impulse per grounded entry, including reverse entry, plus temporary acceleration/speed bonuses. Steering, braking and drifting remain available immediately; there is no yaw or direction lock. Exit/re-enter after cooldown to reuse one; standing on a pad cannot repeatedly trigger it. The optional amber ramp is outside the long left straight, reached through sand near 56% lap fraction. Approach along its incline at speed; no jump button is needed. Air steering has 20% yaw authority and cannot redirect/add horizontal momentum. Required checkpoints include legal sand/grass runoff within their route corridor. Follow the ordered circuit; skipping route sections still invalidates progress.

F3 also shows surface, grounded/airborne state, drift/charge level, boost source and remaining duration. Sand and grass restore to asphalt handling gradually on return. R/restart clear drift charge, active boosts and launch state; recovery also handles extreme body tilt and independent world safety bounds.

## Presentation A/B diagnostics - pending acceptance

Focus the game window. F3 displays the debug panel; F4 cycles **A Normal**, **B Static visuals**, **C Fixed camera orientation** and **D Minimal rendering**. F6 toggles optional per-frame CSV capture (path printed in Godot Output). F7 cycles 60/120/uncapped rendering and disables VSync temporarily; physics stays at 60 Hz. Restart restores the normal render settings and mode A. These controls do not change driving physics or race progress.

Use a straight at about 80 km/h; C freezes world camera orientation and D omits camera obstruction response, so they are diagnostic views. Return to A for acceptance. Compare with recording off as well. See [the investigation and exact procedure](presentation-investigation.md).

RaceManager in `main.tscn` configures opponents, difficulty and race limits before launch. F3 includes selected AI target/actual speed, steering/braking, drift, recovery and lap/gate; F8 changes telemetry selection only. An idle player can DNF after the configurable finish grace/overall timeout. See [multi-kart instructions](racing-competitors.md).

## Items

Drive through a floating question-mark box while your single inventory slot is empty. Full inventory leaves the box available. Press Space / Pad B once to use; release before another use. Race start is automatic; Space/Pad B remains the item-use action. Mushroom boosts for 1.8 seconds and ignores sand/grass acceleration, speed and grip penalties without changing the displayed terrain. Red shells seek an eligible opponent ahead with bounded turning and otherwise fly straight; green shells fly straight and ricochet up to four times. Shell hits cause a physical 360° / 1.35-second spin. Bananas drop behind, settle and cause a 540° / 1.65-second spin. Shell owner grace is 0.6 seconds; banana grace is 1 second. Owners can subsequently hit their own returning items. 5E is excluded.

A local pickup reveals its already-owned reward through approximately two seconds of icon roulette before use is allowed. Pause freezes the reveal; release and press again after it ends if the use button was held. AI timing is unchanged. Boxes respawn after 5 seconds. Boosts never add their multipliers; pads/mushrooms retain the stronger cap and longer timer under the default policy, while weaker mini-turbos are ignored. Mushroom immunity has its own timer and fades back to normal terrain behavior; pads/mini-turbos retain normal terrain penalties. Mushroom and pad activations produce radial edge speed lines with a brief burst and smooth fade.

During a spin, forward momentum falls significantly and steering/acceleration are temporarily impaired, then return over 0.35 seconds. The body really rotates through a full turn; banana no longer leaves the kart facing backwards. The Testing HUD shows SPIN-OUT / RECOVERING CONTROL. Overlapping hits cannot extend an active reaction; a short post-recovery guard remains. R clears held item and temporary effects; F5/Return to Ready clears every inventory, projectile, trap, effect and box timer. Full procedures: [Power-Up Mayhem](power-up-mayhem.md) and [balancing correction](power-up-balancing.md).

## Application menus, pause and settings

Quick Race configures 0-6 AI, difficulty, 1-20 laps (default 3) and driving assignment. Time Trial uses one human, no loot or competitive items. UI A/B bindings are explicitly provided; arrows/D-pad/left stick navigate, Enter/Space/A confirms, Esc/B backs out. On results, use Up from Restart to focus/scroll details; Right/Accept returns to action buttons.

Pause freezes the whole gameplay subtree: race/countdown, kart/AI, projectiles, respawns, boosts and spins. Resume requires release before a held item button can activate. Pause Settings Back returns to pause. F5/X and Restart use a fresh race scene; Main Menu disposes it. Focus loss and assigned-controller disconnect pause safely; no automatic resume on refocus.

Settings Apply persists display/VSync/UI scale and independent Master/Music/Effects volume/mutes in user://settings.cfg. Audio sliders preview live; Back cancels unsaved changes. Fullscreen uses the monitor mode; selected resolution applies to windowed mode. See [Playable Alpha](playable-alpha.md) for validation and device limitations.
