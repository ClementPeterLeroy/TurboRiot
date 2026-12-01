# v0.7.4 - Sound of Speed

The current [consolidated audio overview](consolidated-audio.md) covers the complete v0.7.4 event/asset map and later collision/recovery/projectile integration. This guide preserves its focused implementation and dated results; its engine/drift or item-box code remains unchanged by consolidation.

Runtime **0.7.4-dev**, Windows **0.7.4.0**, Unreleased pending developer acceptance. This patch integrates existing local-player engine/drift recordings. Music, physics, charge thresholds, boosts, items, AI, roster and circuits retain their existing implementation.

The continued v0.7.4 [item-box audio integration](item-box-audio.md) adds spatial collection, visual-driven roulette ticks and reward confirmation. Engine/drift sources and tuning remain unchanged. The initial delivery measurements and file manifest below retain their original context.

## Recording dependencies

All recordings are the existing stereo, 48 kHz, 16-bit PCM WAVs in `resources/sfx/`. No new recordings, synthesis, normalization, trimming or replacement of these files is performed.

| File | Role | Source duration |
| --- | --- | ---: |
| `Engine 5.wav` | Continuous local engine | 10 s |
| `sliding 2.wav` | One sustained friction loop | 5 s |
| `drift_ignition.wav` | Authoritative drift-entry one-shot | 0.4865 s |
| `drift_exit_brust.wav` | Accepted mini-turbo release; original filename preserved | 0.4865 s |
| `Spark 1.wav`, `Spark 2.wav`, `Spark 3.wav` | Three variations of drift charge feedback | 0.4865 s each |

`resources/sfx/reserve/reserve_not_to_use_drift.wav` remains unused. Keep the original filenames and generated `.wav.import` sidecars when transferring the project. Import the project in Godot before running command-line tests on a fresh checkout.

## Ownership and integration

The existing AudioDirector owns one **KartAudio**, which owns exactly six reusable non-spatial AudioStreamPlayers: engine, sliding, ignition, release and two sparkle voices. Other UI/item/race cues retain their existing voice pools and synthesized placeholders. KartAudioProfile plus `resources/audio/local_kart_audio.tres` hold recording references and presentation tuning; there is no additional save/settings system. A future engine profile can be assigned before binding a kart, independently of handling or identity.

The application reuses its AudioDirector across sessions. Standalone F6 on `scenes/main.tscn` creates one director and delegates item sounds to it, avoiding duplicate cue playback. Binding caches the current boost serial and subscribes to kart reset; unbinding removes that subscription and stops all local kart voices. Only the local kart is bound; this patch does not add a spatial seven-engine mix.

KartAudio is PAUSABLE and observes the existing controller after movement, race and item updates at physics priority 30. Event-only observation is also safe from AudioDirector's render callback: latches and activation serials deduplicate events, while pitch/fades/cadence advance only in the physics update. Audio never writes driving commands, kart transforms, drift charge or boost state. A private audio RNG avoids changing gameplay randomness.

## Loops and engine tuning

The loop players duplicate AudioStreamWAV playback metadata and keep original PCM intact. Source resources remain unmodified with looping disabled. Loop bounds are sample frames at 48 kHz:

| Loop | Begin | End | Loop duration | Largest stereo boundary sample step |
| --- | ---: | ---: | ---: | ---: |
| Engine | 4,809 | 474,293 | 9.780917 s | 0.000580 |
| Sliding | 5,059 | 234,522 | 4.780479 s | 0.001190 |

Playback begins at the loop start and continues through speed changes without calling `play()` again. Matched boundaries reduce discontinuities; a low sample step and uninterrupted transport do not certify a perceptually invisible loop. Listen across several repetitions before acceptance.

Pitch uses actual horizontal speed normalized against the existing base maximum, throttle and measured acceleration. Defaults are idle 0.90, speed range +0.28, throttle +0.035, positive acceleration up to +0.02 and a brief accepted-boost accent up to +0.045. Exponential response is 5.5/s. Ordinary full-throttle cruising settles near 1.215; no fake RPM/gears are introduced. Engine gain moves from -21 dB idle to -14 dB cruising, with an initial +1.25 dB boost accent fading over 0.35 s and an 8/s response. Boost speed above the base maximum does not produce unbounded pitch.

All values are on KartAudioProfile. Change sound tuning there, not KartConfig. Effects bus volume/mute and Master settings apply; Music remains independently controlled.

Current drift ignition tuning is **-3 dB** (3 dB above the initial -6 dB), starting **9.3 ms** into its recording near a low-amplitude stereo crossing. `ignition_start_seconds` and `ignition_gain_db` are on KartAudioProfile. The authoritative drift-entry event is unchanged; this only brings the recorded attack forward. Local developer WAV revisions are preserved; initial source-format/validation measurements above retain their historical context.

## Drift, charge and release

