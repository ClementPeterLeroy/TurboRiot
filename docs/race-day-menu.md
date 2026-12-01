# v0.7.5 - Race Day: menu and credits

**0.7.5-dev / Windows 0.7.5.0**, player-facing **v0.7.5 - Race Day**. This implements the initial menu/credits slice. Remaining Race Day work, artistic/device acceptance and release are pending.

## Supplied assets and preserved content

| Source | Use |
| --- | --- |
| `resources/px/main_UI_Background.png` | General/home menu artwork |
| `resources/px/credit_UI_background.png` | Dedicated credits artwork |
| `resources/credit.txt` | Authoritative Creation and Third-Party Software headings/content |

Both PNGs are **1672x941** and retain their original bytes. Filenames and compositions identify their intended screens. MenuArtwork uses TextureRect's aspect-preserving centered **KEEP_ASPECT_COVERED** mode: it fills the viewport by scaling/cropping rather than stretching. No tint, replacement image, shader or extra screen overlay is applied. The existing official logo, six menu options, focus style and kart showcase remain. Home spacing respects the supplied artwork's frame, and the version label has a small contrast outline over its checkered corner.

The old runtime credits were a generic embedded placeholder. The existing `credit.txt` contains the complete two-section content requested here; the new page displays it directly. All names, wording, copyright, original-content entries, full software disclaimer and Blender/independence acknowledgements are preserved. No new credit is invented. Source headings are kept as **Creation** and **Third-Party Software**.

## Layout and interaction

CreditsPresentation puts Creation on the left and Third-Party Software on the right, top-aligned. The 43/57 width allocation gives the longer software section useful wrapping space while retaining consistent headings, body type and margins. CreditsCopy renders the original blank-line-separated paragraphs with controlled 6/10-unit spacing. The source text remains intact; blank lines do not each consume a full body-text line. Body size is **18 logical units**, or **16** in the compact layout, rather than reducing all text until it fits.

Paragraphs wrap at the actual column width and are measured after shaping; no scrolling, pagination, truncation or maximum-line limit hides entries. Layout settles on text/font/viewport changes, then stops processing. The native tests verify every rendered paragraph's rectangle as well as total content height, catching clipping rather than relying only on source text existing.

AlphaMenu keeps the existing page lifecycle, focus graph and Back-button callback. Credits have one ordinary focusable Back button; the existing Escape/Pad B route returns home. Home still has the same six destinations and showcase mappings. Configuration, settings, racer/circuit selection, pause, race HUD/presentation, music, SFX and gameplay keep their implementation. Only the static HUD footer's version text changes with metadata.

The Windows export include filter explicitly includes `resources/credit.txt`, because loading a plain text file through FileAccess does not make it an imported resource. Existing exclusions and resource export mode remain unchanged. The two imported textures follow the normal resource export path.

## Validation and screenshots

2026-12-01, Godot 4.7.2 stable/Windows Compatibility:

- Headless editor import and full suite: **6,775 checks, zero failures**.
- Focused native menu/credits validation: **943/0**. All five supported resolutions (**1920x1080, 1600x900, 1280x720, 960x540, 1024x768**) at UI scales **0.85, 1.0, 1.25**; also actual native fullscreen. Both sections, complete source/rendered wording, paragraph bounds, backgrounds, Back focus/navigation and music continuity pass.
- Unchanged native music PCM/loop/pause probe: **1,603/0**. Frame-polled counts vary with scheduling.
- Windows data-pack export succeeds. Separate packed-asset and packed-application smoke runs load the unchanged credits text and both artwork textures, open the real credits page and verify its content/layout. This validates data packaging, not an accepted Windows executable or device release.
- **451 existing runtime/resource files** are hash-preserved, including audio, physics, AI, circuits, credit source and both images. Only six pre-existing UI/application/metadata paths are approved to change. Historical fixtures and reports retain their original measurements.

Screenshots:

- [General menu, 1920x1080](../artifacts/v075_home_1920x1080.png)
- [Complete credits, 1920x1080](../artifacts/v075_credits_1920x1080.png)
- [Complete credits, 1280x720](../artifacts/v075_credits_1280x720.png)

```powershell
godot --headless --editor --path . --import
godot --headless --path . --script tests/validate_menu_artwork.gd
godot --path . --audio-driver Dummy --script tests/validate_menu_artwork.gd
godot --headless --path . --fixed-fps 60 --script tests/run_tests.gd
```

The native runner refreshes the requested screenshots and tests fullscreen without saving display settings to the normal player profile. Reports: `artifacts/v075_menu_headless.json`, `v075_menu_native.json`, `v075_menu_music_regression.json` and `v075_menu_packaging.json`; logs/temporary pack under ignored `.godot/v075_menu/`. Fresh reruns of old reports are saved separately under `artifacts/v075_menu_regression/` before restoring the historical originals. The existing certificate-store warning remains unrelated.

Manual checks **393-400** append to unchanged 1-392. Artistic/readability review, physical-controller/device testing and an exported executable remain pending. The 1080p and 720p captures are native validation evidence, not developer acceptance. Revalidate fit after adding future credits; the page never abbreviates attribution text automatically. At this menu-only validation stage no introduction was implemented. The subsequent [startup cinematic implementation](startup-cinematic.md) adds the launch experience; countdown/results redesign and remaining patch work are still pending.

## Files and versioning

New reusable UI components: `scripts/ui/menu_artwork.gd`, `credits_presentation.gd`, `credits_copy.gd`. Integration: `home_presentation.gd`, `alpha_menu.gd` and the existing `TurboApplication.show_credits()` body only. Existing input/navigation callbacks and other application methods retain their source.

Version/export metadata: `project.godot` (`0.7.5-dev`, Race Day), `export_presets.cfg` (`0.7.5.0` file/product versions, description and plain-text include) and `scenes/hud.tscn` (version footer). ProjectVersion remains the single configuration-derived presentation helper. Prior v0.7 titles/history are retained; moving development forward does not accept or release v0.7.4.

README/versioning/changelog, roadmap/current index/policy, validation and cumulative criteria are updated. The [complete file manifest](../artifacts/v075_menu_files.json) lists new/modified paths and evidence. No Git/GitHub operations. Proposed title: **v0.7.5 - Race Day**.
