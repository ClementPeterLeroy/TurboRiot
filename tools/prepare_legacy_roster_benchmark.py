"""Prepare the read-only historical visual baseline for the native benchmark.
Run from repository root: python tools/prepare_legacy_roster_benchmark.py
Writes ignored .godot files only; never modifies refs/index/worktree sources.
"""
from pathlib import Path
import json,subprocess
root=Path(__file__).resolve().parents[1]
commit=json.loads((root/'tests/fixtures/roster_integration.json').read_text())['baseline_commit']
def read(path):return subprocess.check_output(['git','show',f'{commit}:{path}'],cwd=root)
(root/'.godot/legacy_roster_visuals.gd').write_bytes(read('scripts/kart/kart_visuals.gd'))
s=read('scenes/kart.tscn').decode().replace('res://scripts/kart/kart_visuals.gd','res://.godot/legacy_roster_visuals.gd')
(root/'.godot/legacy_roster_kart.tscn').write_text(s)
