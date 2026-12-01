# v0.7.4 - Item Box Audio Integration

The current [consolidated audio overview](consolidated-audio.md) covers the complete v0.7.4 event/asset map and later collision/recovery/projectile integration. This guide preserves its focused implementation and dated results; its engine/drift or item-box code remains unchanged by consolidation.

Part of **v0.7.4 - Sound of Speed**, runtime **0.7.4-dev**, Windows **0.7.4.0**. Unreleased pending developer acceptance. This continuation adds presentation audio; reward selection, eligibility, box collision/respawn, inventory ownership, item use and AI timing retain their existing rules.

## Existing recordings

| Existing file in `resources/sfx/` | Format | Duration | Playback gain before existing bus settings |
| --- | --- | ---: | ---: |
| `item_box_break.wav` | Stereo PCM16, 44.1 kHz | 0.359342 s | -7 dB |
| `scrolling_item_box.wav` | Stereo PCM16, 44.1 kHz | 0.404082 s | -16 dB |
| `item_box_confirmation.wav` | Stereo PCM16, 44.1 kHz | 0.411406 s | -4 dB |

The table reflects the developer-edited source revisions inspected during the onset adjustment; the earlier integration measurements retain their historical context in validation records. Current playback uses +3 dB more break gain (-7 dB) and a configurable **14.8 ms** start offset, skipping the quiet lead-in near a low-amplitude stereo crossing. The trigger still occurs only on successful pickup. All three files and their import settings are unchanged. No new/replacement sound is generated. Effects and Master settings control these recordings; Music remains independent. Confirmation has more gain than ticks. Final listening balance still needs review with engine, drifting and both racing themes.

## Collection and local ownership

LootBox's existing successful pickup path now emits `ItemSystem.box_collected(kart, at)` after assigning the predetermined item and hiding the collected box. It does not change eligibility, selection, collision, respawn or the existing feedback event. Failed/held-item/duplicate overlaps never emit a successful collection notification.

AudioDirector owns one reusable **ItemBoxAudio** alongside the existing KartAudio. It binds once to the human kart, its inventory and HUD ItemSlot. Kart identity and the inventory's monotonically increasing collection count gate the sequence; AI pickups and repeated notifications cannot start it. The previous generic pickup tone is excluded from the director's item-feedback callback, preventing a second pickup sound. Other item-use/hit/collision cues retain their existing route. AI pickups do not play this local box/roulette sequence; no AI acquisition/use rules are changed.

The component has exactly **three fixed players** on Effects: a spatial AudioStreamPlayer3D for the break, plus one non-spatial tick and one confirmation player. The break is positioned at the actual box, with unit size 12 m, maximum distance 64 m and conservative panning. The kart's chase camera provides the normal listener. No nodes or scene-tree searches are created per tick; binding resolves the existing HUD once.

## Visual-authoritative roulette

ItemSlot still projects the inventory's already selected reward and existing reveal clock. Its visual `cycle_index()` is the only scrolling schedule. Initial tuning uses 90 ms changes until 1.2 s, then 150 ms until 1.65 s and 300 ms until the existing final image at 1.9 s. The existing inventory use gate remains **2.0 s**, and AI reveal duration remains zero. This is cosmetic cadence tuning, not reward/use timing.

After assigning the displayed icon, ItemSlot emits `displayed_item_changed(item, collection)` only when a different scrolling identity is actually displayed. ItemBoxAudio plays one tick with pitch 0.985-1.015. The 404 ms recording is longer than the scrolling intervals, so the same voice stops before retriggering; it never stacks tick tails. There is no independent audio timer or replay of images skipped during a slow rendered frame. Multiple refreshes of the same icon do not duplicate ticks.

At the existing final visual reveal, ItemSlot first assigns the predetermined reward's icon and then emits `reward_revealed(item, collection)` once. Audio checks the armed collection, held item and actual icon, stops ticking and plays one confirmation. Landing on that same icon by chance while scrolling does not count as the final reveal. The initial icon is an actual display change from empty and receives one tick; the final reveal receives confirmation instead of a tick.

KartInventory's new `presentation_cancelled` signal distinguishes explicit cancellation/clearing from natural countdown completion. It only notifies observers; inventory values, selection and usage rules are unchanged. ItemSlot records canceled collection IDs so cancellation before the first render cannot become a false success. ItemBoxAudio listens to cancellation, recovery and race state; it does not choose, reroll, grant, consume or delay any item. All item references come from the existing catalog and inventory, without item-specific audio branches.

