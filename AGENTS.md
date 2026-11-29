# Turbo Riot maintenance policy

These user requirements apply to every development task in this project.

## Version and history

The developer-confirmed version titles are:

- v0.7.0 — Menu and Music System Update
- v0.7.1 — Character Selection & AI Roster System
- v0.7.2 — Character selection and AI identity implementation
- v0.7.3 — Race Interface

The current development version is **0.7.3-dev**, Unreleased pending developer
acceptance. Preserve it unless the developer explicitly authorizes another
patch. Never infer acceptance or release from tests. The exact titles above
supersede shorthand labels in older briefs and historical maintenance notes.

At task completion, inspect project.godot, export_presets.cfg, scenes/hud.tscn
and VERSIONING.md. Keep current runtime, Windows numeric metadata and active
documentation consistent. Preserve historical implementation entries, dated
validation measurements and milestone numbering. CHANGELOG.md is the canonical
release history; record actual changes under the current Unreleased heading.
ROADMAP.md contains planned scope; docs/roadmap.md points to it.

## README and delivery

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
  `v0.7.3 — Race Interface`; never `feat:` or `fix:`.

## Version control

Do not perform any automated version-control operation, including Git reads,
staging, commits, pushes, tags, branch creation/deletion, releases or GitHub
operations. The developer handles all version control manually through VS Code.
Use filesystem inspection and explicit preservation fixtures for local audits.
