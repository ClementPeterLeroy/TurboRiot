# Archived versioning notes through v0.7.3

Historical snapshot preserved on 2026-11-30. This is not current policy or a
second release history. Read [VERSIONING.md](../../VERSIONING.md) for current
metadata/conventions and [CHANGELOG.md](../../CHANGELOG.md) for implementation
history. Statements such as "current" or older repository inspections below
refer to their original dated context; no Git inspection was performed for this
documentation audit. Original prose, tables, identifiers and values are retained;
relative link targets are rebased for this archive's location. The developer's
2026-11-30 punctuation instruction also normalizes U+2014 to ASCII hyphens;
version identifiers, recorded values and acceptance statements are retained.

---

# Versioning

The established MAJOR.MINOR.PATCH convention, development suffix and numeric four-part Windows format are preserved.

## Current: v0.7.3-dev - Race Interface

2026-11-29. **Unreleased, pending developer acceptance.** Project metadata uses `0.7.3-dev`, with authoritative `application/config/version_title="Race Interface"`. Windows file/product versions are `0.7.3.0`. ProjectVersion derives the player-facing **v0.7.3 - Race Interface** label by removing only the development suffix for presentation; that label does not declare a release. The HUD's testing footer retains an explicit development notice.

This patch changes race HUD/menu presentation and the human inventory's two-second reveal/use gate. Timing, lap/progress rules, roster assignment, physics, AI and assets are preserved. Cumulative manual criteria extend through 340. [Implementation and validation](../../docs/race-interface.md).

## Development history and maintenance

The developer-confirmed titles are:

- **v0.7.0 - Menu and Music System Update**
- **v0.7.1 - Character Selection & AI Roster System**
- **v0.7.2 - Character selection and AI identity implementation**
- **v0.7.3 - Race Interface**

These supersede earlier shorthand titles without declaring any release accepted. Original implementation notes and measured artifacts remain preserved. The six-kart production record and later Alleycat/Sovereign additions remain intact. See [CHANGELOG.md](../../CHANGELOG.md) for actual changes and [AGENTS.md](../../AGENTS.md) for the ongoing maintenance policy.

After every task, inspect version metadata and review README sections in place. Keep actual additions, fixes and limitations under the current Unreleased changelog heading; preserve previous entries. Use version-first release/proposed commit titles, never conventional prefixes. Report current version, metadata, README/changelog changes, created/modified files, tests, limitations and a proposed version-first title. No automated Git commands or GitHub operations are permitted; the developer manages all version control manually in VS Code.

The following v0.6.1 version fields and audit paragraphs are preserved as **historical snapshots**, superseded for current runtime metadata by the paragraph above.

## v0.6.1 - Circuit Selection & First Testing Grounds

This version adds circuit selection and **two new beta test circuits: Figure-8 Circuit and GCN Yoshi Circuit (DS)**, alongside the existing reference circuit. Their initial delivery contained playable greybox layouts **without finished environments or scenery**. The subsequent Figure-8 bridge/grandstand/environment assembly stays within this same Unreleased version, pending developer/artistic acceptance; Yoshi subsequently gains its coastal garden environment within the same version, also pending developer/artistic acceptance. Their beta status describes testing maturity, not a published beta release.

The same v0.6.1 patch includes the **racing FPS-drop correction**, optimizing flat-road collision and minimap rendering, plus the Figure-8 crossing collision correction. See [performance results](../../docs/circuit-performance.md) and [Testing Grounds](../../docs/testing-grounds.md). Runtime identity remains **0.6.1-dev**, Windows metadata **0.6.1.0**, Unreleased pending developer acceptance.

Current Circuit 8 work includes [road reconstruction A](../../docs/figure8-road-reconstruction.md) and the [stadium environment](../../docs/figure8-stadium.md), within this same version. The developer approved its environment reconstruction/artistic direction, then requested [official arch branding and two speed pads](../../docs/figure8-final-polish.md). Those localized improvements are implemented; previous assembly and road study remain archived. Cumulative checks reached 213 with the gallery; City Square extends them below. No release acceptance is implied.

## Version conventions and history

City Square's subsequent local transition pass stays **0.6.1-dev / 0.6.1.0**, Unreleased. It adds manual criteria **255-262**, preserving 1-254 and earlier history. Only the two requested transitions are reopened, including explicitly authorized local garden paving; no milestone is advanced. See [local transitions](../../docs/city-square-transitions.md).