## Pause and cleanup

The existing application freezes the world, inventory clock and ItemSlot updates on pause. ItemBoxAudio suspends its active transports, then resumes without replaying the current icon. Race finish, recovery, inventory clearing, explicit reveal cancellation, restart, unbind and menu return stop the obsolete sequence. Old signals are disconnected before scene disposal. Standalone F6 uses the same AudioDirector integration; AI-only and Time Trial do not start a human box sequence.

## Verification

2026-12-01, Godot 4.7.2 stable/Windows Compatibility:

- Full suite: **4,906 checks, zero failures**, including **451 item-audio/preservation checks**. The new scenarios use real eligible LootBox pickups, six separate AI collections, duplicate/held-item rejection, actual visual changes, predetermined rewards, pause, explicit cancellation, recovery, completion, restart/menu disposal and skipped rendering updates.
- Deterministic observed scrolling intervals are approximately **90 / 150 / 250 ms** in the sampled phases. The final phase has a 300 ms nominal rate; its boundary and the retained 1.9 s final image produce a 250 ms last observed change interval. There is no independent tick cadence.
- Native real-time mixer/visual probe: **14 checks, zero failures**, full human/six-AI field, one break, **18 ticks**, one confirmation. It checks actual recorded playback, spatial world ownership, held tick decoder position through pause, one-voice tick playback, final icon/confirmation and retained engine/music transports. Sampled combined Master peak is **0.186** at isolated default settings, below clipping; this does not certify every simultaneous event/user gain setting.
- Unchanged engine/drift native probe: **59/0**. Unchanged music probe: **1,983/0** (frame-polled counts vary). Read-only Blender roof/locality audits: **114/0 and 115/0**. Headless editor import passes. All source recordings, engine/drift implementation/profile, music, kart physics, AI, circuit geometry and version metadata remain hash-identical.

Run from the project directory, substituting your Godot executable:

```powershell
godot --headless --editor --path . --import
godot --headless --path . --fixed-fps 60 --script tests/validate_item_box_audio.gd
godot --headless --path . --fixed-fps 60 --script tests/run_tests.gd
godot --path . --audio-driver Dummy --script tests/validate_item_box_playback.gd
```

Do not use fixed FPS for the native probe. It waits for the real racing-music transport after full-grid loading, then exercises real-time decoding with an isolated settings file. It moves one test-instance box beside the stationary kart and invokes its real collection method; these are scripted acquisition captures, not manually completed race evidence.

Native captures: [collected](../artifacts/v074_item_box_collected.png), [scrolling](../artifacts/v074_item_box_scrolling.png), [revealed](../artifacts/v074_item_box_revealed.png). Reports use `artifacts/v074_item_box_*.json`, `v074_items_*.json`; older reports retain their original measurements. The existing Windows certificate-store warning remains unrelated.

Manual checks **357-366** extend the unchanged **1-356** baseline. Listen through the sequence while driving, with rapid/final charge, items and normal/final-lap music; review subtlety, cut-off tick tails, spatial clarity and pause behaviour. Physical device latency, perceptual balance, prolonged full-grid play and exported-build listening remain pending. No release is claimed and no version-control operation is performed.

## Files and scope

The [complete file manifest](../artifacts/v074_item_box_files.json) includes created/modified paths, generated Godot UIDs, tests, documentation, screenshots and reports.

- New runtime file: `scripts/audio/item_box_audio.gd`.
- Five modified integration/presentation files: `scripts/audio/audio_director.gd`, `scripts/items/item_system.gd`, `scripts/items/loot_box.gd`, `scripts/items/kart_inventory.gd`, `scripts/ui/item_slot.gd`. The empty-item marker also uses the project's plain hyphen convention.
- New tests/fixture: `tests/item_box_audio_tests.gd`, `validate_item_box_audio.gd`, `validate_item_box_playback.gd`, `fixtures/item_box_audio_scope.json`. Existing runner and explicit scope helpers/audits accept these five reviewed changes without replacing historical fixtures.
- README features/dependencies/testing, first-person VERSIONING continuation, current Unreleased CHANGELOG, audio guide/index, validation, version-policy/roadmap checklist counts and cumulative criteria updated. No milestone or version advancement.
