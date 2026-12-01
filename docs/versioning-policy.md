# Version metadata and maintenance policy

## Current development identity

**v0.7.5 - Race Day**, runtime **0.7.5-dev**, Unreleased pending remaining patch work and developer acceptance. The menu/credits and startup cinematic implementations are scoped separately from completion of the broader Race Day milestone.

| Source | Field or responsibility | Current value |
| --- | --- | --- |
| `project.godot` | `application/config/version` | `0.7.5-dev` |
| `project.godot` | `application/config/version_title` | `Race Day` |
| `export_presets.cfg` | Windows file/product versions | `0.7.5.0` |
| `scripts/app/project_version.gd` | Derives public version/title from project settings | `v0.7.5 - Race Day` |
| `scenes/hud.tscn` and `scripts/ui/hud.gd` | Development footer; runtime text derives from project settings | Matching version, with Development build notice when shown |

The normal menu omits only the `-dev` suffix for presentation. That does not mean the build is released. No independent menu version counter or duplicate version resource is used.

## Agreed version titles

| Version | Canonical title |
| --- | --- |
| v0.7.0 | Menu and Music System Update |
| v0.7.1 | Character Selection & AI Roster System |
| v0.7.2 | Character selection and AI identity implementation |
| v0.7.3 | Race Interface |
| v0.7.4 | Sound of Speed |
| v0.7.5 | Race Day |

Keep these exact titles in version documentation and in-game display. Short names in the supplied development-history draft are aliases, not instructions to rename accepted titles. The established v0.6.1 title remains **Circuit Selection & First Testing Grounds**; the draft's Testing Grounds & Circuit Framework describes its scope.

Use version-first release/proposed commit titles, such as **v0.7.5 - Race Day**. Do not use `feat:` or `fix:` prefixes. Documentation-only maintenance stays within the current patch unless the developer explicitly requests a different version.

Use only the plain ASCII hyphen-minus (U+002D), never U+2014, in project documents, version-title separators and proposed/draft commit messages. This is the developer's punctuation convention for all future work.

## Implementation, acceptance and release

- **Implemented:** source/assets and the applicable entry points exist. This is not necessarily race-ready, validated or released.
- **Automated validation:** a dated test run with recorded results and limitations. Preserve the version and filenames actually tested.
- **Developer-reported:** a manual result, authoring achievement or release statement supplied by the developer. Label it separately from independent automated evidence.
- **Developer-accepted:** explicit acceptance; never infer it from a test pass or completed implementation.
- **Released:** requires developer confirmation. The latest developer-reported released baseline remains **v0.3.2**; **v0.2.0** retains its accepted regression-baseline status. No release dates, tags or historical numeric metadata are fabricated.
- **Planned/unverified:** belongs in ROADMAP.md, not an implemented-release entry. The draft's **v0.6.2 Classic Grand Prix Validation** has no corresponding implementation located in this checkout. Do not create a retrospective release or change today's runtime to that label.

Versions use MAJOR.MINOR.PATCH, with `-dev` for unfinished development metadata and four-part numeric Windows metadata. Only an explicitly authorized version change updates these fields. A prior commit label, standalone Blender scene, kart named Grand Prix or event-lineup API does not establish a completed racing mode or published release. No Git history inspection was performed for this audit.

## Documentation responsibilities

Write VERSIONING.md in the developer's first-person voice, covering game implementations, technical challenges, decisions and fixes. Preserve their edits. Keep citations, source inventories, brief/draft references and commentary about producing the history out of that public-facing account. Describe actual AI opponent features accurately; do not confuse them with document-production tooling.

[VERSIONING.md](../VERSIONING.md) is the detailed chronological development/release history requested by the developer. [CHANGELOG.md](../CHANGELOG.md) retains the detailed technical change ledger and dated implementation evidence. This policy document does not replace that history. [ROADMAP.md](../ROADMAP.md) owns future priorities, including the approved Grand Prix-first/multiplayer deferral. [README.md](../README.md) describes the current product and how to run it. [docs/README.md](../docs/README.md) indexes current guides and historical evidence.

The previous mixed versioning snapshots are preserved in [the archive](../docs/archive/versioning-through-v0.7.3.md), with only relative links rebased for their new location. They are not current policy or a second release history.

At the end of every task:

1. Inspect the actual runtime/version sources above. Preserve the version unless explicitly authorized to change it.
2. Review README sections in place for actual features, installation, execution, configuration and architecture. Remove stale current-state claims; do not append a chronological work diary.
3. Update VERSIONING.md with the actual chronological milestone/patch account, retaining earlier history. Record technical changes and known limits under the current Unreleased changelog heading. Keep future work in the roadmap and preserve previous history.
4. Retain all cumulative acceptance checks (currently **1-454**) and their manual status; append stable criteria when behaviour changes. Choose checks appropriate to the task. Documentation-only audits must not present old gameplay tests as newly executed.
5. Update the documentation index when adding or reclassifying guides. Label authoring prototypes and developer reports independently of gallery/race readiness.
6. Report current version; metadata checked/modified; README/changelog changes; created/modified files; tests; remaining issues; and a version-first proposed release title.

**Version control remains manual-only.** Do not run Git commands, including reads, or perform staging, commits, pushes, tags, branch operations, releases or GitHub actions. See [AGENTS.md](../AGENTS.md).
