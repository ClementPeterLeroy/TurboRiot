# v0.7.4 - Sound of Speed: consolidated audio

Runtime **0.7.4-dev**, Windows **0.7.4.0**, title **Sound of Speed**. Unreleased pending developer acceptance. This is the current overview; [engine/drift](sound-of-speed.md) and [item-box audio](item-box-audio.md) retain their detailed implementation and dated measurements.

Current [wall/threat correction](wall-threat-audio.md) separates immediate contact from item-hit tails and makes incoming red shells prominent. The validation table below retains the initial consolidated-delivery results; latest correction results are in that guide.

## Complete asset audit

The audit covers every WAV/OGG/MP3/FLAC under the project outside engine caches/version-control internals. It found **27 recordings**: **19 active SFX**, three active music tracks, three reserved SFX and two unused alternate music tracks. Filenames, format, duration, task-start SHA-256 and event/validation mapping are in the [machine-readable inventory](../artifacts/v074_wall_threat_inventory.json). No source recording was generated, edited or replaced. `banana_drop.wav` was supplied during implementation and is included in preservation checks.

| Actual file | Format / duration | Event or reserved role |
| --- | --- | --- |
| `resources/sfx/banana_hit.wav` | 44.1 kHz, 2 ch, 16 bit / 1.016 s | Accepted banana racer hit |
| `resources/sfx/drift_exit_brust.wav` | 44.1 kHz, 2 ch, 16 bit / 0.415 s | Accepted mini-turbo release only |
| `resources/sfx/drift_ignition.wav` | 44.1 kHz, 2 ch, 16 bit / 0.224 s | One valid drift-entry cue; +3 dB/onset tuning preserved |
| `resources/sfx/Engine 5.wav` | 48 kHz, 2 ch, 16 bit / 10.0 s | Local continuous speed/acceleration engine |
| `resources/sfx/item_box_break.wav` | 44.1 kHz, 2 ch, 16 bit / 0.359 s | Successful local spatial box collection; tuning preserved |
| `resources/sfx/item_box_confirmation.wav` | 44.1 kHz, 2 ch, 16 bit / 0.411 s | Predetermined final visual reward reveal |
| `resources/sfx/kart_collision.wav` | 44.1 kHz, 2 ch, 16 bit / 0.558 s | Relative-speed kart contacts and normal approach-speed wall contacts |
| `resources/sfx/kart_respawn.wav` | 44.1 kHz, 2 ch, 16 bit / 1.243 s | Successful human recovery after repositioning |
| `resources/sfx/mushroom_boost.wav` | 44.1 kHz, 2 ch, 16 bit / 1.51 s | Successful mushroom consumption |
| `resources/sfx/scrolling_item_box.wav` | 44.1 kHz, 2 ch, 16 bit / 0.404 s | Actual displayed roulette icon changes |
| `resources/sfx/shell_flying.wav` | 44.1 kHz, 2 ch, 16 bit / 2.155 s | At most three nearest active shell spatial loops |
| `resources/sfx/shell_hit.wav` | 44.1 kHz, 2 ch, 16 bit / 0.729 s | Accepted red/green shell racer hit |
| `resources/sfx/shell_launch.wav` | 44.1 kHz, 2 ch, 16 bit / 1.032 s | Actually launched red/green shells, human and nearby AI |
| `resources/sfx/sliding 2.wav` | 48 kHz, 2 ch, 16 bit / 5.0 s | Sustained drift friction loop |
| `resources/sfx/Spark 1.wav` | 48 kHz, 2 ch, 16 bit / 0.486 s | Drift charge variation 1 |
| `resources/sfx/Spark 2.wav` | 48 kHz, 2 ch, 16 bit / 0.486 s | Drift charge variation 2 |
| `resources/sfx/Spark 3.wav` | 48 kHz, 2 ch, 16 bit / 0.486 s | Drift charge variation 3 |
| `resources/sfx/spinout_grunt.wav` | 44.1 kHz, 2 ch, 16 bit / 2.109 s | One whole supplied vocal at genuine human spin entry |
| `resources/sfx/super_mushroom_boost.wav` | 44.1 kHz, 2 ch, 16 bit / 0.812 s | Reserved for a future item by developer instruction; not a speed-pad replacement |
| `resources/sfx/reserve/reserve_not_to_use_drift.wav` | 44.1 kHz, 1 ch, 16 bit / 0.89 s | Explicit reserve; unused |
| `resources/sfx/reserve/reserve_not_to_use_drift_exit_brust_OLD.wav` | 48 kHz, 2 ch, 16 bit / 0.486 s | Archived older release recording; unused |
| `assets/music/main_menu_first.wav` | 44.1 kHz, 2 ch, 16 bit / 120.0 s | Existing menu/pause/results music |
| `assets/music/main_menu_second.wav` | 44.1 kHz, 2 ch, 16 bit / 120.0 s | Unused alternate menu music; existing selection unchanged |
| `assets/music/main_menu_third.wav` | 44.1 kHz, 2 ch, 16 bit / 120.0 s | Unused alternate menu music; existing selection unchanged |
| `assets/music/racing_final_lap.wav` | 44.1 kHz, 2 ch, 16 bit / 91.0 s | Existing final-lap theme |
| `assets/music/racing_general.wav` | 44.1 kHz, 2 ch, 16 bit / 91.0 s | Existing racing theme |
| `resources/sfx/banana_drop.wav` | 44.1 kHz, 2 ch, 16 bit / 0.684 s | Successful banana deployment |