Only an authoritative inactive-to-active drift edge plays ignition. Friction starts once per entry, varies subtly with existing lateral velocity and fades exponentially after an abort. It is stopped immediately on accepted mini-turbo release. No duplicate sliding instances accumulate during rapid drift changes.

| Existing drift level | Existing default charge threshold | Spark interval |
| --- | --- | ---: |
| 0 | Newly active | 400 ms |
| 1 | 1.0 s | 250 ms |
| 2 | 2.0 s | 180 ms |
| 3 | 3.5 s | 140 ms |

Levels come directly from DriftController with the kart's existing configuration. Variant selection excludes the preceding recording; pitch varies 0.97-1.03 and gain by +/-0.8 dB around -7 dB. Two reusable voices cap overlap and steal the oldest slot when necessary. A slow frame emits at most one sparkle rather than a catch-up burst. Drift ending stops sparks immediately.

BoostController's accepted `activation_serial`, active state and source gate release feedback. Each new accepted mini-turbo plays the existing exit burst once, stops friction/sparks and accents the engine. Polling again cannot replay it; a rejected weaker request or aborted drift cannot produce a success cue. Accepted same-source refreshes remain audible. Mushroom/pad cues continue through the existing director and also receive the brief engine accent.

Pause suspends loop transports and feedback clocks, stops transient one-shots and resumes the same loop decoders without replaying entry. Recovery clears drift/release/spark/accent state without restarting the engine. Finish stops local loops, restart binds one fresh engine, and menu return/disposal disconnects old state. Legitimate falling/hit interruptions follow the existing authoritative drift cancellation.

## Validation and listening

From the project directory, with Godot 4.7.2 stable:

```powershell
godot --headless --editor --path . --import
godot --headless --path . --fixed-fps 60 --script tests/run_tests.gd
godot --headless --path . --fixed-fps 60 --script tests/validate_kart_audio.gd
godot --path . --audio-driver Dummy --script tests/validate_kart_audio_playback.gd
godot --path . --audio-driver Dummy --script tests/validate_music_playback.gd
```

Never use `--fixed-fps` for native mixer probes. They require real wall-clock playback and use a temporary isolated settings path. Dummy is sufficient for decoder/PCM assertions; run the game normally with speakers/headphones for listening.

2026-11-30, initial engine/drift delivery: full headless suite **4,455 checks, zero failures**, including **470 audio/scope checks**. Real controller tests reach maximum charge, release into one actual mini-turbo, interrupt through an item hit, recover and cancel a new drift while airborne. Four deterministic two-second stage samples produce **4 / 7 / 11 / 14** spark events. Scope hashes preserve 371 existing runtime/resource files, including every source recording and music implementation; exactly five existing integration/metadata files are authorized to change.

Native kart audio probe: **59 checks, zero failures**. Measures nonzero decoded Effects PCM; crosses both loop seams; checks retained transports during speed changes and pause/resume; tests mute/volume, finish/restart/menu cleanup and sampled Master peaks. With existing racing music at the isolated default settings, sampled peak stays below **0.12** during engine/ignition/maximum-charge/release stages. This is sampled headroom, not a guarantee for every combination or user gain setting. The unchanged native music probe also passes; detailed dated results are in [validation](validation.md).

Acceptance checks **341-356** append to unchanged checks 1-340 in [the permanent checklist](testing/ACCEPTANCE_CHECKLIST.md). Listen with the current racing and final-lap themes, at idle, acceleration, cruise and maximum charge. Review repeated loops, playful pitch character, ignition/release clarity and sparkle density. Test real pause/recovery/finish and exported builds on the target PC. Physical audio-driver latency, subjective balance and speaker/headphone quality remain unaccepted; no release is claimed.

## Files delivered

The [complete file manifest](../artifacts/v074_files.json) lists created/modified paths, including generated Godot UID/import sidecars and fresh reports. The original WAVs are unchanged.

- Runtime additions: `scripts/audio/kart_audio.gd`, `kart_audio_profile.gd` and `resources/audio/local_kart_audio.tres`. Integration changes are confined to `scripts/audio/audio_director.gd` and `scripts/main.gd`.
- Version metadata: `project.godot`, `export_presets.cfg`, `scenes/hud.tscn`. Public menu/HUD labels continue to derive from the existing ProjectVersion helper.
- Tests: `tests/kart_audio_tests.gd`, `validate_kart_audio.gd`, `validate_kart_audio_playback.gd` and `fixtures/sound_of_speed_scope.json`; existing suite runner, selection-scope helper, additional-kart/interface assertions and two City audit scripts accept the explicit later audio/metadata scope without rewriting historical fixtures.
- Documentation: README, VERSIONING, CHANGELOG, ROADMAP, AGENTS, documentation index/architecture/roadmap pointer/version policy/validation, this guide and the cumulative acceptance checklist.
- Evidence: `artifacts/v074_*.json` and `artifacts/v074_regression/`; prior generated reports are restored after saving new measurements separately.
