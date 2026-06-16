class_name InputController
extends Node
## Unified input. Reads keyboard movement directly and merges an on-screen virtual
## stick (driven by the HUD) so desktop and touch share one movement vector. Keeps
## the scaffold dependency-free; promote to the InputMap + actions for rebindable
## controls in a real game.

var _touch_vector := Vector2.ZERO
var _dash_touch := false

func read_movement() -> Vector2:
	var v := Vector2.ZERO
	if Input.is_physical_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		v.x -= 1.0
	if Input.is_physical_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		v.x += 1.0
	if Input.is_physical_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		v.y -= 1.0
	if Input.is_physical_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		v.y += 1.0

	v += _touch_vector
	if v.length_squared() > 1.0:
		v = v.normalized()
	return v

func is_dash_held() -> bool:
	return Input.is_physical_key_pressed(KEY_SPACE) or Input.is_key_pressed(KEY_SHIFT) or _dash_touch

func set_touch_vector(vector: Vector2) -> void:
	_touch_vector = vector

func set_dash_touch(held: bool) -> void:
	_dash_touch = held
