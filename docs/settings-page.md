# v0.7.5 - Race Day: Settings page

**0.7.5-dev / Windows 0.7.5.0**, Unreleased pending developer acceptance.

Settings now uses one fixed, equal-width VIDEO/AUDIO page following the supplied mockup: navy background/panels, electric-blue controls, compact heading and bottom-right BACK/APPLY. The generic AlphaMenu scrolling column is hidden for this page. The component itself has no scrolling; OptionButton popups retain Godot's native list behaviour. The Controls paragraph is removed.

## Existing architecture and values

`SettingsPresentation` edits the existing application draft AppSettings. TurboApplication still owns saving, navigation, display changes and dialogs. There is no second save file, bus manager or UI scaling system. The five existing resolutions, windowed/fullscreen, VSync and continuous **85-125% UI scale** remain available. UI scale stays a slider to preserve every existing selectable value.

Controls initialize from the actual settings object, including defaults or values loaded through the existing ConfigFile. The mockup's example percentages are not substituted for saved values. Root-window content scaling remains authoritative; compact spacing/type keeps both columns visible at the smallest logical viewport.

Master, Music and Sound Effects map to the existing **Master, Music, Effects** buses. Volume changes preview immediately. Each mute independently changes its icon, label and tint while leaving its slider/value intact and slightly dimmed. Master affects both child buses through their existing routing. No audio recordings or playback managers change.

## Transactions and display safety

- **Apply** saves through AppSettings and remains on the page, with a status message. Failed writes report failure without replacing the saved settings object.
- **Back / Escape / B** checks the draft. Unchanged settings return directly. Changed settings open a small discard confirmation; cancel retains the draft/preview, discard restores saved audio and returns to Home or Pause.
- **Mode/resolution Apply** previews the display and opens Keep/Revert with a **ten-second timer**. Keep saves; Revert, dialog cancellation or timeout restores the working mode/resolution. Other draft edits remain available to apply or discard. No unsafe display preview is persisted automatically.
- The requested rollback mechanism was absent in the inspected implementation and is added here. UI scale/VSync apply through the existing display method; the safety confirmation is specifically for mode/resolution changes.
- The application/timer process while the existing race subtree is paused. Leaving settings from Pause returns to Pause rather than silently resuming competition.

Keyboard and D-pad use explicit vertical focus order; video controls link right to the audio column, sliders keep left/right adjustment, and footer buttons link horizontally. Native selectors/dialogs retain their normal mouse/keyboard/controller semantics. Physical controller interaction still requires developer acceptance.

## Validation - 2026-12-01

- Complete suite **7,240 checks, zero failures**; focused Settings assertions **55/0** included above.
- Native layout/transaction probe **55/0**, including an actual **10.2-second wait** for the ten-second safety timer, fullscreen rollback and Keep/save.
- Layouts: **1920x1080, 1600x900, 1280x720, 960x540, 1024x768**, each at **0.85, 1.0 and 1.25** UI scales. All controls remain within the viewport, columns remain equal/nonoverlapping and no settings-page scrolling is introduced.
- Draft audio preview, independent mute/unmute, dirty Back/cancel/discard, Apply remaining on the page, disk reload, display confirmation and rollback pass. Existing tests retain audio bus/persistence, pause/music, races, startup and presentation regressions.
- Runtime/source preservation fixture records the two necessary existing integrations: `scripts/ui/alpha_menu.gd` and `scripts/app/application.gd`. Existing circuits, kart/AI physics, audio assets, startup, credits and home presentation are preserved.

Screenshots: [1080p](../artifacts/v075_settings_1920x1080.png), [960x540](../artifacts/v075_settings_960x540.png). Results and complete file inventory: [validation](../artifacts/v075_settings_validation.json), [files](../artifacts/v075_settings_files.json).

```powershell
godot --headless --path . --editor --import --quit
godot --headless --path . --fixed-fps 60 --script tests/run_tests.gd
godot --path . --audio-driver Dummy --script tests/validate_settings_page.gd
```

The native probe temporarily changes its own window and uses an isolated test settings path. It does not overwrite the player's settings file. Historical JSON reports are preserved; changed rerun evidence is copied into `artifacts/v075_settings_regression/`.

Manual checks **434-445** append to unchanged 1-433. Subjective readability, real speakers/headphones, physical mouse/controller navigation, monitor-specific fullscreen/resolution recovery and full executable acceptance remain pending. Headless editor import returns nonzero because the existing unsupported reserved WAV still fails import; there are no new script errors. The Windows certificate-store diagnostic is also unchanged. No Git/GitHub operations. Proposed title: **v0.7.5 - Race Day**.
