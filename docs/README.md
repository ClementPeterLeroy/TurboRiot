# Documentation

Current development: **v0.7.5 - Race Day**, runtime `0.7.5-dev`, Unreleased
pending developer acceptance. This index distinguishes today's product, older
implementation evidence and future work; it is not another release history.

## Start here

| Document | Responsibility |
| --- | --- |
| [Project README](../README.md) | Install, play, configure and understand the current feature set. |
| [VERSIONING.md](../VERSIONING.md) | **First-person development history**, covering implementations, challenges and fixes from First Drive through every v0.7.x patch. |
| [CHANGELOG.md](../CHANGELOG.md) | Detailed technical change ledger and original dated implementation entries. |
| [Version policy](versioning-policy.md) | Current metadata, exact titles, naming, acceptance and maintenance rules. |
| [ROADMAP.md](../ROADMAP.md) | Future scope, priorities, dependencies and deferred work. |
| [Validation](validation.md) | Dated automated results and their practical limits. |
| [Cumulative acceptance checklist](testing/ACCEPTANCE_CHECKLIST.md) | All 465 permanent checks and developer-reported manual status. |
| [Maintenance policy](../AGENTS.md) | Required end-of-task documentation/delivery and manual-only version control. |

Do not infer a release from an implementation entry, version label, test pass or
asset existing on disk. v0.2.0 is developer-accepted; v0.3.2 is the latest
developer-reported released baseline recorded here. Later development work keeps
its existing pending-acceptance status.

## Current systems

- [Controls](controls.md), [application/configuration](playable-alpha.md),
  [Race Interface](race-interface.md), [Race Day menu/credits](race-day-menu.md), [startup cinematic](startup-cinematic.md), [race introduction and results](race-day-sequence.md), [fixed Settings page](settings-page.md), [City/loot contact corrections](contact-corrections.md), [shell/menu polish](shell-menu-polish.md), [consolidated audio](consolidated-audio.md), [wall/threat audio correction](wall-threat-audio.md), [recorded kart SFX](sound-of-speed.md), [item-box audio](item-box-audio.md) and [music](music.md).
- [Racer identities, selection and event lineups](racer-selection.md),
  [kart collection](kart-collection.md), [Alleycat/Sovereign](additional-karts.md),
  [asset contract](asset-contract.md) and [runtime visual integration](roster-integration.md).
- [AI competitors](racing-competitors.md), [items](power-up-mayhem.md),
  [boost/spin feedback](power-up-balancing.md) and [handling audit](v0.3.0-audit.md).

The six original kart assets are Vandal, Stardust, Grand Prix, Deep Sea, Spark
and Wildfire. Alleycat and Sovereign complete the eight-kart set. Character
identities are separate from kart asset names; all character artwork still uses
the Rivet prototype. Deep Sea is not the former Capsule concept.

Quick Race and Time Trial are implemented. Reusable event-lineup snapshots are
Grand Prix groundwork, **not** a championship controller, points system, cup
selection or completed Grand Prix. The Grand Prix kart asset is also not evidence
of a Grand Prix racing mode. See the [prioritized plan](../ROADMAP.md#grand-prix-first).

## Circuits and authoring

- [Circuit selection](circuit-gallery.md), [definitions/testing grounds](testing-grounds.md)
  and [performance correction](circuit-performance.md).
- [Circuit 8 stadium](figure8-stadium.md), [final polish](figure8-final-polish.md),
  [Serpent Coast environment](yoshi-environment.md) and [City Square](city-square.md).
- [Blender circuit workflow](blender-circuit-workflow.md) and the
  [Bikini Bottom workflow review](bikini-bottom-workflow-review.md).

| Circuit | Audited availability | Readiness boundary |
| --- | --- | --- |
| Desert Run | Playable gallery entry, internal `reference` | Reference/testing circuit; no new distribution-content approval. |
| Circuit 8 | Playable gallery entry, `figure_8` | Stadium/bridge assembly implemented; final-pass acceptance remains recorded separately. |
| Serpent Coast | Playable gallery entry, `yoshi_ds` | Coastal environment implemented; artistic/device acceptance pending. |
| City Square | Playable gallery entry, `delfino_square_ds` | Urban/harbour circuit remains beta; traffic, balancing and acceptance are separate. |
| Legend Park | Internal/unavailable `baby_park` entry; authoring scene exists | Imported prototype is not a selectable race-ready circuit. Carnival/castle direction is developer-reported. |
| Anemone Rift - working title | Bikini Bottom Blender/GLB sources and sandbox scenes exist; no gallery registration | The supplied history reports five sectors and full-lap tests. This audit confirms sandbox/recovery integration, not an accepted complete race package. |
| Riot Arena | Internal/unavailable `wario_stadium_ds` catalog entry | Deferred; no availability implied. |

Working titles do not rename internal identifiers, scenes or Blender masters.
Intended Classic cup membership is a planning decision, separate from the four
currently selectable circuits. It must be confirmed before cup integration.

## Historical evidence

Dated feature guides describe their delivery-time scope; older uses of "current"
do not supersede the current README or [version policy](versioning-policy.md). Existing test reports keep
their original names, measured values and version labels. They are evidence,
not a second source of release status.

- [Archived versioning notes](archive/versioning-through-v0.7.3.md) retain the
  previous mixed historical snapshots, with relative links rebased.
- [Ground-contact investigation](vertical-stability.md),
  [v0.4 audit](v0.4.0-audit.md), [v0.5 audit](v0.5.0-audit.md) and
  [earlier documentation maintenance](version-maintenance.md) remain historical.
- The development-history draft's alternate labels and v0.6.2 milestone
  are included and reconciled in the [full chronological history](../VERSIONING.md).

Documentation audits and this history reconstruction use filesystem/source inspection and check
links, metadata, preserved records and unchanged runtime files. It does not
constitute a new gameplay test run or manual acceptance.
