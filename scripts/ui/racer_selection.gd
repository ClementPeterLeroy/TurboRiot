class_name RacerSelection
extends Control
signal confirmed(id: StringName)
signal cancelled
signal cue_requested(event: StringName)
var selected_id: StringName = &"rivet"
var cards: Array[Button]=[]
var focusables: Array[Control]=[]
var confirm_button := Button.new()
var back_button := Button.new()
var _margin := MarginContainer.new()
var _grid := GridContainer.new()
var _title := Label.new()
var status := Label.new()
var _entries: Array[RacerDefinition]=[]
func configure(entries: Array[RacerDefinition],id: StringName) -> void:
 _entries=entries;selected_id=id
func _ready() -> void:
 set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 add_child(_margin);_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 var column := VBoxContainer.new();column.add_theme_constant_override('separation',10);_margin.add_child(column)
 _title.text='CHOOSE RACER';_title.add_theme_font_size_override('font_size',30);_title.modulate=Color('#ffdc56');column.add_child(_title)
 status.text='Choose a racer. Their signature kart is fixed.';status.add_theme_font_size_override('font_size',16);column.add_child(status)
 _grid.columns=4;_grid.size_flags_vertical=Control.SIZE_EXPAND_FILL;_grid.add_theme_constant_override('h_separation',12);_grid.add_theme_constant_override('v_separation',12);column.add_child(_grid)
 for entry in _entries:
  var card := Button.new();card.name=entry.id;card.toggle_mode=true;card.size_flags_horizontal=Control.SIZE_EXPAND_FILL;card.size_flags_vertical=Control.SIZE_EXPAND_FILL;card.clip_contents=true;_grid.add_child(card);cards.append(card);focusables.append(card)
  var content := VBoxContainer.new();content.mouse_filter=Control.MOUSE_FILTER_IGNORE;card.add_child(content);content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);content.offset_left=10;content.offset_right=-10;content.offset_top=8;content.offset_bottom=-8
  var swatch := ColorRect.new();swatch.color=entry.primary_colour;swatch.custom_minimum_size.y=6;swatch.mouse_filter=Control.MOUSE_FILTER_IGNORE;content.add_child(swatch)
  var thumbnail := TextureRect.new();thumbnail.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;thumbnail.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;thumbnail.size_flags_vertical=Control.SIZE_EXPAND_FILL;thumbnail.mouse_filter=Control.MOUSE_FILTER_IGNORE;content.add_child(thumbnail)
  thumbnail.texture=entry.portrait
  var source := 'res://assets/ui/racers/'+(str(entry.id) if entry.kart else 'temporary')+'.png'
  if thumbnail.texture==null and ResourceLoader.exists(source):thumbnail.texture=load(source)
  if thumbnail.texture==null or entry.kart==null:
   var placeholder := Label.new();placeholder.text='Temporary visual' if entry.kart==null else 'Preview unavailable';placeholder.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;placeholder.add_theme_font_size_override('font_size',13);placeholder.mouse_filter=Control.MOUSE_FILTER_IGNORE;content.add_child(placeholder)
  for text in [entry.display_name,entry.kart_name]:
   var label := Label.new();label.text=text;label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;label.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS;label.mouse_filter=Control.MOUSE_FILTER_IGNORE;content.add_child(label)
  card.pressed.connect(func() -> void:choose(entry.id);cue_requested.emit(&'navigate'))
 var actions := HBoxContainer.new();actions.add_theme_constant_override('separation',16);column.add_child(actions)
 for button in [confirm_button,back_button]:button.custom_minimum_size=Vector2(180,44);actions.add_child(button);focusables.append(button)
 confirm_button.text='Confirm';back_button.text='Back'
 confirm_button.pressed.connect(func() -> void:cue_requested.emit(&'confirm');confirmed.emit(selected_id))
 back_button.pressed.connect(func() -> void:cue_requested.emit(&'back');cancelled.emit())
 for i in cards.size():
  cards[i].focus_neighbor_left=cards[i-i%4+posmod(i%4-1,4)].get_path()
  cards[i].focus_neighbor_right=cards[i-i%4+(i%4+1)%4].get_path()
  cards[i].focus_neighbor_top=cards[i-4].get_path() if i>=4 else back_button.get_path()
  cards[i].focus_neighbor_bottom=cards[i+4].get_path() if i<4 else confirm_button.get_path()
 confirm_button.focus_neighbor_right=back_button.get_path();back_button.focus_neighbor_left=confirm_button.get_path()
 resized.connect(_resize);_resize();choose(selected_id)
 _focus_selected.call_deferred()
func choose(id: StringName) -> void:
 selected_id=RacerRegistry.get_racer(id).id
 for i in cards.size():
  var chosen := _entries[i].id==selected_id
  cards[i].set_pressed_no_signal(chosen)
  var style := StyleBoxFlat.new();style.bg_color=Color('#263d55') if chosen else Color('#14293e');style.border_color=Color('#ffdc56') if chosen else Color('#46647b');style.set_border_width_all(4 if chosen else 1);style.set_corner_radius_all(7)
  for state in ['normal','pressed','hover','hover_pressed']:cards[i].add_theme_stylebox_override(state,style)
func _resize() -> void:
 var pad := 16 if size.x<1100 else 28
 for side in ['left','right','top','bottom']:_margin.add_theme_constant_override('margin_'+side,pad)
 var height := maxf(90,floorf((size.y-2*pad-165)/2))
 for card in cards:card.custom_minimum_size=Vector2(0,height)

func _focus_selected() -> void:
 if not is_inside_tree() or not is_visible_in_tree():return
 for card in cards:
  if card.button_pressed and card.is_inside_tree():card.grab_focus();return