The original synthesized UI/countdown/lap/finish/speed-pad library remains available and unchanged. Combat events no longer use its generic collision/item placeholders. `super_mushroom_boost.wav` stays reserved by developer instruction; no Super Mushroom item or speed-pad replacement is implemented. Menu navigation, presentation redesigns and ambience remain outside this patch.

## Reused systems and event contract

One existing AudioDirector owns KartAudio, ItemBoxAudio and the new **RaceEffectsAudio**, which owns **ProjectileAudio**. MusicManager remains the existing independent autoload. Everything routes through existing Effects/Master settings; music routes through the existing Music bus. No additional manager, save system, controller or framework is introduced.

The controller, boost/drift models, physics constants, item probabilities, AI, roster, circuits and existing engine/drift/item-box/music source implementation are unchanged. Four gameplay files receive observer notifications only; removing those additions reproduces their task-start source text exactly:

| Existing owner | Notification/data | Audio use |
| --- | --- | --- |
| KartContactSolver | `contact_impact(a, b, position, closing_speed)` alongside its existing impact signal | Correct kart identity and relative normal impact speed; no second impulse calculation |
| KartController | Existing current-frame `contact_velocity` and `environment_contacts` | Wall approach speed from `max(0, -velocity.dot(normal))`, after movement; no controller modification |
| ItemSystem | `item_activated(kart, definition, actor)` after successful activation/consumption | Actual shell/banana launch or mushroom use; button presses alone are silent |
| ItemActor / ItemSystem | `item_impacted(actor, kart)` only after accepted hit | Distinct shell/banana impact; spent/immune/rejected hits cannot duplicate sound |
| ItemActor | `expired`, plus existing `tree_exiting` | Release shell flight immediately on hit/expiry or removal |
| KartRecovery | `recovered` after successful `reset_to_spawn()` | Reappearance cue; falling, initial grid/reset and restart stay silent |
| KartEffects | Existing local `spinning()` entry edge | One full supplied vocal, no code-generated repetitions |

There is no respawn animation in the current recovery implementation: recovery immediately repositions the kart. The sound follows that successful reposition, without adding a delay or animation. Existing KartAudio reset handling clears drift/sparks/boost accent while retaining its engine transport.

Existing item-box notifications and final-image synchronization remain intact. Their +3 dB pickup/ignition changes and 14.8/9.3 ms playback offsets are preserved. KartAudio still handles speed/throttle/acceleration pitch, charge cadence and one accepted mini-turbo release; mushroom consumption reuses its existing boost accent rather than stacking another engine modifier.

## Collision, reaction and item mix

Kart contacts use actual relative closing speed, not a fixed maximum gain. Below 2 m/s is silent; intensity ramps from 2 to 20 m/s. Ordinary kart pitch stays 1.0, gain ranges -17 to -9 dB and decay allowance 0.20-0.58 s. Wall pitch ranges 0.92-0.82 with +1 dB gain; lower playback pitch shifts the existing recording's spectrum downward and retains a heavier tail. No EQ bus or altered collision PCM is introduced. A per-pair/per-wall 250 ms cooldown limits continuous contact playback. Old generic collision callbacks are excluded to avoid doubling the same impact.

Accepted shell/banana hits use their dedicated recordings at -9 dB locally; nearby AI events use spatial playback with another -6 dB attenuation before distance/bus gain. Shell/banana launches start at -11 dB before the spatial reduction. The full 2.109 s spinout recording plays once at -14 dB, including its supplied repetitions; ordinary bumps never start it. Only the human gets this reaction; AI-only debug races have no player-specific vocal. A legitimate later spin can replace the old tail through the same voice, never overlap it.

Successful recovery stops local vocal/boost tails and plays its recording at -11 dB. Mushroom consumption uses one dedicated -12 dB local boost voice; nearby AI mushrooms use the spatial pool. Its recording is distinct from mini-turbo release. All values are presentation tuning in RaceAudioProfile / `resources/audio/race_effects_audio.tres`; no handling configuration is changed.

## Voice limits and priority

RaceEffectsAudio uses **12 fixed players**:

- Five protected local voices: item impact, contact, boost, reaction and recovery.
- Four spatial one-shot voices for nearby launches, opponent impacts and collisions.
- Three reusable spatial shell-flight loops owned by ProjectileAudio.

AI effects cannot steal protected local voices. Contact and item impact have separate voices, so neither delays the other; contact is reduced 4 dB during an item-hit tail. Spatial slots prefer important/closer events and reject lower-priority arrivals when occupied. Nearby opponent one-shots are reduced 6 dB and culled beyond 45 m; incoming red flight has its separate priority mix. Only the existing local/followed engine is mixed; no stack of seven full-volume engines is added. Bounds apply even in headless tests, where logical deadlines model native playback occupancy.

