# v0.7.4 - Wall impact timing and incoming red-shell feedback

**Current v0.7.5 follow-up:** the project profile now overrides `collision_start_seconds` to **0.105 s**, replacing the original 0.0353 s playback point below. It skips another 69.7 ms to reach the stronger impact body sooner. Original source audio and actual-contact timing remain unchanged; the investigation/results below retain their original v0.7.4 context.

Part of **v0.7.4 - Sound of Speed**, runtime **0.7.4-dev / Windows 0.7.4.0**, Unreleased pending developer acceptance. No gameplay, physics, targeting, source recording or music changes.

## Diagnosis and correction

The collision WAV peaks about **49 ms** after its start. The earlier lower wall pitch stretches this slightly; that alone does not account for the reported half-second delay. A reproduced code path shared the local item-hit and collision voice: shell/banana impact tails had priority and could reject wall playback for approximately **0.73-1.02 seconds**, after which later contact notifications could finally play. Rejected requests also consumed the ordinary contact cooldown.

Wall/kart contact now has its own protected **contact** player. A valid contact starts immediately in the notifying physics frame, without cutting off or waiting for the item-hit player. If an item impact is still active, the collision is reduced by 4 dB to preserve its priority. Existing per-pair/wall cooldown and real approach-speed intensity remain. Playback starts **35.3 ms** into the unchanged collision WAV near a low-amplitude stereo crossing, bringing its main attack to roughly 15-20 ms into playback. No sound is predicted before contact.

This establishes one reproduced source of delay and verifies the corrected path. It does not prove that every part of the developer's audible delay has been reproduced; real-device latency and listening remain pending.

Shell flight previously used a quiet source at **-18 dB**, unit distance **8 m**, and a three-voice pool that favored nearby/local-owned shells without considering the player's pursuer. It could attenuate a red shell substantially or exclude it behind three closer non-threatening projectiles.

ProjectileAudio now reads the existing actor identity/target:

- General flight: **-10 dB**, unit distance **14 m**, range **45 m**.
- Incoming red targeting the followed human kart: **+1 dB**, unit distance **40 m**, range **70 m**, pitch **1.08**.
- Incoming targeted reds win selection before non-threatening/owned shells, then sort by distance. The pool remains capped at **three loops**.
- Red shells targeting somebody else, owner/self cases and green shells retain the ordinary mix. There is no extra targeting or warning prediction in gameplay.
- Retained voices change gain smoothly and continue the same decoder; positions/role changes do not replay the loop. Spatial attenuation is capped at 0 dB additional proximity gain. Pause, hit, expiry, range loss, recovery and exit retain their lifecycle rules.

New tuning lives on RaceAudioProfile, assigned through `resources/audio/race_effects_audio.tres`; no new configuration/save system. RaceEffectsAudio now has **five local + four spatial + three flight players**, twelve fixed players total. Its bounded event history records physics frame and audio clock for timing diagnosis without product logging or HUD changes.

## Verification

2026-12-01, Godot 4.7.2 stable/Windows Compatibility:

| Check | Result |
| --- | ---: |
| Headless editor import | Pass |
| Full regression suite | **5,835 checks / 0 failures** |
| New correction/scope suite | **459 / 0** |
| Native onset/threat mixer | **12 / 0** |
| Existing consolidated native mixer | **42 / 0** |

The new fixture reproduces the old priority rejection, then verifies same-frame independent collision playback under an item tail. A real CharacterBody wall encounter records the same first-contact and sound-request physics frame. AI launch uses existing ItemSystem targeting and proves that a pursuing red keeps a voice ahead of three closer greens. Retargeting, self cases, 60 m range, transport continuity, pause and expiration are covered. **439 existing runtime/resource paths**, all source WAVs, engine/drift/item-box/music, physics/AI/targeting and metadata are hash-preserved; only three audio implementation files change.

The native probe measured **54.8 ms** from collision request to observed decoded PCM while retaining a separately muted item-hit decoder. At the controlled 30 m position, isolated threat RMS was **0.00662** versus **0.000228** ordinary flight, approximately **29x**. These measurements include source phase, spatial attenuation and the probe's listening position; they are not a universal multiplier. Three active flight voices with engine/music had a sampled Master peak **0.0521** at the isolated settings. No source was normalized or replaced.

The Dummy driver reported zero hardware output latency; these tests verify code/decoder timing, not a physical speaker/headphone path. Review actual wall timing, cut-in clicks, incoming-shell prominence, spatial direction, warning density and busy-grid masking on the target PC and exported build. Existing generic native probes retain their earlier scope; final manual acceptance remains pending.

```powershell
godot --headless --path . --fixed-fps 60 --script tests/validate_wall_threat_audio.gd
godot --path . --audio-driver Dummy --script tests/validate_wall_threat_playback.gd
```

Never use fixed FPS for the native probe. Reports: `artifacts/v074_wall_threat_tests.json`, `v074_wall_threat_playback.json`, `v074_wall_threat_consolidated_regression.json`. Original JSON reports are restored after archiving new reruns under `artifacts/v074_wall_threat_regression/`. The existing certificate-store warning remains unrelated. Checks **387-392** append to unchanged 1-386.

## Files and metadata

Runtime changes: `scripts/audio/race_effects_audio.gd`, `projectile_audio.gd`, `race_audio_profile.gd`. Tests: new headless/native wall-threat runners, suite and explicit scope fixture; existing full runner, voice-count and consolidated collision-player assertions updated. README, current audio/index/architecture guides, changelog/history, validation and cumulative criteria updated. [Complete file manifest](../artifacts/v074_wall_threat_files.json).

Checked and preserved `project.godot`, `export_presets.cfg`, `scenes/hud.tscn` and ProjectVersion. Proposed title remains **v0.7.4 - Sound of Speed**. No Git/GitHub operations or release declaration.
