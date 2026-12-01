# v0.7.5 - Race Day: race introduction and continuing results

Runtime **0.7.5-dev**, Windows **0.7.5.0**, Unreleased pending developer acceptance. Menu artwork, credits and startup cinematic are preserved. This implementation does not add Grand Prix scoring or competitive AI improvements.

## Normal launch timeline

Loading initializes the full circuit and all racers, including 15 physics frames for normal ground contact behind the loading page. The presentation clock starts after that initialization:

| Time | Presentation |
| --- | --- |
| 0-5 seconds | Authored flyover and ceremonial fanfare; racers locked, racing HUD hidden |
| 5-7 seconds | Existing chase camera and HUD, stationary grid, no READY interaction |
| 7/8/9 seconds | Continuous countdown recording with 3/2/1 |
| 10 seconds | START, human/AI control, official timing and existing race music |
| 11 seconds | START clears; countdown recording has ended naturally |

RaceSession remains the authoritative countdown/competition clock, advanced by RaceManager. INTRODUCTION and GRID_SETTLING extend the existing states; FINISHED is still the immutable official result while the physical scene continues. Normal menu launches and restart use the full sequence. Explicit `start_session(request, true)`/`RaceManager.start_race()` remain tooling APIs for isolated older regressions, not normal player-facing start controls.

## Audio

- `resources/sfx/reserve/Race_Selection_Validation.wav`: original 24-bit extensible WAV, unchanged. Godot cannot import that header. `tools/prepare_race_presentation_audio.py` writes `resources/audio/race_selection_validation.wav` as standard PCM16, retaining 96 kHz stereo, 93,110 frames and 0.969896-second duration. Export excludes the unsupported source and uses the compatible copy.
- `resources/sfx/Race_Introduction_Fanfare.wav`: verified actual filename, 4.830499 seconds; starts once with the flyover and finishes before countdown. A shorter configured introduction extends settling as necessary to preserve its tail.
- `resources/sfx/race_countdown.wav`: unchanged single continuous recording, **3.802630 seconds**, rather than an assumed four. Measured horn attacks are approximately **0.012, 1.008, 2.004 and 3.000 seconds**. Controls release at countdown time 3.0; the last horn continues naturally and START remains until 4.0. No splitting, padding, renaming or regeneration.

AudioDirector owns RacePresentationAudio's protected confirmation, fanfare and countdown transports on Effects/Master. Selection is triggered only by the accepted race-launch action and survives loading/rebinding; repeated confirmations cannot create another race or restart the cue. Pause preserves decoder positions alongside the phase clock. MusicManager holds music during presentation, then uses its existing racing transition at START. Missing cue streams simply remain silent.

## Authoring future cinematic paths

`TrackDefinition.intro_shot` is a RaceIntroShot resource: independent Curve3D camera and look-at paths, FOV and optional duration override. Zero duration uses `resources/race_day.tres`, whose defaults are five-second flyover and two-second settling. Race duration, kart handling and difficulty are independent of these presentation settings.

The initial editable resources are:

| Circuit | Shot resource |
| --- | --- |
| Desert Run | `resources/cinematics/reference.tres` |
| Circuit 8 | `resources/cinematics/figure_8.tres` |
| Serpent Coast | `resources/cinematics/yoshi_ds.tres` |
| City Square | `resources/cinematics/delfino_square_ds.tres` |

Use `scenes/camera/race_intro_camera.tscn` as the reusable authoring rig. Assign a shot in its Inspector: its CameraPath and LookAtPath nodes expose the shared curves for Godot's 3D Path editing tools. Duplicate the resource **and its curves** before authoring a different circuit, so edits do not modify another shot. Work in track-local coordinates, with +Y up and meters as units. Configure a high, unobstructed establishing view, continuous targets and a final view of the starting grid. The runtime transforms these coordinates through the track's global transform.

Register the shot in TrackDefinition; the current registry also recognizes `resources/cinematics/<stable_id>.tres`. No RaceManager change is needed for another compatible track. Paths are cached resource geometry, not rebuilt every frame. Missing/invalid paths use an elevated grid establishing shot. Review the entire camera sweep in the loaded environment: paths do not remove/move scenery or use camera clipping as a substitute for authoring. Test bridges/tunnels, roofs, FOV and the grid handoff after every edit.

## Post-race ownership and classification

Finishers retain the same physical kart, current pose/velocity, identity/model and chase camera. PostRaceInput reuses AIInput pursuit with a separate conservative profile, no items, passing or drift. Existing difficulty profiles and active-race handling equations are unchanged. Cached pursuit progress provides a moving safe recovery position without full-track projection every frame.

Finished racers use world-only collision and disappear from competitive traffic decisions. Inventory/effects and owned or targeting projectiles retire at finish. Item collection/use and targeting explicitly exclude ghosts. Official sessions stay FINISHED, so extra travel cannot award laps or alter times/positions. Unfinished opponents keep racing under the existing grace/timeout rules; the existing results table updates as they finish. Final classification retires items but keeps the manager, camera and post-race driving simulated. Reset restores original providers and removes post-race drivers; scene disposal removes the whole field.

Grand Prix sequencing, points and Next Race/Championship Results options do not yet exist in this checkout. Their roster snapshot groundwork is retained; no points system or championship completion is claimed by this patch.

## Validation and remaining acceptance

Final full suite: **7,185 checks, zero failures**, including **113** all-four-circuit lifecycle assertions. Native all-four-circuit presentation/post-race probe: **113/0**. It covers authored shots, grid locks, countdown indicators, simultaneous release, immutable official results, continued movement, unfinished racers, ghost item restrictions and input restoration. Source/collision Blender audits remain **114/0 and 115/0**. Native audio **11/0** and isolated packaged-race **11/0**. Audio and package results are in `artifacts/v075_race_sequence_validation.json`; all changed/new paths are enumerated in `artifacts/v075_race_sequence_files.json`.

Run `tests/validate_race_day_sequence.gd` headlessly with fixed 60 FPS for deterministic simulation, or natively for screenshots. Run `tests/validate_race_presentation_audio.gd` natively **without fixed FPS** for actual decoder timing, mute, pause and accepted-launch checks. The final horn release sample is within roughly 25 ms of the recording's 3.0-second point; physical-device latency is not certified by Dummy output.

Native multi-circuit shutdown reports two OpenGL texture cleanup warnings; sustained memory growth has not been established. Editor import still reports the unsupported **original reserved confirmation WAV**; the compatible runtime copy imports and plays. The original is excluded from the final Windows pack. The export command nevertheless exits nonzero because its preliminary editor import still attempts that source; the written pack passes the isolated runtime checks. The environment also reports its existing Windows certificate-store warning. These diagnostics must not be described as a completely clean engine run.

Manual checks **414-433** extend unchanged 1-413. Target-PC presentation/framing, physical input/audio latency, full Windows executable acceptance and sustained full-grid performance remain pending. Camera/scenery clearance was visually sampled, not exhaustively proved for all future assets. No Git/GitHub operations. Proposed title: **v0.7.5 - Race Day**.