Flight uses the existing actor registry, not scene-tree searches. At most three active shell loops are selected. Incoming red shells whose existing target is the player take priority, with a 70 m range; other red/green shells use 45 m and distance/local-launch preference. Retained assignments follow positions without replaying the loop; expired/destroyed/out-of-range actors release voices. This can intentionally mute the fourth-nearest shell.

The supplied flight recording is copied for playback metadata only, using 44.1 kHz frame bounds **6,649-82,524**, loop duration **1.720522 s** and measured stereo boundary sample step **0.0000916**. Original PCM/imported resources stay unchanged. Native tests cross the seam; perceptual loop quality still needs listening acceptance. Current general flight gain is -10 dB, unit distance 14 m and range 45 m. Incoming targeted reds use +1 dB, unit distance 40 m, range 70 m and pitch 1.08; gain changes retain playback.

## Lifecycle

Race effects observe after movement/contact solving/items at physics priority 31. Spin entry is latched, not replayed every tick. Pause suspends actual voice transports and feedback deadlines; resume retains decoder positions. Recovery clears local reactions but does not restart still-valid projectile loops. Race countdown/reset/finish, restart, unbind and scene disposal clear obsolete voices and disconnect callbacks. Projectile termination notifications stop loops synchronously; external deletion also releases them through tree exit.

Existing UI voice tails, music transitions, final-lap selection and music pause transport remain unchanged. Developer-facing diagnostics are transient `race_audio.counts`, a bounded 64-entry history and three projectile assignments; no product HUD or per-frame logging is added.

## Validation and limits

2026-12-01, Godot 4.7.2 stable, Windows Compatibility:

| Validation | Result |
| --- | ---: |
| Full headless suite | 5,376 checks / 0 failures |
| New consolidated audio/scope suite | 470 / 0 |
| Native real-time consolidated mixer | 42 / 0 |
| Existing native item-box playback | 14 / 0 |
| Existing native engine/drift playback | 59 / 0 |
| Unchanged native music playback | 2,018 / 0 |
| Read-only Blender roof/locality audits | 114 / 0 and 115 / 0 |
| Final documentation/preservation audit | 825 / 0 |

Headless editor import passes. Existing source recordings and **423 pre-existing runtime/resource paths** are preserved; exactly five existing integration/observer files are allowed to change. Four observer-only source comparisons pass. Historical fixtures and reports retain their original context. Native polling counts vary with wall-clock frames.

Actual controller fixtures exercise kart momentum exchange, wall contacts, swept shell hits, settled banana contact, accepted/rejected inventory activation, full human/six-AI fields, immunity/spent guards, genuine spin entry, recovery and restart. Native probes additionally exercise all nine new recordings, three-loop contention, loop seam, pause/resume decoder identity and cleanup while real engine/music play. Consolidated sampled Master peak is **0.250** at isolated defaults, below clipping; sampled headroom does not guarantee every possible event/user-gain combination. The existing certificate-store warning remains unrelated.

```powershell
godot --headless --editor --path . --import
godot --headless --path . --fixed-fps 60 --script tests/run_tests.gd
godot --headless --path . --fixed-fps 60 --script tests/validate_race_effects_audio.gd
godot --path . --audio-driver Dummy --script tests/validate_consolidated_playback.gd
```

Never use fixed FPS for real-time mixer probes. Dummy validates decoding/transports, not speaker/headphone perception. Fresh results use `artifacts/v074_consolidated_*.json`; rerun versions of historical reports are copied to `artifacts/v074_consolidated_regression/` before original JSONs are restored. Local logs/audit snapshots are under ignored `.godot/v074_full_audio/`.

Manual criteria **369-386** append to unchanged 1-368. Outstanding review: perceived loop seams, vocal/non-verbal character, low-frequency weight, full-grid masking/voice stealing, physical audio-device latency, prolonged target-PC performance and exported-device listening. No requested current event is missing an asset; explicitly reserved/unused files above remain unused. No release acceptance is inferred.

## Files delivered

The [complete file manifest](../artifacts/v074_consolidated_files.json) lists created/modified paths, UID/import sidecars, documentation and reports. Runtime additions are `race_audio_profile.gd`, `race_effects_audio.gd`, `projectile_audio.gd` and `resources/audio/race_effects_audio.tres`. Existing changes are confined to AudioDirector and the four observer owners listed above. Tests include a new headless suite, focused/native runners and a later explicit scope fixture; old scope helpers/audits accept those five reviewed paths without rewriting history.

README features/architecture/testing, current audio guides/index, first-person VERSIONING, Unreleased CHANGELOG, roadmap current scope, version-policy checklist count, validation and cumulative acceptance are updated. Project/Windows/HUD metadata is checked and preserved. No Git/GitHub operations are performed. Proposed title remains **v0.7.4 - Sound of Speed**.
