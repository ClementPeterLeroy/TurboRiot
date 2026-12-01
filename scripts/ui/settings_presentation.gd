class_name SettingsPresentation
extends Control
signal apply_requested
signal back_requested
var draft: AppSettings
var display_mode:=OptionButton.new()
var resolution:=OptionButton.new()
var ui_scale:=HSlider.new()
var vsync:=OptionButton.new()
var volumes: Dictionary={}
var mutes: Dictionary={}
var percentages: Dictionary={}
var apply_button:=Button.new()
var back_button:=Button.new()
var status:=Label.new()
var focusables: Array[Control]=[]
var panels: Array[Panel]=[]
var titles: Array[Label]=[]
var labels: Array[Label]=[]
var header: Label
var subtitle: Label
var scale_value:=Label.new()
func box(color: String) -> StyleBoxFlat:
	var style:=StyleBoxFlat.new();style.bg_color=Color(color)
	style.set_corner_radius_all(12);style.set_content_margin_all(6)
	return style
func text(value: String,parent: Node) -> Label:
	var label:=Label.new();label.text=value;label.mouse_filter=Control.MOUSE_FILTER_IGNORE
	parent.add_child(label);return label
func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var background:=ColorRect.new();background.color=Color("0e1b30");background.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(background);background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme=theme.duplicate() if theme else Theme.new()
	for state in ["normal","hover","pressed","focus"]:
		var style:=box("263f60" if state=="normal" else "315a83")
		style.border_color=Color("ffd84d" if state=="focus" else "438fd2")
		style.set_border_width_all(2 if state=="focus" else 0)
		theme.set_stylebox(state,"Button",style);theme.set_stylebox(state,"OptionButton",style)
	var rail:=box("324b67");rail.set_content_margin_all(0);rail.content_margin_top=3;rail.content_margin_bottom=3
	var fill:=rail.duplicate() as StyleBoxFlat;fill.bg_color=Color("439bf1")
	theme.set_stylebox("slider","HSlider",rail);theme.set_stylebox("grabber_area","HSlider",fill);theme.set_stylebox("grabber_area_highlight","HSlider",fill)
	header=text("SETTINGS",self);subtitle=text("TURBO RIOT · CONFIGURATION",self);subtitle.modulate=Color("a6bfd8")
	for title in ["VIDEO","AUDIO"]:
		var panel:=Panel.new();panel.add_theme_stylebox_override("panel",box("192d47"));add_child(panel);panels.append(panel)
		titles.append(text(title,panel))
	for title in ["DISPLAY MODE","RESOLUTION","UI SCALE","VERTICAL SYNC"]:labels.append(text(title,panels[0]))
	for control in [display_mode,resolution,ui_scale,vsync]:panels[0].add_child(control);focusables.append(control)
	display_mode.add_item("Windowed");display_mode.add_item("Fullscreen");display_mode.select(int(draft.fullscreen))
	display_mode.item_selected.connect(func(i:int)->void:draft.fullscreen=i==1)
	for size: Vector2i in AppSettings.RESOLUTIONS:resolution.add_item("%d × %d"%[size.x,size.y])
	resolution.select(AppSettings.RESOLUTIONS.find(draft.resolution))
	resolution.item_selected.connect(func(i:int)->void:draft.resolution=AppSettings.RESOLUTIONS[i])
	ui_scale.min_value=0.85;ui_scale.max_value=1.25;ui_scale.step=0.01;ui_scale.value=draft.ui_scale
	panels[0].add_child(scale_value);scale_value.text="%d%%"%roundi(draft.ui_scale*100)
	ui_scale.value_changed.connect(func(v:float)->void:draft.ui_scale=v;scale_value.text="%d%%"%roundi(v*100))
	vsync.add_item("Off");vsync.add_item("On");vsync.select(int(draft.vsync));vsync.item_selected.connect(func(i:int)->void:draft.vsync=i==1)
	for bus: String in ["Master","Music","Effects"]:
		labels.append(text({"Master":"MASTER VOLUME","Music":"MUSIC VOLUME","Effects":"SOUND EFFECTS"}[bus],panels[1]))
		var percent:=text("",panels[1]);percent.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT;percentages[bus]=percent
		var slider:=HSlider.new();slider.min_value=0;slider.max_value=1;slider.step=0.01;slider.value=draft.volumes[bus]
		var mute:=Button.new();mute.toggle_mode=true;mute.button_pressed=draft.muted[bus]
		panels[1].add_child(slider);panels[1].add_child(mute);volumes[bus]=slider;mutes[bus]=mute
		focusables.append(slider);focusables.append(mute)
		slider.value_changed.connect(func(v:float)->void:draft.volumes[bus]=v;draft.apply_audio();_audio_state(bus))
		mute.toggled.connect(func(v:bool)->void:draft.muted[bus]=v;draft.apply_audio();_audio_state(bus))
		_audio_state(bus)
	back_button.text="BACK";apply_button.text="APPLY"
	add_child(back_button);add_child(apply_button);add_child(status)
	apply_button.add_theme_stylebox_override("normal",box("247ed4"))
	back_button.pressed.connect(func()->void:back_requested.emit());apply_button.pressed.connect(func()->void:apply_requested.emit())
	focusables.append(back_button);focusables.append(apply_button)
	for i in focusables.size():
		var c:=focusables[i];c.focus_mode=Control.FOCUS_ALL
		c.focus_neighbor_top=focusables[posmod(i-1,focusables.size())].get_path()
		c.focus_neighbor_bottom=focusables[(i+1)%focusables.size()].get_path()
		c.focus_next=c.focus_neighbor_bottom;c.focus_previous=c.focus_neighbor_top
	# Horizontal movement between aligned columns; sliders keep left/right adjustment.
	for i in 4:focusables[i].focus_neighbor_right=focusables[4+mini(i,2)*2].get_path()
	back_button.focus_neighbor_right=apply_button.get_path();apply_button.focus_neighbor_left=back_button.get_path()
	resized.connect(_layout);_layout()
	_focus_first.call_deferred()