City Square's final architectural correction remains **0.6.1-dev / 0.6.1.0**, Unreleased. Closed source roofs and local entrance setbacks extend manual criteria through **254**, preserving checks 1-244 and all historical version entries. Road and gameplay features are frozen. See [architecture and acceptance](../../docs/city-square-architecture.md).

City Square's annotated structural pass also remains **0.6.1-dev / 0.6.1.0**, Unreleased: targeted dock, architecture, staircase and garden edits preserve the horizontal layout and approved house models. Manual criteria now extend through **244**. This does not advance the decoration pass, roadmap numbering or acceptance status. See [structural refinements](../../docs/city-square-structure.md).

City Square feedback corrections retain **0.6.1-dev / 0.6.1.0**. Approved house designs are preserved; widened streets, contact/editor hardening and broader checkpoints add manual checks **222–228**, without accepting or releasing the construction patch. See [feedback correction](../../docs/city-square-feedback.md).

City Square initial construction is another **0.6.1-dev** increment, not a new release. The original delivery's two beta circuits remain historical; the gallery now includes City Square as a fourth playable circuit, with authored environment assets and shared branch support. See [implementation and outstanding timing/AI limits](../../docs/city-square.md). Cumulative manual checks extend through **221**, pending acceptance.

| Location | Current value | Meaning |
| --- | --- | --- |
| `project.godot`, application config/version | `0.6.1-dev` | Current unaccepted development milestone |
| Race HUD footer | `v0.6.1-dev - Testing Grounds` | Same development identity |
| Windows file/product resource version | `0.6.1.0` | Numeric export metadata, not release acceptance |
| Windows file description | `Testing Grounds (Development)` | Explicit development status |
| ROADMAP.md | v0.6.1 current development | Preserved milestone sequence/scope |
| CHANGELOG.md | v0.6.1-dev under Unreleased | Actual changes pending developer review |

The developer identifies **v0.3.2** as the latest released baseline. Read-only repository inspection found HEAD `96934a4` named v0.3.2, earlier v0.3.1/v0.3.0-dev commits, and no local tags. Baseline metadata still used `0.3.0-dev` / `0.3.0.0`; those actual historical identifiers and prior changelog wording remain documented. This patch adds a v0.3.2 baseline note without fabricating a tag, release date or retroactive numeric version. See [the audit](../../docs/v0.4.0-audit.md).

The accepted v0.2.0 ten-check history remains preserved. A later release label does not reconstruct granular manual check results. All prior regression checks, including v0.3.2 high-speed presentation, remain required for v0.5.0, followed by item criteria 66-90. No current-version manual acceptance is inferred from automated completion.

Versions use MAJOR.MINOR.PATCH. The agreed 0.x milestones are preserved through v1.0.0. Keep unfinished milestone work under **Unreleased** with `-dev` in the project/HUD. Only developer approval can accept a release and remove that suffix. Future corrections can use the patch component without silently advancing milestone scope.

Keep metadata, HUD, export preset, README and changelog consistent when changing versions. Historical validation reports and baseline descriptions retain the version they actually tested. A successful automated run or completed implementation does not mean the developer has accepted or published a release.

Codex must not stage, commit, push, tag, create releases or perform GitHub actions for this patch. The developer handles Git through VS Code.

The v0.4.0 implementation and its original Unreleased changelog record are preserved. Local history now includes `0d69490` (v0.4.0); a commit title alone does not establish manual acceptance or publication. Only 5A-5D are active; 5E remains reserved. See [v0.5 audit](../../docs/v0.5.0-audit.md).

The v0.6.0 patch keeps these conventions unchanged and updates only the current development identity to `0.6.0-dev` / `0.6.0.0`. v0.6.1 is roadmap work only. Local history now includes `a31ff9f` (v0.5.0) and `e22a2f2` (v0.5.1); their runtime metadata remained 0.5.0-dev. These commit labels do not establish acceptance or retroactively rename the recorded development entries. Current regression criteria are 1-119; v0.4/v0.5 and v0.6 acceptance remain pending.

Current patch: **v0.6.1-dev - Circuit Selection & First Testing Grounds**, Windows `0.6.1.0`, Unreleased pending developer acceptance. HEAD at audit was `1d97794` (v0.6.0); commit names do not establish a release. The preceding v0.6.0 paragraph records its historical patch scope. Current cumulative checks are 1-213. See [Testing Grounds](../../docs/testing-grounds.md).

The visual circuit-selection gallery also remains within v0.6.1-dev: player-facing names/previews/navigation change, while circuit IDs, content and race loading remain unchanged. See [gallery design and evidence](../../docs/circuit-gallery.md).
