# Turbo Riot roadmap

**Current development: v0.7.5-dev - Race Day**, Unreleased pending developer acceptance. The [history](VERSIONING.md) records the complete development chronology; [CHANGELOG.md](CHANGELOG.md) retains technical entries; [version policy](docs/versioning-policy.md) owns metadata conventions and exact titles. This roadmap describes scope and priorities, not releases.

## Established milestone scope

These milestones retain their existing scope and evidence. Detailed implementation and pending acceptance belong to the changelog and [cumulative checklist](docs/testing/ACCEPTANCE_CHECKLIST.md), rather than being duplicated here.

| Milestone | Preserved scope |
| --- | --- |
| v0.1.0 - First Drive | Basic driving, input/camera, reference circuit, environment, HUD and tests. |
| v0.2.0 - Race Foundations | Developer-accepted race/countdown/checkpoints/laps/timing/results/recovery baseline; preserve its ten checks. |
| v0.3.x - Arcade Handling | Separate boundaries/runoff before terrain response; drifting, mini-turbos, boosts/pads, ramps, stable ground/jump/camera presentation and corrections. |
| v0.4.0 - Racing Competitors | Shared human/AI physics, difficulty, navigation/passing, progress/recovery, positions/results/DNF. |
| v0.5.0 - Power-Up Mayhem | Momentum exchange, shared inventory, Mushroom/Red Shell/Green Shell/Banana (5A-5D), feedback and balancing; 5E reserved. |
| v0.6.0 - Playable Alpha | Cohesive Quick Race/Time Trial application, configuration, pause/results/settings/audio. New circuit/framework work belongs to v0.6.1. |
| v0.6.1 - Circuit Selection & First Testing Grounds | Circuit gallery, two initial beta circuits without finished environments, FPS/crossing corrections, subsequent Circuit 8/Serpent Coast/City Square environments and Blender/imported sandbox work. |
| v0.7 - Game Identity | Original identity/assets, branding and presentation. v0.7.0 Menu and Music System Update; v0.7.1 Character Selection & AI Roster System; v0.7.2 Character selection and AI identity implementation; v0.7.3 Race Interface; v0.7.4 Sound of Speed (recorded driving/drift, item acquisition, collisions/recovery and bounded spatial power-up/projectile feedback). v0.7.5 Race Day includes supplied home/credits artwork, the complete two-column credits page and the native once-per-session startup cinematic, automatic circuit flyover/countdown and post-race AI driving; remaining Race Day scope/acceptance are pending. Original distribution-ready content remains required. |

The latest developer-reported released baseline remains v0.3.2. Later implementation does not establish acceptance. Current racing entry points are Quick Race and Time Trial; a complete Grand Prix mode is not implemented in this checkout.

<a id="grand-prix-first"></a>
## Grand Prix first

**Approved priority change, 2026-11-30:** prioritize Grand Prix and reschedule multiplayer after it. Major new circuit/environment expansion is paused until Classic race/cup readiness is validated. Permit only integration and fixes needed to reach that gate; do not start four additional circuits first.

| Order | Planned work | Completion gate |
| --- | --- | --- |
| 1 | Confirm the four intended Classic circuits and bring their race packages to readiness. | Each has authoritative route/checkpoints, grid/recovery, collision support, usable items and reliable full-grid races. A Blender driving sandbox alone does not pass. |
| 2 | Complete Classic Grand Prix foundations: explicit cup sequence, points/standings and correct transitions/results using the existing identity/event APIs. | A full championship can actually finish; its lineup persists; restart, abandonment and race/final results behave correctly. |
| 3 | Validate Classic end to end before content expansion. | Developer accepts all four circuits and the complete championship, with AI, checkpoints/items, high-speed presentation and performance regressions recorded. |
| 4 | Resume the deferred Deluxe expansion and other planned v0.8 content. | Expansion starts only after the Classic gate; four additional circuit identities and their acceptance scope must be confirmed. |

Classic membership is not inferred from the current four-card gallery; it awaits explicit confirmation. Authoring status and current gallery availability are listed in [the documentation index](docs/README.md#circuits-and-authoring).

The draft calls its earlier intended gate **v0.6.2 - Classic Grand Prix Validation**. No corresponding completed implementation/release was located. Preserve that proposal for traceability, not as a retrospective release or an instruction to downgrade the current runtime. Assign the next implementation patch explicitly when work begins.

## Future milestones and deferrals

| Milestone | Scope and dependency |
| --- | --- |
| **v0.8.0 - Grand Prix & Deluxe Expansion (planned)** | Grand Prix is the first priority. Validate Classic before the deferred four-circuit Deluxe expansion. The existing character-art deferral to v0.8 remains; all eight kart models exist, but additional character models are not claimed complete. Detailed sequencing is planning work. |
| **After Grand Prix - Multiplayer Foundations; version unassigned** | Preserve the former v0.8 networking scope: networking approach, synchronization and prototype. Rescheduled by the developer on 2026-11-30; no replacement version number or completed networking implementation is invented. |
| **v0.9.0 - Beta & Balancing** | Preserve performance, stability, accessibility, polish and competitive balance. Confirm the detailed multiplayer/beta schedule before assigning its rescheduled version. |
| **v1.0.0 - First Release** | Original distribution-ready content, tested builds, onboarding and packaging. No release implied by this plan. |

Legend Park and the Anemone Rift working-title prototype require catalog/race readiness if chosen for Classic. Riot Arena remains deferred. The draft's carnival/underwater artistic progress and manual lap reports are recorded as developer reports, not discarded or promoted to independent automated acceptance. Internal scene/circuit IDs remain unchanged.

Circuit 8's road/bridge/stadium/polish history and its developer-approved environmental direction remain preserved in the [stadium](docs/figure8-stadium.md) and [final-polish](docs/figure8-final-polish.md) evidence. Subsequent final-pass/release acceptance is not inferred. Grand Prix priority does not revoke previous artistic approvals.

Item 5E, extra items, shields/shockwaves, split-screen, free kart selection, persistent records/statistics and neural-network AI remain outside the current implemented scope. New content, multiplayer and character artwork must be explicitly scoped in future tasks.

## Acceptance and maintenance

Keep all **465** cumulative acceptance checks and their recorded results, including the exact v0.2.0 ten-check baseline. Add stable criteria for each behavioural patch and rerun relevant regressions; do not replace older checks. Separate source inspection, automated results and developer-reported/manual acceptance.

Actual changes belong in CHANGELOG.md; future scope belongs here. Never mark a new patch released before developer acceptance. Review README and version metadata at the end of each task; follow [the version policy](docs/versioning-policy.md) and [AGENTS.md](AGENTS.md). All automated version-control/Git/GitHub operations remain prohibited; the developer manages them manually through VS Code.
