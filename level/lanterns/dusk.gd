@tool
extends Node2D
## Blue lanterns turn gold on contact. All three bring back the daylight.
const EDGE := Color("#211831")
const GOLD := Color("#ffb53b")
const AQUA := Color("#6fefff")
const FLAGS := [Color("#ff6451"), Color("#ffca4f"), Color("#4bdccc")]
var lit: Array[Area2D] = []
var clock := 0.0
var veils: Array[TextureRect] = []


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	# Keep both players in front of the wooden lamp posts.
	for actor in get_viewport().find_children("*", "CharacterBody2D", true, false):
		if actor is Player:
			actor.z_index = z_index + 1
	$Guide/Count.show()
	$SkyTint/Veil.show()
	veils.append($SkyTint/Veil)
	# In split-screen the players share the map, but the sky is drawn twice.
	var other := get_viewport().get_node_or_null("../../ViewportContainer2/Viewport2")
	if other is SubViewport:
		var tint := $SkyTint.duplicate() as CanvasLayer
		other.add_child(tint)
		veils.append(tint.get_node("Veil"))
	for lamp in $Lamps.get_children():
		lamp.body_entered.connect(_activate.bind(lamp))


func _activate(body: Node2D, lamp: Area2D) -> void:
	if not body is Player or lamp in lit:
		return
	lit.append(lamp)
	var light := lamp.get_node("Light") as PointLight2D
	light.color = Color("#ffad48")
	light.texture_scale = 1.22
	light.energy = 2.4
	create_tween().tween_property(light, "energy", 1.17, 0.65)
	$Chime.pitch_scale = 0.58 + 0.16 * lit.size()
	$Chime.play()
	var total := $Lamps.get_child_count()
	$Guide/Count.text = "LIGHT THE LANTERNS   %d / %d" % [lit.size(), total]
	if lit.size() == total:
		$Guide/Count.text = "DAWN RESTORED   %d / %d" % [total, total]
		var sunrise := create_tween().set_parallel()
		sunrise.tween_property($Twilight, "color", Color("#fff4e1"), 2.0)
		for veil in veils:
			sunrise.tween_property(veil, "modulate:a", 0.08, 2.0)


func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	clock += delta
	queue_redraw()


func _draw() -> void:
	if not is_node_ready():
		return
	_garland(Vector2(232, 329), Vector2(395, 390), 7)
	_garland(Vector2(594, 505), Vector2(696, 495), 5)
	_garland(Vector2(62, 128), Vector2(149, 75), 4)
	for lamp in $Lamps.get_children():
		draw_set_transform(lamp.position)
		_lantern(lamp in lit)
	draw_set_transform(Vector2.ZERO)


func _garland(a: Vector2, b: Vector2, amount: int) -> void:
	var prev := a
	for i in range(1, amount + 2):
		var ratio := float(i) / (amount + 1)
		var pin := a.lerp(b, ratio) + Vector2(0, 21*sin(PI*ratio))
		draw_line(prev.round(), pin.round(), EDGE, 2)
		prev = pin
		if i <= amount:
			for row in range(6):
				var half := 6 - row
				var offset := roundf(sin(clock*2+i) * row * 0.45)
				draw_rect(Rect2(pin.round()+Vector2(-half+offset, row*2+1), Vector2(2*half,2)), FLAGS[i%3])
			draw_rect(Rect2(pin.round()-Vector2(1,1), Vector2(3,3)), Color("#fff4bf"))


func _lantern(active: bool) -> void:
	var glow := GOLD if active else AQUA
	var core := Color("#ffffbd") if active else Color("#dcffff")
	# Stepped cap, brass bands and two panes of glass.
	draw_rect(Rect2(-5,-52,10,53), EDGE)
	draw_rect(Rect2(-3,-48,3,44), Color("#b75a44"))
	draw_rect(Rect2(-11,-7,22,8), EDGE)
	draw_rect(Rect2(-9,-5,18,2), GOLD)
	draw_rect(Rect2(-13,-73,26,29), EDGE)
	draw_rect(Rect2(-10,-68,20,19), glow)
	draw_rect(Rect2(-7,-66,10,14), core)
	draw_rect(Rect2(-1,-68,2,19), EDGE)
	draw_rect(Rect2(-12,-60,24,2), EDGE)
	for i in range(5):
		draw_rect(Rect2(-4-3*i,-83+3*i,8+6*i,4), EDGE)
		draw_rect(Rect2(-2-3*i,-82+3*i,4+6*i,2), Color("#c64646"))
	draw_rect(Rect2(-2,-86,4,5), GOLD)
	draw_rect(Rect2(-14,-71,28,2), GOLD)
	draw_rect(Rect2(-10,-47,20,2), GOLD)
	if not active:
		var y := -99 + roundi(sin(clock*4)*3.0)
		for j in range(-4,5):
			var w := 5-absi(j)
			draw_rect(Rect2(-w-2,y+j*2,w*2+4,2), EDGE)
			draw_rect(Rect2(-w,y+j*2,w*2,2), AQUA)
		draw_rect(Rect2(-1,y-3,2,7), core)
	for i in range(13):
		var phase := clock*0.19 + i*0.382
		var point := Vector2(sin(phase*6.28+i)*float(20+(i*19)%53), -10-fmod(phase,1.0)*112).round()
		var tint := glow
		tint.a = 0.4 + 0.6*abs(sin(phase*PI))
		draw_rect(Rect2(point,Vector2(2,2)),tint)
		if i%4 == 0:
			draw_rect(Rect2(point-Vector2(2,0), Vector2(6,2)),tint)
			draw_rect(Rect2(point-Vector2(0,2), Vector2(2,6)),tint)
