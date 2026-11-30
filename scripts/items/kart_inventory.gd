class_name KartInventory
extends Node
signal presentation_cancelled
enum PresentationState { EMPTY, ROLLING, HELD }
# Zero for AI/default inventory. The local race HUD configures its reveal delay.
var reveal_duration := 0.0
var reveal_remaining := 0.0
var held: ItemDefinition
var latched := true
var cooldown := 0.0
var collected := 0
var used := 0

func _ready() -> void:
	get_parent().reset_performed.connect(clear)

func clear() -> void:
	presentation_cancelled.emit()
	reveal_remaining = 0.0
	held = null
	latched = true
	cooldown = 0

func pickup(definition: ItemDefinition) -> bool:
	if held or not definition or not get_parent().driving_enabled: return false
	held = definition
	reveal_remaining = reveal_duration
	collected += 1
	return true

func request(pressed: bool, delta: float) -> bool:
	if get_parent().driving_enabled:
		reveal_remaining = maxf(0.0, reveal_remaining - maxf(delta, 0.0))
	else:
		cancel_reveal()
	cooldown = maxf(0, cooldown - delta)
	var rising := pressed and not latched
	latched = pressed
	return rising and held != null and not is_revealing() and cooldown == 0 and get_parent().driving_enabled

func consume() -> void:
	cancel_reveal()
	held = null
	cooldown = 0.35
	used += 1

func is_revealing() -> bool:
	return held != null and reveal_remaining > 0.0

func presentation_state() -> PresentationState:
	if held == null: return PresentationState.EMPTY
	return PresentationState.ROLLING if is_revealing() else PresentationState.HELD

func cancel_reveal() -> void:
	if reveal_remaining > 0.0: presentation_cancelled.emit()
	reveal_remaining = 0.0
