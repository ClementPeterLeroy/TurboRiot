# v0.7.2 - Character selection and AI identity implementation: maintenance

2026-11-29. **Historical v0.7.2-dev maintenance record, not a release.** The developer subsequently supplied the exact canonical titles in [VERSIONING.md](../VERSIONING.md); current runtime development is v0.7.3.
This task corrects development classification and documentation; it changes no
gameplay or asset content. Actual changes are recorded in the canonical
[changelog](../CHANGELOG.md), rather than a separate release history here.

## Version and documentation

- `project.godot`: 0.7.2-dev. The application menu reads this setting directly.
- `export_presets.cfg`: file/product versions 0.7.2.0 and development description.
- `scenes/hud.tscn`: development footer matches the project version.
- `VERSIONING.md`: current identity, developer-confirmed sequence and maintenance policy.
- README: reviewed introduction, Open and play, Included, Project structure,
  Tests and maintenance information. Integrated the existing music and kart
  collection paragraphs into the feature section; documented saved selection,
  all eight actual kart models, prototype character art and absent Grand Prix UI.
- Changelog: current v0.7.2 Unreleased heading and maintenance entry; grouped
  the existing six-kart and initial identity/menu records under the supplied
  v0.7.1/v0.7.0 development classifications, preserving their dated evidence.
- Preserved all 320 cumulative manual checks and dated measurement artifacts.
  Earlier captures used the 0.7.1-dev selection label; the guides state that
  explicitly rather than claiming those captures used the corrected metadata.
- Root AGENTS.md records the maintenance, delivery and manual-only version-control
  rules for subsequent tasks. README and VERSIONING.md link to that policy.

## Files for this maintenance task

Created:

- `AGENTS.md`
- `tests/fixtures/version_maintenance.json`
- `docs/version-maintenance.md`
- `artifacts/v072_version_maintenance.json`

Modified:

- `project.godot`, `export_presets.cfg`, `scenes/hud.tscn`
- `README.md`, `CHANGELOG.md`, `VERSIONING.md`, `ROADMAP.md`
- `docs/roadmap.md`, `docs/racer-selection.md`, `docs/additional-karts.md`
- `docs/kart-collection.md`, `docs/validation.md`
- `docs/testing/ACCEPTANCE_CHECKLIST.md`
- `tests/selection_scope.gd`, `tests/racer_selection_tests.gd`
- `tests/additional_karts_tests.gd`
- `tests/audit_city_architecture.py`, `tests/audit_city_transitions.py`

The new scope fixture records before/after hashes for exactly the three metadata
files. Existing fixtures remain unchanged. The preservation checks and City
audits recognize this later authorized scope; City audit output names now use
v072 so future runs preserve older reports.

## Validation and limitations

Godot 4.7.2 headless editor import passed. Metadata, documentation links,
acceptance-check numbering passed **244 checks, zero failures**; both Python
audit helpers passed syntax validation. The full cumulative Godot rerun passed **3,523 checks, zero failures**.
Its first run found only three stale metadata-hash expectations; those now use
the explicit maintenance scope without relaxing any gameplay/asset checks.

No new manual acceptance, exported-build test, artwork review or gameplay
feature is claimed. Character artwork still uses the Rivet prototype and actual
Grand Prix sequencing/points UI remains absent. The environment's known Windows
certificate-store warning is unrelated to the metadata change. No Git commands
or GitHub operations were performed.

Historical proposed title, corrected to the developer's wording: **v0.7.2 - Character selection and AI identity implementation**.
