# v0.7.5 - Shell protection and home-menu safe areas

**0.7.5-dev / Windows 0.7.5.0 / Race Day**, Unreleased pending developer acceptance. Both authorized refinements are included; unrelated screens, artwork, circuits, kart physics and AI difficulty are preserved.

## Red-shell targeting and player input

ItemSystem validates that the selected opponent belongs to the field, has an active RACING session, is not DNF, is driving and remains on the competitive collision layer. Initial acquisition keeps the existing nearest-ahead cone, range and obstruction rules. An opponent being ahead does not itself make that opponent invalid.

ItemActor retains the one selected target while eligible. No target, target removal/finish, loss of racing eligibility or planar tracking range causes a permanent green-fallback latch. The target is cleared and never reacquired. Both modes use the existing movement/swept-collision implementation; fallback uses the existing green definition for speed, lifetime and bounce limit. Wall reflection/destruction runs through the same green branch. The red appearance/identity and existing hit tuning remain unchanged. Owner-finish cleanup still expires owned projectiles; target-finish cleanup now switches to fallback instead of destroying the shot.

PlayerInput checks the existing rotational hit state, including its control-recovery tail. A red/green shell press during that state is suppressed and latched until button release. It never reaches inventory activation, does not consume the item and cannot fire automatically when recovery ends. A fresh press after restored control is immediately eligible. AIInput and the direct ItemSystem activation API remain unchanged for AI usage. No separate timer, inventory schema or cooldown is introduced.

## Menu refinement

| Property | Previous | Current |
| --- | --- | --- |
| Standard button minimum height | 48 | 43 |
| Compact button minimum height | 34 | 31 |
| Standard vertical gap | 10 | 8 |
| Compact vertical gap | 5 | 4 |
| Version position | Bottom-right | Bottom-left, aligned with content margin |

Button fonts remain 23/18, widths/alignment and all colours, borders, corner radii and focus highlights remain unchanged. Only vertical style padding follows the reduced height. Logo sizing/proportions/positioning and the shared outer margins remain unchanged.

A bounded, responsive spacer belongs to the left button column. It reserves lower breathing room from available logical height without resizing the shared right-side showcase. The kart model/preview/rotation implementation is byte-preserved. The footer version remains configuration-derived, with its existing font/outline and a small bottom offset. No new visual assets are introduced.

## Verification - 2026-12-02

- Full Godot suite: **7,321 checks, zero failures**.
- Native shell/menu probe: **59 checks, zero failures**.
- Menu layout: all five supported resolutions at **0.85, 1.0 and 1.25 UI scale**. Six controls fit; the final button stays above the conservative lower safe-area limit, and the version aligns with the left margin.
- Shell cases include valid lock, no eligible opponent, target finish, permanent green fallback, actual swept wall reflection and translated trajectory equality against a green shell. Retained existing item tests cover bounded homing, impact, bounce limits and expiry.
- Player cases cover both shells during spin, held rejection through recovery, fresh-press rearming and normal drift/boost input. Existing inventory/cooldown and AI regressions remain in the full suite.
- The legacy shell fixture now assigns a locked target before the actor enters the tree, matching the actual launch API. It no longer silently assigns a new target after a no-target launch.

| Resolution | Before | After |
| --- | --- | --- |
| 1280x720 | [Before](../artifacts/v075_menu_before_1280x720.png) | [After](../artifacts/v075_menu_after_1280x720.png) |
| 1920x1080 | [Before](../artifacts/v075_menu_before_1920x1080.png) | [After](../artifacts/v075_menu_after_1920x1080.png) |

These are native captures. Preview rotation naturally advances between capture runs; its behaviour was not modified. No separate external screenshot was attached to the menu request, so captures of the existing project menu establish the visual baseline.

Run `tests/validate_shell_menu.gd` natively to refresh captures, or headlessly at fixed 60 FPS for deterministic checks. Full results and files: [validation](../artifacts/v075_shell_menu_validation.json), [manifest](../artifacts/v075_shell_menu_files.json). Historical JSON reports are preserved, with changed reruns archived in `artifacts/v075_shell_menu_regression/`.

Headless import retains the existing reserved-WAV/certificate-store diagnostics. Physical-controller feel, subjective balance/safe areas and a full target-device executable remain pending acceptance. No release/version advance or Git/GitHub operations. Current metadata checked: project.godot, export_presets.cfg, scenes/hud.tscn, VERSIONING.md and docs/versioning-policy.md. README, changelog, first-person history and cumulative manual checks **455-465** are maintained. Proposed title: **v0.7.5 - Race Day**.
