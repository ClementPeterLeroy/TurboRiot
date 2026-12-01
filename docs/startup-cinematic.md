# v0.7.5 - Race Day: startup cinematic

**0.7.5-dev / Windows 0.7.5.0 / Race Day**, Unreleased pending developer acceptance. This implementation follows the menu/credits slice; it does not complete the entire patch or introduce a new version.

## Source and runtime assets

| Asset | Purpose |
| --- | --- |
| `resources/px/intro_turbo_riot.mp4` | Original authoring source, unchanged and excluded from Windows export |
| `resources/px/intro_turbo_riot.ogv` | Native Theora video/Vorbis audio runtime asset |
| `resources/px/intro_turbo_riot.json` | Measured duration, dimensions, rate, frame count and asset hashes |
| `assets/brand/turbo_riot_logo.png` | Existing transparent official logo, independent UI overlay, unchanged |

Both videos retain **1280x720, 16:9, 24 FPS and all 190 decoded frames**, with **48 kHz stereo** audio. Source and converted container duration are **7.930 seconds**; the video pictures span 7.916667 seconds. The runtime OGV is about **8.85 MiB**. Theora/Vorbis conversion is lossy; it preserves composition, timing and audio content rather than identical encoded samples.

Build-time preparation uses FFmpeg with libtheora/libvorbis, and FFprobe:

```powershell
python tools/convert_startup_video.py --ffmpeg <ffmpeg.exe> --ffprobe <ffprobe.exe>
```

The converter encodes to a temporary file under `.godot/v075_startup`, fully decodes/probes it, checks dimensions, frame rate, packet and decoded-frame counts, audio channels/sample rate and duration before replacing the OGV. It writes runtime metadata and `artifacts/v075_startup_conversion.json`. Quality settings are Theora 8 and Vorbis 6; there is no resize or frame-rate conversion. FFmpeg **9.0.2** generated the validated asset. The older local 2023 encoder produced corrupt later frames: counting packets alone missed that problem, so preparation now validates decoded frames as well. Native Godot frame captures confirm clean later lightning frames.

FFmpeg/FFprobe are preparation tools only. The shipped game uses Godot's native VideoStreamPlayer; it does not launch another program or require an installed video codec.

## Flow and timing

Project F5 now enters `scenes/ui/startup_cinematic.tscn`, with its independent `StartupCinematic` CanvasLayer. The menu and gameplay are not instantiated during playback. A black background and centered AspectRatioContainer fit the whole video without stretching or cropping. The logo is a separate TextureRect centered in the viewport, about 45% of its width in 16:9 and bounded against the fitted video width for narrower displays. Existing UI scale/display settings apply to the root window.

The logo starts completely invisible. Its smoothstep opacity follows **actual `stream_position`**, beginning at measured duration minus two seconds: **5.930 seconds**, reaching full opacity at **6.430 seconds**. Playback speed and FPS do not substitute for the decoder position.

Normal completion uses **VideoStreamPlayer.finished**, then fades to black for **0.3 seconds**. At black, video playback stops and its stream is cleared before the existing application is instantiated. The existing MusicManager starts its existing menu track during the **0.3-second** reveal. No extra music manager, menu route or gameplay controller is added. A static session guard prevents replay and duplicate applications; directly running `app.tscn` with F6 still opens the menu for development.

Startup loads/applies the existing AppSettings, routes movie audio through **Music** (also respecting Master), and passes that same settings object into TurboApplication. The original direct-run initialization remains available. No second persistence system is introduced.

All input is consumed through playback and transition. After the menu becomes visible, a release gate also waits for held keys/buttons or menu-navigation sticks to return neutral before handing over input. No skip action, prompt, version label or other presentation text is added. Closing the window still exits normally.

Missing assets, incompatible stream resources, invalid duration, stopped playback and a decoder that makes no progress for **three seconds** produce warnings and take the same safe menu route. A final measured-duration-plus-five-second watchdog bounds unusual overlong playback; it is a failure guard, not the normal completion trigger. Cleanup stops video and releases its stream on normal transition and scene exit.

## Validation - 2026-12-01

| Check | Result |
| --- | --- |
| Full fixed-60-FPS headless suite | **7,072 checks, zero failures** |
| New startup scope/timing/failure assertions | **297/0**, included above |
| Native real-time movie/audio/input/layout probe | **3,434/0** |
| Existing native menu/credits probe | **943/0** |
| Existing native music/decoder probe | **1,944/0** |
| Blender circuit roof/locality audits | **114/0 and 115/0** |
| Actual isolated exported-pack playback | **9/0** |

