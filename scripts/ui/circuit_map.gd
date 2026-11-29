class_name CircuitMap
extends Control
## The same actual Curve3D feeds selection cards and the live HUD.
var route: Curve3D
var track: TrackBuilder
var race: RaceManager
var bounds := Rect2()
var samples := PackedVector2Array()
var _line := PackedVector2Array()
var _map_scale := 0.0
var _map_origin := Vector2.ZERO
var _background := StyleBoxFlat.new()
var _markers: MarkerLayer
var _snapshot: Dictionary = {}
var _branch_samples: Array[PackedVector2Array] = []
var branch_lines: Array[PackedVector2Array] = []
var elevated: Array[PackedVector2Array] = []
const AI_MARKER_RADIUS := 3.0
const PLAYER_MARKER_RADIUS := 5.0

class MarkerLayer extends Control:
	var map: CircuitMap
	func _draw() -> void: map._draw_markers(self)

func configure(curve: Curve3D, branches: Array[Curve3D] = []) -> void:
	route = curve
	samples.clear()
	_branch_samples.clear()
	if not route: return
	_snapshot = CircuitOutline.snapshot_for(route)
	samples = _snapshot.points
	if samples.is_empty(): return
	bounds = _snapshot.bounds
	for branch in branches:
		var data := CircuitOutline.snapshot_for(branch)
		if data.is_empty(): continue
		_branch_samples.append(data.points)
		bounds = bounds.merge(data.bounds)
	bounds = bounds.grow(12)
	_update_projection()

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_background.bg_color = Color(0.02, 0.05, 0.08, 0.82)
	_background.set_corner_radius_all(8)
	_markers = MarkerLayer.new()
	_markers.map = self
	_markers.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_markers)
	_markers.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	resized.connect(_update_projection)
	_update_projection()

func _update_projection() -> void:
	_map_scale = minf(size.x / maxf(bounds.size.x, 1), size.y / maxf(bounds.size.y, 1))
	_map_origin = size * 0.5 - bounds.get_center() * _map_scale
	_line.resize(samples.size())
	for index in samples.size(): _line[index] = project(samples[index])
	branch_lines.clear()
	for branch in _branch_samples:
		var projected := PackedVector2Array()
		for point in branch: projected.append(project(point))
		branch_lines.append(projected)
	elevated.clear()
	var raised := PackedVector2Array()
	for index in samples.size():
		if _snapshot.heights[index] > _snapshot.minimum + 2.0:
			raised.append(_line[index])
		else:
			if raised.size() > 1: elevated.append(raised)
			raised = PackedVector2Array()
	if raised.size() > 1: elevated.append(raised)
	queue_redraw() # Static route changes only after configuration or resizing.

func project(point: Vector2) -> Vector2:
	return point * _map_scale + _map_origin

func _process(_delta: float) -> void:
	if is_instance_valid(race) and is_instance_valid(_markers) and is_visible_in_tree(): _markers.queue_redraw()

func _draw() -> void:
	if _line.size() < 2: return
	draw_style_box(_background, Rect2(Vector2.ZERO, size))
	draw_polyline(_line, Color("101b29"), 9, true)
	draw_polyline(_line, Color("93d6df"), 4, true)
	for line in branch_lines + elevated:
		# Raised sections draw last, with a clearance band across lower roads.
		draw_polyline(line, Color("101b29"), 9, true)
		draw_polyline(line, Color("93d6df"), 4, true)
	draw_circle(_line[0], 5, Color("ffda58"))

func _draw_markers(canvas: Control) -> void:
	if not is_instance_valid(race) or not is_instance_valid(track): return
	for record in race.competitors:
		if not record.is_player: _draw_marker(canvas, record)
	for record in race.competitors:
		if record.is_player: _draw_marker(canvas, record)

func marker_position(record: CompetitorState) -> Vector2:
	var local := track.to_local(record.kart.get_global_transform_interpolated().origin)
	return project(Vector2(local.x, local.z))

func _draw_marker(canvas: Control, record: CompetitorState) -> void:
	var radius := PLAYER_MARKER_RADIUS if record.is_player else AI_MARKER_RADIUS
	var point := marker_position(record)
	canvas.draw_circle(point, radius + (2.0 if record.is_player else 1.0), Color.WHITE)
	canvas.draw_circle(point, radius, record.primary_colour)