func _audio_state(bus: String) -> void:
	percentages[bus].text="%d%%"%roundi(draft.volumes[bus]*100)
	var muted: bool=draft.muted[bus]
	mutes[bus].text="MUTED" if muted else "MUTE"
	mutes[bus].icon=load("res://assets/ui/volume_muted.svg" if muted else "res://assets/ui/volume.svg")
	mutes[bus].modulate=Color("86bfff") if muted else Color.WHITE
	volumes[bus].modulate=Color(1,1,1,0.55 if muted else 1.0)
func rect(control: Control,at: Vector2,extent: Vector2) -> void:
	control.position=at;control.size=extent
func _layout() -> void:
	if panels.size()!=2:return
	var compact:=size.y<550
	var margin:=16.0 if compact else 28.0
	var top:=68.0 if compact else 96.0
	var foot:=60.0 if compact else 80.0
	var gap:=16.0;var width:=(size.x-margin*2-gap)/2
	var height:=size.y-top-foot
	rect(header,Vector2(margin,12),Vector2(size.x-2*margin,32));header.add_theme_font_size_override("font_size",24 if compact else 32)
	rect(subtitle,Vector2(margin,44),Vector2(size.x-2*margin,20));subtitle.add_theme_font_size_override("font_size",12 if compact else 15)
	for i in 2:
		rect(panels[i],Vector2(margin+i*(width+gap),top),Vector2(width,height))
		rect(titles[i],Vector2(14,10),Vector2(width-28,30));titles[i].add_theme_font_size_override("font_size",20 if compact else 26)
	var start:=45.0 if compact else 65.0
	var row:=(height-start-10)/4
	for i in 4:
		rect(labels[i],Vector2(14,start+i*row),Vector2(width-28,18))
		rect(focusables[i],Vector2(14,start+i*row+19),Vector2(width-28,minf(46,row-21)))
	rect(scale_value,Vector2(width-76,start+2*row),Vector2(60,18))
	row=(height-start-10)/3
	for i in 3:
		var bus: String=["Master","Music","Effects"][i]
		var y:=start+i*row
		rect(labels[4+i],Vector2(14,y),Vector2(width-94,18));rect(percentages[bus],Vector2(width-74,y),Vector2(60,18))
		rect(volumes[bus],Vector2(14,y+20),Vector2(width-28,20))
		rect(mutes[bus],Vector2(width-116,y+42),Vector2(102,minf(36,row-44)))
	for label in labels:label.add_theme_font_size_override("font_size",11 if compact else 14);label.modulate=Color("afc6dc")
	for c in focusables:c.add_theme_font_size_override("font_size",15 if compact else 20)
	rect(back_button,Vector2(size.x-margin-214,size.y-foot+16),Vector2(100,36 if compact else 46))
	rect(apply_button,Vector2(size.x-margin-104,size.y-foot+16),Vector2(104,36 if compact else 46))
	rect(status,Vector2(margin,size.y-foot+20),Vector2(maxf(100,size.x-margin*2-240),30));status.add_theme_font_size_override("font_size",14)

func _focus_first() -> void:
	if is_inside_tree():display_mode.grab_focus()