Native playback confirmed the real finished signal, no menu music during the movie, decoded cinematic PCM, initially hidden and centered logo, 4:3 black letterboxing, native fullscreen, no skip/menu action from injected input, the held-action release gate, one menu music start, stream-resource release and no replay/duplicate application on menu returns. The measured transition was **601.265 ms**. Per-frame native check totals depend on scheduling. The audio capture sampled the Music bus before Master; its peak **0.84288** was not a physical-device latency or loudness assessment.

The headless tests exercise missing video, an incompatible resource and stalled playback (deterministically aging the watchdog after pausing a real stream), in addition to the logo function, metadata and source/runtime preservation checks. Expected warnings in these negative tests do not represent failed normal playback. The full suite retained all previous assertions, with only explicit later scope overrides for the three necessary application/configuration changes.

The Windows preset data pack explicitly includes the OGV/metadata and excludes MP4. A separate native process launched from the isolated pack directory verified those facts and played to the actual finished signal and home/music handoff, without source-folder fallback. This is data-pack validation, **not acceptance of a complete exported Windows executable**.

Headless editor import and pack export completed, but emit an existing unrelated import error for **`resources/sfx/reserve/Race_Selection_Validation.wav`**, which is not an uncompressed PCM/IEEE-float WAV; its missing imported sample is also reported during packing. It is not referenced by startup and was left untouched. The environment also emits its existing Windows certificate-store warning. These diagnostics must not be reported as a completely clean asset import/export.

The scope fixture freezes **274** existing runtime/source paths, including menu/credits, controllers, circuits, original MP4 and logo. The only approved existing runtime/config changes are `project.godot`, `export_presets.cfg` and the prepared-settings handoff in `scripts/app/application.gd`. One unrelated file, `resources/sfx/race_countdown.wav`, changed externally during the task; its before/observed hashes are recorded separately and no preservation claim is made for it. It was not edited or reverted by this implementation.

Screenshots: [letterboxed playback](../artifacts/v075_startup_letterbox.png), [centered logo in fullscreen](../artifacts/v075_startup_logo.png). Reports: [conversion](../artifacts/v075_startup_conversion.json), [native playback](../artifacts/v075_startup_native.json), [headless additions](../artifacts/v075_startup_headless.json), [task validation](../artifacts/v075_startup_validation.json), [file manifest](../artifacts/v075_startup_files.json). Fresh reruns of historical reports are stored in `artifacts/v075_startup_regression/`; original dated JSON artifacts are preserved.

```powershell
godot --headless --path . --editor --import --quit
godot --headless --path . --fixed-fps 60 --script tests/run_tests.gd
godot --path . --audio-driver Dummy --script tests/validate_startup_playback.gd
godot --path . --audio-driver Dummy --script tests/validate_menu_artwork.gd
godot --path . --audio-driver Dummy --script tests/validate_music_playback.gd
godot --headless --path . --export-pack "Windows Desktop" .godot/v075_startup/startup_assets.pck
```

Never use fixed FPS for real movie/music decoder probes. For the pack probe, launch `tests/validate_startup_pack.gd` by absolute path with `--main-pack startup_assets.pck`, using `.godot/v075_startup` as the working directory. This ensures source assets cannot satisfy missing pack contents.

## Delivery and remaining acceptance

New runtime paths: startup scene/controller and OGV/metadata. New tools/tests: converter, startup tests, native playback probe, isolated pack probe and scope fixture. Existing test preservation helpers incorporate the later explicit configuration hashes rather than rewriting old fixtures. The [manifest](../artifacts/v075_startup_files.json) enumerates every created/modified path.

Version metadata checked: `project.godot` stays **0.7.5-dev / Race Day** (entry scene changes); `export_presets.cfg` stays **0.7.5.0** (asset filters change); `scenes/hud.tscn` version text is unchanged. README startup/run/included/testing sections, technical changelog, first-person history, architecture/alpha guide, documentation index, roadmap/current policy and validation records are maintained. Manual checks **402-413** extend unchanged **1-401**.

Target-PC visual smoothness, subjective audio/transition balance, physical mouse/controller behaviour, unusual focus/close events and a complete Windows executable remain pending developer acceptance. An incompatible/corrupt replacement must be tested again after any future video change. The existing reserved WAV import error remains a separate asset issue. Remaining Race Day work and all later roadmap milestones are preserved. No Git/GitHub operation was performed. Proposed title: **v0.7.5 - Race Day**.
