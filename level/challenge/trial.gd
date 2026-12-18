@tool
extends Node2D
## Values are set per course in the Inspector.
@export_range(950, 1350, 10) var launch_speed := 1050
@export_range(120, 420, 10) var knockback := 210
@export_range(1, 6, 1) var spike_damage := 1

const MAX_HP := 6
const INK := Color("#281c3b")
var health := {}
var cooldown := {}
var spring_time := 0.0
var clock := 0.0


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	$Spring.body_entered.connect(_bounce)
	for trap in [$Crossing, $Summit]:
		trap.body_entered.connect(_hit.bind(trap))


func _bounce(body: Node2D) -> void:
	if body is Player and body.velocity.y >= 0:
		body.velocity.y = -launch_speed
		body.jump_sound.pitch_scale = 1.8
		body.jump_sound.play()
		spring_time = 0.32


func _hit(body: Node2D, trap: Area2D) -> void:
	if not body is Player or cooldown.has(body):
		return
	cooldown[body] = 1.25
	health[body] = health.get(body, MAX_HP) - spike_damage
	$Hit.position = trap.position
	$Hit.play()
	if health[body] <= 0:
		health[body] = MAX_HP
		body.global_position = to_global(Vector2(90, 546))
		body.velocity = Vector2.ZERO
		body.camera.reset_smoothing()
	else:
		var side := -1 if body.global_position.x < trap.global_position.x else 1
		body.velocity = Vector2(side * knockback, -490)


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	clock += delta
	spring_time = maxf(0.0, spring_time - delta)
	for actor in cooldown.keys():
		if not is_instance_valid(actor) or cooldown[actor] <= delta:
			cooldown.erase(actor)
		else:
			cooldown[actor] -= delta
	for trap in [$Crossing, $Summit]:
		for actor in trap.get_overlapping_bodies():
			_hit(actor, trap)
	queue_redraw()


func _draw() -> void:
	if not is_node_ready():
		return
	for trap in [$Crossing, $Summit]:
		draw_set_transform(trap.position)
		draw_rect(Rect2(-32, -5, 64, 8), INK)
		draw_rect(Rect2(-30, -3, 60, 3), Color("#92334e"))
		for center in [-20, 0, 20]:
			for row in range(5, -1, -1):
				var r: int = 2 + row
				var y: int = -27 + row * 4
				draw_rect(Rect2(center-r-2, y, 2*r+4, 6), INK)
				draw_rect(Rect2(center-r, y+2, 2*r, 4), Color("#e93d55"))
				draw_rect(Rect2(center-r, y+2, r, 4), Color("#ff9256"))
				draw_rect(Rect2(center-r, y+2, 2, 3), Color("#fff3c0"))
	draw_set_transform($Spring.position)
	var lift := roundi(spring_time * 24)
	draw_rect(Rect2(-28, -6, 56, 9), INK)
	for i in range(3):
		draw_rect(Rect2(-16, -8-i*(4+lift), 32, 3), Color("#55edda"))
	draw_rect(Rect2(-26, -20-2*lift, 52, 10), INK)
	draw_rect(Rect2(-24, -18-2*lift, 48, 4), Color("#76ffde"))
	for i in range(2):
		var h := -28-i*11-roundi(2.0*sin(clock*5.0))
		for s in range(-3,4):
			draw_rect(Rect2(3*s-2, h+abs(s)*2-4, 6, 7), INK)
		for s in range(-3,4):
			draw_rect(Rect2(3*s, h+abs(s)*2-2, 3, 3), Color("#8affee"))
	for actor in health:
		if not is_instance_valid(actor) or (health[actor] == MAX_HP and not cooldown.has(actor)):
			continue
		draw_set_transform(to_local(actor.global_position).round() + Vector2(0, -50))
		draw_rect(Rect2(-20,-3,40,9), INK)
		for i in range(MAX_HP):
			draw_rect(Rect2(-17+6*i, -1, 5, 5), Color("#ff6862") if i < health[actor] else Color("#67556c"))
	draw_set_transform(Vector2.ZERO)
