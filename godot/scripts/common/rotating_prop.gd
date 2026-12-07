extends Node2D
class_name RotatingProp

## Continuous 2D rotation transform for environmental props (exhaust fans, radar dishes).
@export var rotation_speed_deg: float = 110.0
@export var prop_radius: float = 14.0
@export var blade_color: Color = Color(0.0, 0.85, 0.95, 0.55)
@export var hub_color: Color = Color(0.12, 0.18, 0.24, 0.9)

func _process(delta: float) -> void:
	rotation_degrees = fmod(rotation_degrees + rotation_speed_deg * delta, 360.0)

func _draw() -> void:
	draw_circle(Vector2.ZERO, prop_radius, Color(0.03, 0.05, 0.08, 0.75))
	for i in range(4):
		var angle := float(i) * PI * 0.5
		var tip := Vector2(cos(angle), sin(angle)) * (prop_radius - 2.0)
		draw_line(Vector2.ZERO, tip, blade_color, 3.0)
	draw_circle(Vector2.ZERO, 3.5, hub_color)
	draw_arc(Vector2.ZERO, prop_radius, 0.0, TAU, 24, Color(0.0, 0.94, 1.0, 0.35), 1.2)
