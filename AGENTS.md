# Turbo Riot maintenance policy

These user requirements apply to every development task in this project.

## Version and history

The developer-confirmed version titles are:

- v0.7.0 - Menu and Music System Update
- v0.7.1 - Character Selection & AI Roster System
- v0.7.2 - Character selection and AI identity implementation
- v0.7.3 - Race Interface
- v0.7.4 - Sound of Speed
- v0.7.5 - Race Day

The current development version is **0.7.5-dev**, Unreleased pending developer
acceptance. Preserve it unless the developer explicitly authorizes another
patch. Never infer acceptance or release from tests. The exact titles above
supersede shorthand labels in older briefs and historical maintenance notes.

At task completion, inspect project.godot, export_presets.cfg, scenes/hud.tscn,
VERSIONING.md and docs/versioning-policy.md. Keep current runtime, Windows numeric metadata and active
documentation consistent. Preserve historical implementation entries, dated
validation measurements and milestone numbering. VERSIONING.md is the detailed chronological development/release history requested
by the developer; retain the narrative from v0.1 through every subsequent patch.
CHANGELOG.md is the detailed technical change ledger; record actual changes
under the current Unreleased heading.
VERSIONING.md is written in the developer's first-person voice for external
review of game development. Preserve the developer's edits and focus on actual
implementations, challenges, decisions and bug fixes. Do not add source lists,
citations, brief/draft references, document-production commentary or descriptions
of assistant/tool collaboration to that history. Keep genuine computer-controlled
racer features and technical validation accurate; do not invent completion.

ROADMAP.md contains planned scope; docs/roadmap.md points to it.
docs/README.md indexes current guides, authoring readiness and historical evidence.
Version-format and maintenance rules belong in docs/versioning-policy.md,
not in place of the history in VERSIONING.md. A short index/audit is not a
substitute for the requested detailed historical account. Keep history and ledger
consistent; mark archived notes explicitly and rebase moved links.

Reconcile supplied drafts against source and developer-confirmed decisions.
Separate implemented, developer-reported, validated, accepted and planned work;
do not promote a Blender sandbox, kart asset name or event API into a complete
racing mode. The developer prioritized Grand Prix and rescheduled multiplayer
after it on 2026-11-30; follow ROADMAP.md for the current plan and unresolved scope.

## README and delivery

Use the plain ASCII hyphen-minus (U+002D) in all project documents, version-title
separators and proposed/draft commit messages. Never use U+2014. Preserve this
convention in future edits, including historical documents when maintaining them.

Review README.md after every completed task. Edit relevant existing sections
for actual features, version, installation, execution, configuration and useful
architecture changes. Preserve its organization and style. Avoid append-only
updates and never describe unfinished or unvalidated work as completed.
Preserve and extend the cumulative acceptance checklist; distinguish automated
results from developer acceptance. Run checks appropriate to the change.

Every completed task report must include:

- Current project version.
- Version metadata files checked or modified.
- README sections updated and changelog entries updated.
- Files created and modified.
- Tests performed and remaining issues.
- A proposed version-first release title, for example
  `v0.7.5 - Race Day`; never `feat:` or `fix:`.

## Version control

Do not perform any automated version-control operation, including Git reads,
staging, commits, pushes, tags, branch creation/deletion, releases or GitHub
operations. The developer handles all version control manually through VS Code.
Use filesystem inspection and explicit preservation fixtures for local audits.
